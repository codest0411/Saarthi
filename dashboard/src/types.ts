export interface RoadSegment {
  segmentKey: string;
  lat: number;
  lng: number;
  roadName: string;
  qualityScore: number;
  potholeCount: number;
  eventCount: number;
  updatedAt: string;
}

export interface FleetVehicle {
  id: string;
  label: string;
  vehicleType: string;
  fuelType: string;
  wearScore: number;
  totalKm: number;
  latestFault: string;
  confidence: number;
  urgency: 'low' | 'medium' | 'high';
  reportedAt: string | null;
}

export interface FleetSummary {
  totalVehicles: number;
  averageWearScore: number;
  highUrgencyAlerts: number;
}
