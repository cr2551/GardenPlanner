import 'package:flutter/material.dart';

import '../data/plant_database.dart';
import '../models/plant.dart';
import '../services/climate_service.dart';
import '../services/garden_store.dart';
import '../widgets/plant_card.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({
    super.key,
    required this.location,
    required this.onLocationChanged,
    required this.onPlantAdded,
  });

  final String location;
  final ValueChanged<String> onLocationChanged;
  final VoidCallback onPlantAdded;

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  static const _service = ClimateService();

  late final TextEditingController _controller =
      TextEditingController(text: widget.location);
  ClimateProfile? _climate;
  PlantCategory? _filter;

  @override
  void initState() {
    super.initState();
    if (widget.location.trim().isNotEmpty) {
      _climate = _service.resolve(widget.location);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    FocusScope.of(context).unfocus();
    widget.onLocationChanged(text);
    setState(() => _climate = _service.resolve(text));
  }

  Future<void> _add(Plant plant) async {
    await GardenStore.instance.add(plant.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${plant.emoji} ${plant.name} planted in your garden'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    widget.onPlantAdded();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final climate = _climate;

    final recommendations = climate == null
        ? const <Plant>[]
        : _service
            .recommendations(climate, PlantDatabase.all)
            .where((p) => _filter == null || p.category == _filter)
            .toList();

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('What can I grow?',
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(
                    'Enter your ZIP code or city. Recommendations use your '
                    'climate zone and the time of year.',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _search(),
                    decoration: InputDecoration(
                      hintText: 'e.g. 94103 or Seattle',
                      prefixIcon: const Icon(Icons.location_on_outlined),
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      suffixIcon: Padding(
                        padding: const EdgeInsets.all(6),
                        child: FilledButton(
                          onPressed: _search,
                          child: const Text('Find'),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (climate != null) _ClimateHeader(climate: climate),
                  if (climate != null) ...[
                    const SizedBox(height: 12),
                    _CategoryFilter(
                      selected: _filter,
                      onChanged: (c) => setState(() => _filter = c),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${recommendations.length} plant'
                      '${recommendations.length == 1 ? '' : 's'} to sow now',
                      style: theme.textTheme.labelLarge
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (climate == null)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _EmptyPrompt(
                onExample: (v) {
                  _controller.text = v;
                  _search();
                },
              ),
            )
          else if (recommendations.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                  child: Text('No plants match this filter for the season.'),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              sliver: AnimatedBuilder(
                animation: GardenStore.instance,
                builder: (context, _) => SliverList.builder(
                  itemCount: recommendations.length,
                  itemBuilder: (context, i) {
                    final plant = recommendations[i];
                    return PlantCard(
                      plant: plant,
                      inGarden: GardenStore.instance.contains(plant.id),
                      onAdd: () => _add(plant),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ClimateHeader extends StatelessWidget {
  const _ClimateHeader({required this.climate});
  final ClimateProfile climate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const seasonEmoji = {
      Season.spring: '🌷',
      Season.summer: '☀️',
      Season.fall: '🍂',
      Season.winter: '❄️',
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.place, size: 18, color: scheme.onPrimaryContainer),
              const SizedBox(width: 6),
              Text(
                climate.locationLabel,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const Spacer(),
              Text(
                '${seasonEmoji[climate.season]} ${climate.season.label}',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            climate.regionLabel,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: scheme.onPrimaryContainer),
          ),
          if (climate.approximate) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.info_outline,
                    size: 14, color: scheme.onPrimaryContainer),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Location not recognised — showing a general temperate '
                    'estimate. Try a nearby major city or a US ZIP code.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryFilter extends StatelessWidget {
  const _CategoryFilter({required this.selected, required this.onChanged});
  final PlantCategory? selected;
  final ValueChanged<PlantCategory?> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('All'),
            selected: selected == null,
            onSelected: (_) => onChanged(null),
          ),
          const SizedBox(width: 8),
          for (final c in PlantCategory.values) ...[
            ChoiceChip(
              avatar: Icon(c.icon, size: 16),
              label: Text(c.label),
              selected: selected == c,
              onSelected: (_) => onChanged(c),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _EmptyPrompt extends StatelessWidget {
  const _EmptyPrompt({required this.onExample});
  final ValueChanged<String> onExample;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const examples = ['94103', 'Seattle', 'Chicago', 'Miami', 'London', 'Sydney'];
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('🌱', style: theme.textTheme.displayMedium),
          const SizedBox(height: 12),
          Text(
            'Tell me where you are',
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'and I\'ll show what to plant this ${_currentSeasonWord()}.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final e in examples)
                ActionChip(
                  label: Text(e),
                  onPressed: () => onExample(e),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static String _currentSeasonWord() {
    final m = DateTime.now().month;
    if (m == 12 || m <= 2) return 'winter';
    if (m <= 5) return 'spring';
    if (m <= 8) return 'summer';
    return 'fall';
  }
}
