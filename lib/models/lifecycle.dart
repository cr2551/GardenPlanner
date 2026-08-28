import 'plant.dart';

/// The stage a growing plant is in, derived from how much of its
/// days-to-maturity window has elapsed.
enum LifecycleStage {
  planted('Planted', '🌰', 0.0),
  sprouting('Sprouting', '🌱', 0.12),
  seedling('Seedling', '🌿', 0.30),
  vegetative('Growing', '🪴', 0.55),
  flowering('Flowering', '🌼', 0.80),
  fruiting('Fruiting', '🍒', 0.95),
  harvest('Ready to harvest', '🧺', 1.0);

  const LifecycleStage(this.label, this.emoji, this.startFraction);
  final String label;
  final String emoji;
  final double startFraction;
}

/// A snapshot of where a planted crop is in its life, for the progress bar.
class LifecycleProgress {
  LifecycleProgress({
    required this.plant,
    required this.plantedOn,
    DateTime? now,
  }) : _now = now ?? DateTime.now();

  final Plant plant;
  final DateTime plantedOn;
  final DateTime _now;

  int get daysElapsed {
    final d = _dateOnly(_now).difference(_dateOnly(plantedOn)).inDays;
    return d < 0 ? 0 : d;
  }

  int get totalDays => plant.averageDaysToMaturity;

  int get daysRemaining {
    final r = totalDays - daysElapsed;
    return r < 0 ? 0 : r;
  }

  /// 0.0–1.0 progress toward the first expected harvest.
  double get fraction {
    if (totalDays <= 0) return 1;
    final f = daysElapsed / totalDays;
    if (f < 0) return 0;
    if (f > 1) return 1;
    return f;
  }

  bool get isHarvestReady => fraction >= 1.0;

  DateTime get expectedHarvestDate =>
      _dateOnly(plantedOn).add(Duration(days: totalDays));

  LifecycleStage get stage {
    LifecycleStage current = LifecycleStage.planted;
    for (final s in LifecycleStage.values) {
      if (fraction >= s.startFraction) current = s;
    }
    if (isHarvestReady) return LifecycleStage.harvest;
    return current;
  }

  String get statusLine {
    if (isHarvestReady) {
      final over = daysElapsed - totalDays;
      return over <= 0
          ? 'Harvest window has arrived'
          : 'In the harvest window ($over days in)';
    }
    return '$daysRemaining days to first harvest';
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
}
