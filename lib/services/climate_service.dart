import '../models/plant.dart';

enum Hemisphere { northern, southern }

/// Resolved growing context for a location at a point in time.
class ClimateProfile {
  const ClimateProfile({
    required this.locationLabel,
    required this.regionLabel,
    required this.usdaZone,
    required this.hemisphere,
    required this.season,
    required this.approximate,
  });

  /// Cleaned-up version of what the user typed.
  final String locationLabel;

  /// Human description of the climate, e.g. "USDA zone 8 · mild temperate".
  final String regionLabel;
  final int usdaZone;
  final Hemisphere hemisphere;
  final Season season;

  /// True when the zone had to be guessed (unknown city, non-US input).
  final bool approximate;

  String get zoneBand {
    if (usdaZone <= 4) return 'cold';
    if (usdaZone <= 6) return 'cool temperate';
    if (usdaZone <= 8) return 'mild temperate';
    if (usdaZone <= 10) return 'warm';
    return 'hot / subtropical';
  }
}

class ClimateService {
  const ClimateService();

  ClimateProfile resolve(String rawInput, {DateTime? now}) {
    final when = now ?? DateTime.now();
    final input = rawInput.trim();
    final digitsOnly = RegExp(r'^\d{5}(-\d{4})?$').hasMatch(input);

    if (digitsOnly) {
      final zip3 = int.parse(input.substring(0, 3));
      final zone = _zoneFromZip3(zip3);
      return ClimateProfile(
        locationLabel: 'ZIP ${input.substring(0, 5)}',
        regionLabel: 'USDA zone $zone · ${_bandFor(zone)}',
        usdaZone: zone,
        hemisphere: Hemisphere.northern,
        season: _seasonFor(when.month, Hemisphere.northern),
        approximate: false,
      );
    }

    final key = input.toLowerCase().split(',').first.trim();
    final city = _cities[key];
    if (city != null) {
      return ClimateProfile(
        locationLabel: _titleCase(key),
        regionLabel: 'USDA zone ${city.zone} · ${_bandFor(city.zone)}',
        usdaZone: city.zone,
        hemisphere: city.hemisphere,
        season: _seasonFor(when.month, city.hemisphere),
        approximate: false,
      );
    }

    // Unknown text input: assume a mild northern-hemisphere temperate climate.
    return ClimateProfile(
      locationLabel: input.isEmpty ? 'Your area' : _titleCase(input),
      regionLabel: 'Assumed USDA zone 7 · mild temperate',
      usdaZone: 7,
      hemisphere: Hemisphere.northern,
      season: _seasonFor(when.month, Hemisphere.northern),
      approximate: true,
    );
  }

  /// Plants that can be started outdoors now for this climate, best matches
  /// first (roughly: sooner to harvest and squarely in season).
  List<Plant> recommendations(
    ClimateProfile climate,
    List<Plant> catalogue,
  ) {
    final matches = catalogue.where((p) {
      final inZone =
          climate.usdaZone >= p.minZone && climate.usdaZone <= p.maxZone;
      final inSeason = p.seasons.contains(climate.season) ||
          _warmWinterException(p, climate);
      return inZone && inSeason;
    }).toList();

    matches.sort((a, b) {
      final byDays =
          a.averageDaysToMaturity.compareTo(b.averageDaysToMaturity);
      if (byDays != 0) return byDays;
      return a.name.compareTo(b.name);
    });
    return matches;
  }

  /// In warm zones (9+), cool-season crops that list winter can also be started
  /// through the fall/winter overlap.
  bool _warmWinterException(Plant p, ClimateProfile climate) {
    return climate.usdaZone >= 9 &&
        climate.season == Season.fall &&
        p.seasons.contains(Season.winter);
  }

  Season _seasonFor(int month, Hemisphere hemisphere) {
    // Northern meteorological seasons; shift by six months south of the equator.
    final m = hemisphere == Hemisphere.northern ? month : (month + 6 - 1) % 12 + 1;
    if (m == 12 || m <= 2) return Season.winter;
    if (m <= 5) return Season.spring;
    if (m <= 8) return Season.summer;
    return Season.fall;
  }

  String _bandFor(int zone) {
    if (zone <= 4) return 'cold';
    if (zone <= 6) return 'cool temperate';
    if (zone <= 8) return 'mild temperate';
    if (zone <= 10) return 'warm';
    return 'hot / subtropical';
  }

  /// Very rough USDA hardiness zone by 3-digit ZIP prefix. Approximate — real
  /// zones vary street by street — but good enough to steer recommendations.
  int _zoneFromZip3(int z) {
    if (z <= 49) return 6; // MA
    if (z <= 69) return 6; // RI / NH / ME
    if (z <= 89) return 5; // VT
    if (z <= 149) return 6; // NY upstate
    if (z <= 199) return 7; // NYC / NJ / PA east
    if (z <= 219) return 7; // DE / DC
    if (z <= 246) return 7; // MD / VA / WV
    if (z <= 268) return 7; // VA / WV
    if (z <= 289) return 8; // NC
    if (z <= 299) return 8; // SC
    if (z <= 319) return 8; // GA
    if (z <= 342) return 10; // FL north
    if (z <= 349) return 10; // FL central
    if (z <= 399) return 10; // FL south / panhandle mix
    if (z <= 427) return 6; // TN / AL / MS mix
    if (z <= 449) return 6; // OH
    if (z <= 469) return 5; // IN
    if (z <= 489) return 5; // MI
    if (z <= 499) return 5; // MI north
    if (z <= 519) return 4; // IA
    if (z <= 539) return 4; // MN / WI
    if (z <= 559) return 4; // MN
    if (z <= 599) return 4; // SD / ND / MT
    if (z <= 619) return 5; // IL
    if (z <= 659) return 6; // MO / KS
    if (z <= 679) return 6; // KS
    if (z <= 699) return 6; // NE
    if (z <= 729) return 8; // LA / AR
    if (z <= 749) return 7; // OK
    if (z <= 799) return 8; // TX
    if (z <= 829) return 5; // CO / WY
    if (z <= 849) return 6; // ID / UT
    if (z <= 859) return 9; // AZ
    if (z <= 864) return 9; // AZ
    if (z <= 879) return 6; // NM
    if (z <= 889) return 8; // NV south
    if (z <= 899) return 7; // NV
    if (z <= 908) return 10; // LA area CA
    if (z <= 928) return 10; // Southern CA
    if (z <= 935) return 9; // Central CA
    if (z <= 961) return 9; // Northern CA
    if (z <= 979) return 8; // OR
    if (z <= 994) return 8; // WA
    return 5; // AK
  }

  String _titleCase(String s) => s
      .split(' ')
      .where((w) => w.isNotEmpty)
      .map((w) => w[0].toUpperCase() + w.substring(1))
      .join(' ');

  static const Map<String, _City> _cities = {
    // North America
    'new york': _City(7, Hemisphere.northern),
    'boston': _City(6, Hemisphere.northern),
    'chicago': _City(6, Hemisphere.northern),
    'minneapolis': _City(4, Hemisphere.northern),
    'denver': _City(5, Hemisphere.northern),
    'seattle': _City(8, Hemisphere.northern),
    'portland': _City(8, Hemisphere.northern),
    'san francisco': _City(10, Hemisphere.northern),
    'los angeles': _City(10, Hemisphere.northern),
    'san diego': _City(10, Hemisphere.northern),
    'phoenix': _City(9, Hemisphere.northern),
    'las vegas': _City(9, Hemisphere.northern),
    'dallas': _City(8, Hemisphere.northern),
    'houston': _City(9, Hemisphere.northern),
    'austin': _City(8, Hemisphere.northern),
    'atlanta': _City(8, Hemisphere.northern),
    'miami': _City(11, Hemisphere.northern),
    'orlando': _City(10, Hemisphere.northern),
    'washington': _City(7, Hemisphere.northern),
    'philadelphia': _City(7, Hemisphere.northern),
    'detroit': _City(6, Hemisphere.northern),
    'toronto': _City(6, Hemisphere.northern),
    'vancouver': _City(8, Hemisphere.northern),
    'montreal': _City(5, Hemisphere.northern),
    'mexico city': _City(11, Hemisphere.northern),
    // Europe
    'london': _City(9, Hemisphere.northern),
    'manchester': _City(8, Hemisphere.northern),
    'dublin': _City(9, Hemisphere.northern),
    'paris': _City(8, Hemisphere.northern),
    'berlin': _City(7, Hemisphere.northern),
    'madrid': _City(9, Hemisphere.northern),
    'barcelona': _City(10, Hemisphere.northern),
    'rome': _City(10, Hemisphere.northern),
    'lisbon': _City(10, Hemisphere.northern),
    'amsterdam': _City(8, Hemisphere.northern),
    'stockholm': _City(6, Hemisphere.northern),
    'oslo': _City(5, Hemisphere.northern),
    'warsaw': _City(6, Hemisphere.northern),
    'athens': _City(10, Hemisphere.northern),
    // Rest of world
    'sydney': _City(11, Hemisphere.southern),
    'melbourne': _City(10, Hemisphere.southern),
    'brisbane': _City(11, Hemisphere.southern),
    'perth': _City(10, Hemisphere.southern),
    'auckland': _City(10, Hemisphere.southern),
    'wellington': _City(9, Hemisphere.southern),
    'cape town': _City(10, Hemisphere.southern),
    'johannesburg': _City(9, Hemisphere.southern),
    'buenos aires': _City(10, Hemisphere.southern),
    'santiago': _City(9, Hemisphere.southern),
    'sao paulo': _City(11, Hemisphere.southern),
    'são paulo': _City(11, Hemisphere.southern),
    'tokyo': _City(9, Hemisphere.northern),
    'delhi': _City(11, Hemisphere.northern),
    'mumbai': _City(12, Hemisphere.northern),
    'singapore': _City(13, Hemisphere.northern),
    'dubai': _City(12, Hemisphere.northern),
  };
}

class _City {
  const _City(this.zone, this.hemisphere);
  final int zone;
  final Hemisphere hemisphere;
}
