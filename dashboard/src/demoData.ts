import type { FleetSummary, FleetVehicle, RoadSegment } from './types';

export const DEMO_SEGMENTS: RoadSegment[] = [
  {
    segmentKey: '12.969_77.750',
    lat: 12.9698,
    lng: 77.75,
    roadName: 'Whitefield Main Rd',
    qualityScore: 41.0,
    potholeCount: 19,
    eventCount: 63,
    updatedAt: '2026-12-15T10:30:00Z',
  },
  {
    segmentKey: '12.935_77.624',
    lat: 12.9352,
    lng: 77.6245,
    roadName: 'Koramangala 80ft Rd',
    qualityScore: 58.5,
    potholeCount: 11,
    eventCount: 42,
    updatedAt: '2026-12-15T10:25:00Z',
  },
  {
    segmentKey: '12.914_77.641',
    lat: 12.9141,
    lng: 77.6412,
    roadName: 'HSR Sector 2',
    qualityScore: 76.0,
    potholeCount: 4,
    eventCount: 21,
    updatedAt: '2026-12-15T10:20:00Z',
  },
  {
    segmentKey: '12.971_77.594',
    lat: 12.9716,
    lng: 77.5946,
    roadName: 'MG Road Corridor',
    qualityScore: 84.0,
    potholeCount: 2,
    eventCount: 18,
    updatedAt: '2026-12-15T10:15:00Z',
  },
];

export const DEMO_FLEET_SUMMARY: FleetSummary = {
  totalVehicles: 3,
  averageWearScore: 43.2,
  highUrgencyAlerts: 1,
};

export const DEMO_VEHICLES: FleetVehicle[] = [
  {
    id: 'veh-cab-02',
    label: 'KA-05-TC-8821',
    vehicleType: 'taxi',
    fuelType: 'diesel',
    wearScore: 64.0,
    totalKm: 9840,
    latestFault: 'brake_grind',
    confidence: 0.86,
    urgency: 'high',
    reportedAt: '2026-12-15T11:30:00Z',
  },
  {
    id: 'veh-auto-03',
    label: 'KA-03-AA-4410',
    vehicleType: 'auto_rickshaw',
    fuelType: 'cng',
    wearScore: 37.0,
    totalKm: 6120,
    latestFault: 'belt_squeal',
    confidence: 0.78,
    urgency: 'medium',
    reportedAt: '2026-12-15T10:45:00Z',
  },
  {
    id: 'veh-auto-01',
    label: 'KA-01-AA-1024',
    vehicleType: 'auto_rickshaw',
    fuelType: 'cng',
    wearScore: 28.5,
    totalKm: 4210,
    latestFault: 'normal',
    confidence: 0.92,
    urgency: 'low',
    reportedAt: '2026-12-15T10:00:00Z',
  },
];
