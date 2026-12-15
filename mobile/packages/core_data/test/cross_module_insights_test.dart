import 'package:core_data/src/insights/cross_module_insights.dart';
import 'package:test/test.dart';

void main() {
  test('computes cost per km, wear escalation, and urgent garage action', () {
    final insights = CrossModuleInsightsCalculator.compute(
      const InsightsInput(
        totalIncome: 2200,
        totalFuel: 450,
        totalRepairAndExpense: 150,
        pendingUdhaar: 200,
        ledgerEntryCount: 6,
        trackedKm: 80,
        roadWearScore: 45,
        potholeCount: 6,
        latestFaultLabel: 'brake_grind',
        latestFaultUrgency: 'high',
        healthCheckCount: 2,
      ),
    );

    expect(insights.costPerKm, 7.5);
    expect(insights.combinedWearScore, greaterThan(55));
    expect(insights.nextActionRoute, '/hub');
    expect(insights.maintenanceForecast, contains('Brake'));
    expect(insights.readinessScore, greaterThanOrEqualTo(50));
  });

  test('recommends udhaar follow-up when vehicle is healthy', () {
    final insights = CrossModuleInsightsCalculator.compute(
      const InsightsInput(
        totalIncome: 1800,
        totalFuel: 300,
        totalRepairAndExpense: 0,
        pendingUdhaar: 500,
        ledgerEntryCount: 5,
        trackedKm: 60,
        roadWearScore: 15,
        potholeCount: 1,
        latestFaultLabel: 'normal',
        latestFaultUrgency: 'low',
        healthCheckCount: 3,
      ),
    );

    expect(insights.costPerKm, 5.0);
    expect(insights.nextActionRoute, '/vaanikhata');
    expect(insights.readinessTier, contains('Tier'));
  });
}
