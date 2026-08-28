import 'package:flutter/material.dart';

import '../data/plant_database.dart';
import '../models/garden_entry.dart';
import '../models/lifecycle.dart';
import '../models/plant.dart';
import '../services/garden_store.dart';
import '../widgets/lifecycle_bar.dart';
import '../widgets/plant_card.dart';

class GardenScreen extends StatelessWidget {
  const GardenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SafeArea(
      child: AnimatedBuilder(
        animation: GardenStore.instance,
        builder: (context, _) {
          final store = GardenStore.instance;
          final entries = [...store.entries]
            ..sort((a, b) => b.plantedOn.compareTo(a.plantedOn));

          final progresses = entries
              .map((e) => LifecycleProgress(
                    plant: PlantDatabase.byId(e.plantId),
                    plantedOn: e.plantedOn,
                  ))
              .toList();
          final readyCount =
              progresses.where((p) => p.isHarvestReady).length;

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('My Garden',
                          style: theme.textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(
                        entries.isEmpty
                            ? 'Nothing growing yet.'
                            : '${entries.length} plant'
                                '${entries.length == 1 ? '' : 's'} growing'
                                '${readyCount > 0 ? '  ·  $readyCount ready to harvest 🧺' : ''}',
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
              if (entries.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyGarden(),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  sliver: SliverList.builder(
                    itemCount: entries.length,
                    itemBuilder: (context, i) => _GardenTile(
                      entry: entries[i],
                      progress: progresses[i],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _GardenTile extends StatelessWidget {
  const _GardenTile({required this.entry, required this.progress});

  final GardenEntry entry;
  final LifecycleProgress progress;

  Future<void> _editDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: entry.plantedOn,
      firstDate: DateTime.now().subtract(const Duration(days: 400)),
      lastDate: DateTime.now(),
      helpText: 'When did you plant this?',
    );
    if (picked != null) {
      await GardenStore.instance.updatePlantedOn(entry.id, picked);
    }
  }

  Future<void> _confirmRemove(BuildContext context, Plant plant) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove ${plant.name}?'),
        content: const Text('This takes it out of your garden. '
            'You can add it again from Discover.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (yes ?? false) {
      await GardenStore.instance.remove(entry.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final plant = PlantDatabase.byId(entry.plantId);
    final accent = categoryColor(plant.category, scheme);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child:
                      Text(plant.emoji, style: const TextStyle(fontSize: 24)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plant.name,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Planted ${_relativeDays(progress.daysElapsed)} · '
                        '${_fullDate(entry.plantedOn)}',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'date') _editDate(context);
                    if (v == 'remove') _confirmRemove(context, plant);
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'date',
                      child: ListTile(
                        leading: Icon(Icons.event),
                        title: Text('Change plant date'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'remove',
                      child: ListTile(
                        leading: Icon(Icons.delete_outline),
                        title: Text('Remove from garden'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: LifecycleBar(progress: progress),
            ),
            const SizedBox(height: 12),
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: progress.isHarvestReady
                    ? scheme.tertiaryContainer
                    : scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    progress.isHarvestReady
                        ? Icons.celebration
                        : Icons.eco_outlined,
                    size: 16,
                    color: progress.isHarvestReady
                        ? scheme.onTertiaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      progress.statusLine,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: progress.isHarvestReady
                            ? scheme.onTertiaryContainer
                            : scheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _relativeDays(int days) {
    if (days <= 0) return 'today';
    if (days == 1) return 'yesterday';
    if (days < 14) return '$days days ago';
    if (days < 60) return '${(days / 7).round()} weeks ago';
    return '${(days / 30).round()} months ago';
  }

  static String _fullDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}

class _EmptyGarden extends StatelessWidget {
  const _EmptyGarden();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('🪴', style: theme.textTheme.displayMedium),
          const SizedBox(height: 12),
          Text('Your garden is empty',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            'Head to Discover, find a plant that suits your area and season, '
            'and tap "Add to my garden". It will show up here with a growth '
            'tracker.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
