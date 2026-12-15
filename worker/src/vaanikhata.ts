import { z } from 'zod';
import type { Env } from './types';

export const ledgerEntryTypeSchema = z.enum([
  'income',
  'fuel',
  'expense',
  'udhaar_given',
  'udhaar_received',
]);

export const parseRequestSchema = z.object({
  text: z.string().min(1).max(600),
  language: z.enum(['hi', 'mr', 'kn', 'en', 'auto']).default('auto'),
});

export const parsedEntrySchema = z.object({
  type: ledgerEntryTypeSchema,
  amount: z.number().nonnegative(),
  person: z.string().nullable().default(null),
  note: z.string().default(''),
  confidence: z.number().min(0).max(1),
});

export const summaryRequestSchema = z.discriminatedUnion('mode', [
  z.object({
    mode: z.literal('weekly_summary'),
    language: z.enum(['hi', 'mr', 'kn', 'en']).default('en'),
    totalIncome: z.number().nonnegative(),
    totalFuel: z.number().nonnegative(),
    totalRepair: z.number().nonnegative(),
    totalOtherExpense: z.number().nonnegative().default(0),
    pendingUdhaar: z.number().nonnegative().default(0),
    totalKm: z.number().nonnegative().default(0),
  }),
  z.object({
    mode: z.literal('udhaar_reminder'),
    language: z.enum(['hi', 'mr', 'kn', 'en']).default('hi'),
    personName: z.string().min(1).max(80),
    amountDue: z.number().positive(),
    driverName: z.string().max(80).optional(),
  }),
]);

export type ParsedEntry = z.infer<typeof parsedEntrySchema>;

const AI_MODEL = '@cf/meta/llama-3.1-8b-instruct';

/**
 * Calls Workers AI to extract structured ledger entries from messy multilingual speech text,
 * falling back to deterministic keyword extraction if AI is unavailable.
 */
export async function parseLedgerWithAiFallback(
  text: string,
  language: string,
  env: Env
): Promise<{ entries: ParsedEntry[]; provider: 'workers_ai' | 'fallback' }> {
  if (env.AI) {
    try {
      const prompt = [
        'Extract Indian commercial driver ledger entries from the utterance below.',
        'Return ONLY valid JSON: {"entries":[{"type":"income|fuel|expense|udhaar_given|udhaar_received","amount":number,"person":string|null,"note":string,"confidence":number}]}.',
        `Language hint: ${language}`,
        `Utterance: ${text}`,
      ].join('\n');

      const result = (await env.AI.run(AI_MODEL as any, {
        messages: [
          {
            role: 'system',
            content:
              'You output strict JSON only with no markdown or prose. Never invent amounts not present in the text.',
          },
          { role: 'user', content: prompt },
        ],
        max_tokens: 256,
        temperature: 0.1,
      })) as { response?: string };

      const extracted = extractJsonObject(result?.response ?? '');
      const validated = z
        .object({ entries: z.array(parsedEntrySchema).min(1) })
        .safeParse(extracted);

      if (validated.success) {
        return { entries: validated.data.entries, provider: 'workers_ai' };
      }
    } catch {
      // Fall through to deterministic server fallback when Workers AI errors or is offline.
    }
  }

  return {
    entries: deterministicServerParse(text),
    provider: 'fallback',
  };
}

/**
 * Generates a short weekly summary or polite udhaar payment reminder using Workers AI
 * with a deterministic multilingual template fallback.
 */
export async function generateSummaryMessage(
  input: z.infer<typeof summaryRequestSchema>,
  env: Env
): Promise<{ message: string; provider: 'workers_ai' | 'template' }> {
  const fallbackMessage = buildTemplateSummary(input);

  if (env.AI) {
    try {
      const prompt =
        input.mode === 'udhaar_reminder'
          ? `Write one short, polite WhatsApp/SMS payment reminder (max 2 sentences) in language=${input.language} for ${input.personName} who owes Rs ${input.amountDue.toFixed(0)} to ${input.driverName ?? 'the driver'}.`
          : `Write a concise 2-sentence weekly earnings summary in language=${input.language} for an Indian commercial driver: Income Rs ${input.totalIncome}, Fuel Rs ${input.totalFuel}, Repairs Rs ${input.totalRepair}, Other Rs ${input.totalOtherExpense}, Pending Udhaar Rs ${input.pendingUdhaar}, Distance ${input.totalKm} km.`;

      const result = (await env.AI.run(AI_MODEL as any, {
        messages: [
          {
            role: 'system',
            content: 'Reply with only the short final message text, no quotes or extra commentary.',
          },
          { role: 'user', content: prompt },
        ],
        max_tokens: 140,
        temperature: 0.3,
      })) as { response?: string };

      const text = result?.response?.trim();
      if (text && text.length >= 10) {
        return { message: text, provider: 'workers_ai' };
      }
    } catch {
      // Fall through to template.
    }
  }

  return { message: fallbackMessage, provider: 'template' };
}

function extractJsonObject(raw: string): unknown {
  const start = raw.indexOf('{');
  const end = raw.lastIndexOf('}');
  if (start === -1 || end === -1 || end <= start) {
    return null;
  }
  try {
    return JSON.parse(raw.slice(start, end + 1));
  } catch {
    return null;
  }
}

function deterministicServerParse(text: string): ParsedEntry[] {
  const clauses = text
    .split(/[,;\n]|\band\b|\baur\b/i)
    .map((s) => s.trim())
    .filter(Boolean);

  const entries: ParsedEntry[] = [];
  for (const clause of clauses) {
    const amountMatch = clause.match(/(\d+(?:[.,]\d+)?)/);
    if (!amountMatch) continue;
    const amount = Number.parseFloat(amountMatch[1].replace(/,/g, ''));
    if (!Number.isFinite(amount)) continue;

    const lower = clause.toLowerCase();
    let type: ParsedEntry['type'] = 'expense';
    if (/(udhaar|udhar|baaki|baki|loan|credit)/.test(lower)) {
      type = /(wapas|returned|received|mila|diya wapas)/.test(lower)
        ? 'udhaar_received'
        : 'udhaar_given';
    } else if (/(fuel|petrol|diesel|cng|gas|pump)/.test(lower)) {
      type = 'fuel';
    } else if (/(earn|income|trip|bhada|kamai|fare)/.test(lower)) {
      type = 'income';
    }

    const personMatch = clause.match(/^([A-Z][a-zA-Z]{1,24})\b/);
    entries.push({
      type,
      amount,
      person: type.startsWith('udhaar') ? (personMatch?.[1] ?? null) : null,
      note: clause,
      confidence: 0.6,
    });
  }

  return entries.length > 0
    ? entries
    : [
        {
          type: 'expense',
          amount: 0,
          person: null,
          note: text,
          confidence: 0.25,
        },
      ];
}

function buildTemplateSummary(input: z.infer<typeof summaryRequestSchema>): string {
  if (input.mode === 'udhaar_reminder') {
    const amt = Math.round(input.amountDue);
    switch (input.language) {
      case 'hi':
        return `Namaste ${input.personName} ji, aapke ₹${amt} baaki hain. Kripya suvidha anusar bhugtan kar dein. Dhanyavaad!`;
      case 'mr':
        return `Namaskar ${input.personName}, tumche ₹${amt} baaki aahet. Krupaya velesir jama karavet. Dhanyavaad!`;
      case 'kn':
        return `Namaskara ${input.personName}, nimma ₹${amt} baaki ide. Dayavittu sadhyavadaga payment maadi. Dhanyavadagalu!`;
      default:
        return `Hi ${input.personName}, a gentle reminder that ₹${amt} is pending. Please settle when convenient. Thank you!`;
    }
  }

  const net = input.totalIncome - input.totalFuel - input.totalRepair - input.totalOtherExpense;
  return `This week: ₹${Math.round(input.totalIncome)} earned, ₹${Math.round(
    input.totalFuel + input.totalRepair + input.totalOtherExpense
  )} spent, net ₹${Math.round(net)} (pending dues ₹${Math.round(input.pendingUdhaar)}).`;
}
