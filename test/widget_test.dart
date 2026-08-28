import 'package:flutter_test/flutter_test.dart';

import 'package:garden_planner/data/plant_database.dart';
import 'package:garden_planner/models/lifecycle.dart';
import 'package:garden_planner/models/plant.dart';
import 'package:garden_planner/services/climate_service.dart';

void main() {
  test('climate service resolves a US ZIP to a northern-hemisphere zone', () {
    const service = ClimateService();
    final profile = service.resolve('94103', now: DateTime(2026, 8, 28));
    expect(profile.hemisphere, Hemisphere.northern);
    expect(profile.season, Season.summer);
    expect(profile.approximate, isFalse);
    expect(profile.usdaZone, greaterThan(0));
  });

  test('southern-hemisphere city flips the season', () {
    const service = ClimateService();
    final profile = service.resolve('Sydney', now: DateTime(2026, 8, 28));
    expect(profile.hemisphere, Hemisphere.southern);
    expect(profile.season, Season.winter);
  });

  test('unknown location falls back to an approximate profile', () {
    const service = ClimateService();
    final profile = service.resolve('Nowheresville', now: DateTime(2026, 1, 1));
    expect(profile.approximate, isTrue);
    expect(profile.season, Season.winter);
  });

  test('recommendations respect zone and season', () {
    const service = ClimateService();
    final tropical = service.resolve('Miami', now: DateTime(2026, 7, 1));
    final recs = service.recommendations(tropical, PlantDatabase.all);
    expect(recs, isNotEmpty);
    for (final p in recs) {
      expect(tropical.usdaZone, greaterThanOrEqualTo(p.minZone));
      expect(tropical.usdaZone, lessThanOrEqualTo(p.maxZone));
    }
  });

  test('lifecycle progress advances with elapsed time', () {
    final tomato = PlantDatabase.byId('tomato');
    final planted = DateTime.now().subtract(const Duration(days: 10));
    final progress = LifecycleProgress(plant: tomato, plantedOn: planted);
    expect(progress.daysElapsed, 10);
    expect(progress.fraction, greaterThan(0));
    expect(progress.fraction, lessThan(1));
    expect(progress.isHarvestReady, isFalse);
  });

  test('lifecycle reports harvest-ready once matured', () {
    final radish = PlantDatabase.byId('radish');
    final planted = DateTime.now().subtract(const Duration(days: 120));
    final progress = LifecycleProgress(plant: radish, plantedOn: planted);
    expect(progress.isHarvestReady, isTrue);
    expect(progress.stage, LifecycleStage.harvest);
  });
}
