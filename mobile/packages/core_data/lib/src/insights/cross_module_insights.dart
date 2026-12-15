import 'dart:math';

/// Pure-Dart inputs aggregated from VaaniKhata, EchoGuard, and RoadSense.
class InsightsInput {
  const InsightsInput({
    required this.totalIncome,
    required this.totalFuel,
    required this.totalRepairAndExpense,
    required this.pendingUdhaar,
    required this.ledgerEntryCount,
    required this.trackedKm,
    required this.roadWearScore,
    required this.potholeCount,
    required this.latestFaultLabel,
    required this.latestFaultUrgency,
    required this.healthCheckCount,
  });

  final double totalIncome;
  final double totalFuel;
  final double totalRepairAndExpense;
  final double pendingUdhaar;
  final int ledgerEntryCount;
  final double trackedKm;
  final double roadWearScore;
  final int potholeCount;
  final String latestFaultLabel;
  final String latestFaultUrgency;
  final int healthCheckCount;
}

class CrossModuleInsights {
  const CrossModuleInsights({
    required this.combinedWearScore,
    required this.costPerKm,
    required this.effectiveKm,
    required this.maintenanceForecast,
    required this.estimatedMaintenanceCostInr,
    required this.readinessScore,
    required this.readinessTier,
    required this.nextActionTitle,
    required this.nextActionSubtitle,
    required this.nextActionRoute,
  });

  final double combinedWearScore;
  final double costPerKm;
  final double effectiveKm;
  final String maintenanceForecast;
  final String estimatedMaintenanceCostInr;
  final int readinessScore;
  final String readinessTier;
  final String nextActionTitle;
  final String nextActionSubtitle;
  final String nextActionRoute;
}

/// Combines RoadSense wear, EchoGuard faults, and VaaniKhata expenses into
/// cost/km, maintenance forecasts, and credit/insurance readiness.
class CrossModuleInsightsCalculator {
  static CrossModuleInsights compute(InsightsInput input) {
    final faultBoost = switch (input.latestFaultLabel) {
      'brake_grind' => 28.0,
      'engine_knock' => 30.0,
      'belt_squeal' => 16.0,
      _ => 0.0,
    };
    final combinedWear =
        (input.roadWearScore * 0.72 + faultBoost).clamp(0.0, 100.0);

    // Use tracked shift km when available; avoid divide-by-zero when stationary.
    final effectiveKm = max(1.0, input.trackedKm);
    final totalSpend = input.totalFuel + input.totalRepairAndExpense;
    final costPerKm = input.trackedKm > 0 ? totalSpend / effectiveKm : 0.0;

    final (forecast, estCost) = _forecastMaintenance(
      faultLabel: input.latestFaultLabel,
      combinedWear: combinedWear,
      potholes: input.potholeCount,
    );

    final readiness = _computeReadinessScore(input, combinedWear);
    final tier = readiness >= 80
        ? 'Tier A (Preferred)'
        : (readiness >= 60 ? 'Tier B (Standard)' : 'Tier C (Building)');

    final nextAction = _pickNextAction(input, combinedWear);

    return CrossModuleInsights(
      combinedWearScore: double.parse(combinedWear.toStringAsFixed(1)),
      costPerKm: double.parse(costPerKm.toStringAsFixed(2)),
      effectiveKm: double.parse(input.trackedKm.toStringAsFixed(1)),
      maintenanceForecast: forecast,
      estimatedMaintenanceCostInr: estCost,
      readinessScore: readiness,
      readinessTier: tier,
      nextActionTitle: nextAction.$1,
      nextActionSubtitle: nextAction.$2,
      nextActionRoute: nextAction.$3,
    );
  }

  static (String, String) _forecastMaintenance({
    required String faultLabel,
    required double combinedWear,
    required int potholes,
  }) {
    if (faultLabel == 'brake_grind') {
      return (
        'Brake pad/drum inspection within 100 km (~1–2 days)',
        '₹900 – ₹1,800',
      );
    }
    if (faultLabel == 'engine_knock') {
      return (
        'Engine oil & injector check within 120 km (~2 days)',
        '₹1,200 – ₹2,500',
      );
    }
    if (faultLabel == 'belt_squeal') {
      return (
        'Fan/alternator belt tension service within 250 km',
        '₹450 – ₹950',
      );
    }
    if (combinedWear >= 50 || potholes >= 10) {
      return (
        'Suspension & alignment check in ~400 km due to rough roads',
        '₹600 – ₹1,200',
      );
    }
    return (
      'Next routine preventive service in ~900 km',
      '₹500 – ₹900',
    );
  }

  static int _computeReadinessScore(InsightsInput input, double combinedWear) {
    // Rewards bookkeeping discipline, regular EchoGuard checks, and lower wear.
    final khataPoints = min(35, input.ledgerEntryCount * 5);
    final healthPoints = min(25, input.healthCheckCount * 8);
    final smoothnessPoints =
        ((100.0 - combinedWear) * 0.40).round().clamp(5, 40);
    return (khataPoints + healthPoints + smoothnessPoints).clamp(20, 98);
  }

  static (String, String, String) _pickNextAction(
    InsightsInput input,
    double combinedWear,
  ) {
    if (input.latestFaultLabel != 'normal' && input.healthCheckCount > 0) {
      return (
        'Book inspection for ${input.latestFaultLabel.replaceAll('_', ' ')}',
        'View transparent partner quotes and prevent costly breakdown',
        '/hub',
      );
    }
    if (combinedWear >= 55) {
      return (
        'Take smoother corridor (+4 min)',
        'High suspension wear (${combinedWear.round()}/100) from rough patches',
        '/roadsense',
      );
    }
    if (input.pendingUdhaar > 0) {
      return (
        'Follow up ₹${input.pendingUdhaar.round()} pending udhaar',
        'Send one-tap polite WhatsApp or SMS reminder',
        '/vaanikhata',
      );
    }
    return (
      'Log today’s fuel & trips by voice',
      'Keep your Khata & Readiness Score updated in 5 seconds',
      '/vaanikhata',
    );
  }
}
