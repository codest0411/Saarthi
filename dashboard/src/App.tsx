import { useCallback, useEffect, useMemo, useState } from 'react';
import {
  AlertTriangle,
  Download,
  MapPin,
  RefreshCw,
  Truck,
} from 'lucide-react';
import { RoadHealthMap } from './components/RoadHealthMap';
import {
  DEMO_FLEET_SUMMARY,
  DEMO_SEGMENTS,
  DEMO_VEHICLES,
} from './demoData';
import type { FleetSummary, FleetVehicle, RoadSegment } from './types';

const API_BASE =
  (import.meta.env.VITE_API_BASE_URL as string | undefined) ||
  'https://saarthi-worker.chiragbhandarkar780.workers.dev';

export function App() {
  const [segments, setSegments] = useState<RoadSegment[]>(DEMO_SEGMENTS);
  const [vehicles, setVehicles] = useState<FleetVehicle[]>(DEMO_VEHICLES);
  const [fleetSummary, setFleetSummary] =
    useState<FleetSummary>(DEMO_FLEET_SUMMARY);
  const [dataSource, setDataSource] = useState<'live' | 'demo'>('demo');
  const [loading, setLoading] = useState(false);

  const loadFromWorker = useCallback(async () => {
    setLoading(true);
    try {
      const [mapRes, fleetRes] = await Promise.all([
        fetch(`${API_BASE}/v1/roadmap?zoom=12`),
        fetch(`${API_BASE}/v1/fleet/health`),
      ]);
      if (!mapRes.ok || !fleetRes.ok) {
        throw new Error('Worker returned non-200');
      }
      const mapData = (await mapRes.json()) as { segments?: RoadSegment[] };
      const fleetData = (await fleetRes.json()) as {
        summary?: FleetSummary;
        vehicles?: FleetVehicle[];
      };

      if (mapData.segments && mapData.segments.length > 0) {
        setSegments(mapData.segments);
      }
      if (fleetData.summary && fleetData.vehicles) {
        setFleetSummary(fleetData.summary);
        setVehicles(fleetData.vehicles);
      }
      setDataSource('live');
    } catch {
      setSegments(DEMO_SEGMENTS);
      setFleetSummary(DEMO_FLEET_SUMMARY);
      setVehicles(DEMO_VEHICLES);
      setDataSource('demo');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadFromWorker();
  }, [loadFromWorker]);

  const worstSegments = useMemo(
    () => [...segments].sort((a, b) => a.qualityScore - b.qualityScore),
    [segments]
  );

  const avgRoadScore = useMemo(() => {
    if (segments.length === 0) return 0;
    return (
      segments.reduce((sum, s) => sum + s.qualityScore, 0) / segments.length
    );
  }, [segments]);

  function exportWorstSegmentsCsv() {
    const headers = [
      'segmentKey',
      'roadName',
      'lat',
      'lng',
      'qualityScore',
      'potholeCount',
      'eventCount',
      'updatedAt',
    ];
    const rows = worstSegments.map((s) =>
      [
        s.segmentKey,
        `"${s.roadName.replace(/"/g, '""')}"`,
        s.lat,
        s.lng,
        s.qualityScore,
        s.potholeCount,
        s.eventCount,
        s.updatedAt,
      ].join(',')
    );
    const csv = [headers.join(','), ...rows].join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.href = url;
    link.download = 'saarthi_worst_road_segments.csv';
    link.click();
    URL.revokeObjectURL(url);
  }

  return (
    <div className="min-h-screen bg-slate-950 text-slate-100">
      <header className="border-b border-slate-800 bg-slate-900/70 backdrop-blur">
        <div className="mx-auto flex max-w-7xl flex-wrap items-center justify-between gap-4 px-6 py-4">
          <div className="flex items-center gap-3">
            <img
              src="/saarthi-logo.png"
              alt="Saarthi logo"
              className="h-11 w-11 rounded-xl border border-amber-400/30 shadow-sm"
            />
            <div>
              <h1 className="text-xl font-bold tracking-tight text-amber-400">
                Saarthi Civic &amp; Fleet Intelligence
              </h1>
              <p className="text-sm text-slate-400">
                Crowdsourced Road Health Heatmap &amp; Vehicle Maintenance Monitor
              </p>
            </div>
          </div>
          <div className="flex items-center gap-3">
            <span
              className={`rounded-full px-3 py-1 text-xs font-semibold ${
                dataSource === 'live'
                  ? 'bg-emerald-500/15 text-emerald-300'
                  : 'bg-amber-500/15 text-amber-300'
              }`}
            >
              {dataSource === 'live' ? 'Live Worker API' : 'Demo Seed Preview'}
            </span>
            <button
              onClick={loadFromWorker}
              disabled={loading}
              className="inline-flex items-center gap-2 rounded-lg border border-slate-700 bg-slate-800 px-3 py-2 text-sm font-medium hover:bg-slate-700 disabled:opacity-50"
            >
              <RefreshCw className={`h-4 w-4 ${loading ? 'animate-spin' : ''}`} />
              Refresh
            </button>
            <button
              onClick={exportWorstSegmentsCsv}
              className="inline-flex items-center gap-2 rounded-lg bg-amber-500 px-3 py-2 text-sm font-semibold text-slate-950 hover:bg-amber-400"
            >
              <Download className="h-4 w-4" />
              Export CSV
            </button>
          </div>
        </div>
      </header>

      <main className="mx-auto max-w-7xl space-y-6 px-6 py-6">
        <section className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
          <StatCard
            title="Monitored Segments"
            value={String(segments.length)}
            sub={`Avg Quality ${avgRoadScore.toFixed(1)} / 100`}
            icon={<MapPin className="h-5 w-5 text-teal-400" />}
          />
          <StatCard
            title="Total Potholes Logged"
            value={String(segments.reduce((s, r) => s + r.potholeCount, 0))}
            sub="Aggregated from anonymised trips"
            icon={<AlertTriangle className="h-5 w-5 text-amber-400" />}
          />
          <StatCard
            title="Active Fleet Vehicles"
            value={String(fleetSummary.totalVehicles)}
            sub={`Avg Wear ${fleetSummary.averageWearScore} / 100`}
            icon={<Truck className="h-5 w-5 text-sky-400" />}
          />
          <StatCard
            title="Urgent Maintenance Alerts"
            value={String(fleetSummary.highUrgencyAlerts)}
            sub="EchoGuard high-urgency flags"
            icon={<AlertTriangle className="h-5 w-5 text-rose-400" />}
          />
        </section>

        <section className="grid gap-6 lg:grid-cols-3">
          <div className="space-y-3 lg:col-span-2">
            <div className="flex items-center justify-between">
              <h2 className="text-lg font-semibold">Road-Health Heatmap</h2>
              <div className="flex items-center gap-3 text-xs text-slate-400">
                <span className="flex items-center gap-1">
                  <span className="h-2.5 w-2.5 rounded-full bg-emerald-500" />
                  Smooth (&ge;75)
                </span>
                <span className="flex items-center gap-1">
                  <span className="h-2.5 w-2.5 rounded-full bg-amber-500" />
                  Moderate (50-74)
                </span>
                <span className="flex items-center gap-1">
                  <span className="h-2.5 w-2.5 rounded-full bg-rose-500" />
                  Severe (&lt;50)
                </span>
              </div>
            </div>
            <RoadHealthMap segments={segments} />
          </div>

          <div className="rounded-xl border border-slate-800 bg-slate-900 p-4">
            <h2 className="mb-3 text-lg font-semibold">Worst Road Segments</h2>
            <div className="space-y-3">
              {worstSegments.slice(0, 6).map((seg) => (
                <div
                  key={seg.segmentKey}
                  className="flex items-center justify-between rounded-lg border border-slate-800 bg-slate-950/60 px-3 py-2.5"
                >
                  <div>
                    <div className="font-medium text-slate-100">
                      {seg.roadName}
                    </div>
                    <div className="text-xs text-slate-400">
                      {seg.potholeCount} potholes • {seg.eventCount} events
                    </div>
                  </div>
                  <span
                    className={`rounded-md px-2.5 py-1 text-xs font-bold ${
                      seg.qualityScore < 50
                        ? 'bg-rose-500/20 text-rose-300'
                        : seg.qualityScore < 75
                        ? 'bg-amber-500/20 text-amber-300'
                        : 'bg-emerald-500/20 text-emerald-300'
                    }`}
                  >
                    {seg.qualityScore.toFixed(0)}/100
                  </span>
                </div>
              ))}
            </div>
          </div>
        </section>

        <section className="rounded-xl border border-slate-800 bg-slate-900 p-4">
          <h2 className="mb-3 text-lg font-semibold">
            Fleet Maintenance &amp; Fault Readiness
          </h2>
          <div className="overflow-x-auto">
            <table className="w-full text-left text-sm">
              <thead className="border-b border-slate-800 text-xs uppercase text-slate-400">
                <tr>
                  <th className="py-2 pr-4">Vehicle</th>
                  <th className="py-2 pr-4">Type / Fuel</th>
                  <th className="py-2 pr-4">Wear Score</th>
                  <th className="py-2 pr-4">Distance</th>
                  <th className="py-2 pr-4">Latest EchoGuard</th>
                  <th className="py-2">Urgency</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-800/70">
                {vehicles.map((v) => (
                  <tr key={v.id}>
                    <td className="py-2.5 pr-4 font-semibold">{v.label}</td>
                    <td className="py-2.5 pr-4 text-slate-300">
                      {v.vehicleType} ({v.fuelType.toUpperCase()})
                    </td>
                    <td className="py-2.5 pr-4">{v.wearScore.toFixed(1)}</td>
                    <td className="py-2.5 pr-4">{v.totalKm.toFixed(0)} km</td>
                    <td className="py-2.5 pr-4">
                      {v.latestFault} ({Math.round(v.confidence * 100)}%)
                    </td>
                    <td className="py-2.5">
                      <span
                        className={`rounded px-2 py-0.5 text-xs font-semibold uppercase ${
                          v.urgency === 'high'
                            ? 'bg-rose-500/20 text-rose-300'
                            : v.urgency === 'medium'
                            ? 'bg-amber-500/20 text-amber-300'
                            : 'bg-emerald-500/20 text-emerald-300'
                        }`}
                      >
                        {v.urgency}
                      </span>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </section>
      </main>
    </div>
  );
}

function StatCard({
  title,
  value,
  sub,
  icon,
}: {
  title: string;
  value: string;
  sub: string;
  icon: React.ReactNode;
}) {
  return (
    <div className="rounded-xl border border-slate-800 bg-slate-900 p-4">
      <div className="flex items-center justify-between text-sm text-slate-400">
        <span>{title}</span>
        {icon}
      </div>
      <div className="mt-2 text-2xl font-bold text-slate-50">{value}</div>
      <div className="mt-1 text-xs text-slate-400">{sub}</div>
    </div>
  );
}

export default App;
