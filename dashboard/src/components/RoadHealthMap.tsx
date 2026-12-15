import { useEffect, useRef } from 'react';
import L from 'leaflet';
import type { RoadSegment } from '../types';

interface Props {
  segments: RoadSegment[];
}

function colorForScore(score: number): string {
  if (score >= 75) return '#22c55e';
  if (score >= 50) return '#f59e0b';
  return '#ef4444';
}

export function RoadHealthMap({ segments }: Props) {
  const containerRef = useRef<HTMLDivElement | null>(null);
  const mapRef = useRef<L.Map | null>(null);
  const layerRef = useRef<L.LayerGroup | null>(null);

  useEffect(() => {
    if (!containerRef.current || mapRef.current) return;

    const map = L.map(containerRef.current).setView([12.95, 77.64], 12);
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '&copy; OpenStreetMap contributors',
      maxZoom: 18,
    }).addTo(map);

    layerRef.current = L.layerGroup().addTo(map);
    mapRef.current = map;

    return () => {
      map.remove();
      mapRef.current = null;
      layerRef.current = null;
    };
  }, []);

  useEffect(() => {
    const group = layerRef.current;
    const map = mapRef.current;
    if (!group || !map) return;

    group.clearLayers();
    if (segments.length === 0) return;

    const bounds: [number, number][] = [];
    for (const seg of segments) {
      const color = colorForScore(seg.qualityScore);
      const radius = Math.min(28, Math.max(10, 8 + seg.potholeCount * 0.9));
      bounds.push([seg.lat, seg.lng]);

      L.circleMarker([seg.lat, seg.lng], {
        radius,
        color,
        fillColor: color,
        fillOpacity: 0.45,
        weight: 2,
      })
        .bindPopup(
          `<div style="color:#0f172a;font-family:sans-serif">
            <strong>${seg.roadName}</strong><br/>
            Quality Score: <b>${seg.qualityScore.toFixed(1)}/100</b><br/>
            Potholes: ${seg.potholeCount} • Total Events: ${seg.eventCount}
          </div>`
        )
        .addTo(group);
    }

    if (bounds.length > 1) {
      map.fitBounds(bounds, { padding: [36, 36], maxZoom: 13 });
    }
  }, [segments]);

  return (
    <div
      ref={containerRef}
      className="h-[380px] w-full rounded-xl border border-slate-800 bg-slate-900"
    />
  );
}
