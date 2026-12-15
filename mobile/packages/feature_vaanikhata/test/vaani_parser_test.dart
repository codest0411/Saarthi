import 'package:feature_vaanikhata/src/models/ledger_draft.dart';
import 'package:feature_vaanikhata/src/parser/vaani_parser.dart';
import 'package:test/test.dart';

void main() {
  final parser = VaaniParser();

  test('parses compound Hindi fuel and udhaar utterance', () {
    final drafts = parser.parseUtterance(
      'Aaj 450 ka fuel, Ramesh ne 200 udhaar liya',
      language: 'hi',
    );

    expect(drafts, hasLength(2));
    expect(drafts[0].type, LedgerEntryType.fuel);
    expect(drafts[0].amount, 450);
    expect(drafts[0].confidence, greaterThanOrEqualTo(0.85));

    expect(drafts[1].type, LedgerEntryType.udhaarGiven);
    expect(drafts[1].amount, 200);
    expect(drafts[1].personName, 'Ramesh');
  });

  test('parses udhaar returned and repair expense', () {
    final drafts = parser.parseUtterance(
      'Suresh ne 500 udhaar wapas diya aur 150 puncture repair',
      language: 'hi',
    );

    expect(drafts, hasLength(2));
    expect(drafts[0].type, LedgerEntryType.udhaarReceived);
    expect(drafts[0].amount, 500);
    expect(drafts[0].personName, 'Suresh');

    expect(drafts[1].type, LedgerEntryType.expense);
    expect(drafts[1].amount, 150);
  });

  test('parses Marathi and Kannada script utterances', () {
    final mrDrafts = parser.parseUtterance(
      'इंधन 400 रुपये आणि टायर दुरुस्ती 150',
      language: 'mr',
    );
    expect(mrDrafts, hasLength(2));
    expect(mrDrafts[0].type, LedgerEntryType.fuel);
    expect(mrDrafts[0].amount, 400);
    expect(mrDrafts[1].type, LedgerEntryType.expense);
    expect(mrDrafts[1].amount, 150);

    final knDrafts = parser.parseUtterance(
      'ಇಂದು 350 ಪೆಟ್ರೋಲ್, ಕಿರಣ್ 250 ಸಾಲ',
      language: 'kn',
    );
    expect(knDrafts, hasLength(2));
    expect(knDrafts[0].type, LedgerEntryType.fuel);
    expect(knDrafts[0].amount, 350);
    expect(knDrafts[1].type, LedgerEntryType.udhaarGiven);
    expect(knDrafts[1].amount, 250);
  });

  test('parses spoken number words in Hindi and English', () {
    final drafts = parser.parseUtterance(
      'two thousand trip earning and dhai sau diesel',
      language: 'en',
    );

    expect(drafts, hasLength(2));
    expect(drafts[0].type, LedgerEntryType.income);
    expect(drafts[0].amount, 2000);
    expect(drafts[1].type, LedgerEntryType.fuel);
    expect(drafts[1].amount, 250);
  });

  test('flags ambiguous utterance with low confidence for AI fallback', () {
    final drafts = parser.parseUtterance('some miscellaneous note without clear type');
    expect(drafts, hasLength(1));
    expect(drafts[0].confidence, lessThan(VaaniParser.cloudFallbackThreshold));
  });
}
