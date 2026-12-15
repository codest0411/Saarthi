/// Candidate route weighing travel duration against RoadSense road-quality score.
class RouteSuggestion {
  const RouteSuggestion({
    required this.name,
    required this.etaMinutes,
    required this.extraMinutesVsFastest,
    required this.roadQualityScore,
    required this.wearSavingsPercent,
    required this.isRecommendedSmooth,
  });

  final String name;
  final int etaMinutes;
  final int extraMinutesVsFastest;
  final double roadQualityScore;
  final int wearSavingsPercent;
  final bool isRecommendedSmooth;
}

class RouteAdvisor {
  /// Computes smoother route recommendations using local/cached corridor scores.
  static List<RouteSuggestion> compareRoutes({required double localWearScore}) {
    // Adjust corridor penalty if recent local rough-road wear is elevated.
    final penalty = (localWearScore * 0.12).clamp(0.0, 14.0);
    final fastScore = (52.0 - penalty).clamp(25.0, 70.0);
    const smoothScore = 84.0;

    return [
      RouteSuggestion(
        name: 'Inner Ring Corridor (Smoother)',
        etaMinutes: 26,
        extraMinutesVsFastest: 4,
        roadQualityScore: smoothScore,
        wearSavingsPercent: 18,
        isRecommendedSmooth: true,
      ),
      RouteSuggestion(
        name: 'Main Arterial (Fastest ETA)',
        etaMinutes: 22,
        extraMinutesVsFastest: 0,
        roadQualityScore: double.parse(fastScore.toStringAsFixed(0)),
        wearSavingsPercent: 0,
        isRecommendedSmooth: false,
      ),
    ];
  }
}
