import 'package:flutter/material.dart';

/// Broad category used for filtering and card accenting.
enum PlantCategory {
  vegetable('Vegetable', Icons.eco),
  fruit('Fruit', Icons.apple),
  herb('Herb', Icons.grass);

  const PlantCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Growing seasons in the temperate calendar. A plant lists every season in
/// which it can reasonably be *started* outdoors.
enum Season {
  spring('Spring'),
  summer('Summer'),
  fall('Fall'),
  winter('Winter');

  const Season(this.label);
  final String label;
}

enum SunNeed {
  fullSun('Full sun', '6+ hrs direct'),
  partialSun('Partial sun', '4-6 hrs'),
  shade('Shade tolerant', '2-4 hrs');

  const SunNeed(this.label, this.detail);
  final String label;
  final String detail;
}

enum Difficulty {
  easy('Easy'),
  moderate('Moderate'),
  advanced('Advanced');

  const Difficulty(this.label);
  final String label;
}

/// A plant the app can recommend. All data is static and bundled with the app
/// so it works fully offline.
class Plant {
  const Plant({
    required this.id,
    required this.name,
    required this.emoji,
    required this.category,
    required this.description,
    required this.daysToMaturityMin,
    required this.daysToMaturityMax,
    required this.seasons,
    required this.minZone,
    required this.maxZone,
    required this.sun,
    required this.spacing,
    required this.plantingDepth,
    required this.water,
    required this.difficulty,
    required this.companions,
    required this.tip,
  });

  final String id;
  final String name;
  final String emoji;
  final PlantCategory category;
  final String description;

  /// Typical range of days from sowing/transplant to first harvest.
  final int daysToMaturityMin;
  final int daysToMaturityMax;

  /// Seasons in which this plant can be started outdoors.
  final Set<Season> seasons;

  /// Inclusive USDA hardiness zone range this plant is commonly grown in.
  final int minZone;
  final int maxZone;

  final SunNeed sun;
  final String spacing;
  final String plantingDepth;
  final String water;
  final Difficulty difficulty;
  final List<String> companions;
  final String tip;

  int get averageDaysToMaturity =>
      ((daysToMaturityMin + daysToMaturityMax) / 2).round();

  String get daysToMaturityLabel =>
      daysToMaturityMin == daysToMaturityMax
          ? '$daysToMaturityMin days'
          : '$daysToMaturityMin–$daysToMaturityMax days';
}
