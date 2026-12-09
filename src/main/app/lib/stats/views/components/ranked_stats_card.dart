import 'package:app/l10n/app_localizations.dart';
import 'package:app/stats/views/components/stat_bar.dart';
import 'package:app/utils/motion.dart';
import 'package:app/utils/utils.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

class RankedStat {
  final String label;
  final int value;
  final Widget? leading;

  const RankedStat({required this.label, required this.value, this.leading});
}

/// Card listing [items] (expected sorted by value, descending) as a ranking with proportional bars
class RankedStatsCard extends StatefulWidget {
  /// how many items are shown before the user expands the list
  static const int collapsedCount = 10;

  final IconData icon;
  final String title;
  final String subtitle;
  final List<RankedStat> items;

  /// when false every item is always shown and there is no show all / show less toggle
  final bool collapsible;

  const RankedStatsCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.items,
    this.collapsible = true,
  });

  @override
  State<RankedStatsCard> createState() => _RankedStatsCardState();
}

class _RankedStatsCardState extends State<RankedStatsCard> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final locals = AppLocalizations.of(context)!;

    final items = widget.items;
    final max = items.isEmpty ? 0 : items.first.value;
    final canExpand = widget.collapsible && items.length > RankedStatsCard.collapsedCount;
    final shown = expanded || !canExpand ? items : items.take(RankedStatsCard.collapsedCount);

    return Container(
      padding: const EdgeInsets.all(pu4),
      decoration: BoxDecoration(color: colors.surfaceContainer, borderRadius: .circular(24)),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Row(
            children: [
              Icon(widget.icon, size: 20, color: colors.primary),
              Gap(pu2),
              Expanded(child: Text(widget.title, style: textTheme.titleMedium)),
              Text('${items.length}', style: textTheme.labelLarge?.copyWith(color: colors.onSurfaceVariant)),
            ],
          ),
          Gap(pu1),
          Text(widget.subtitle, style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
          Gap(pu3),
          AnimatedSize(
            duration: durationOrZero(context, const Duration(milliseconds: 250)),
            curve: Curves.easeInOutCubic,
            alignment: .topCenter,
            child: Column(
              crossAxisAlignment: .stretch,
              children: shown.indexed
                  .map((e) => _RankedRow(key: ValueKey(e.$2.label), rank: e.$1 + 1, stat: e.$2, max: max))
                  .toList(),
            ),
          ),
          if (canExpand) ...[
            Gap(pu2),
            Align(
              alignment: .centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => expanded = !expanded),
                icon: Icon(expanded ? Icons.expand_less : Icons.expand_more),
                label: Text(expanded ? locals.showLess : locals.showAll(items.length)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RankedRow extends StatelessWidget {
  final int rank;
  final RankedStat stat;
  final int max;

  const _RankedRow({super.key, required this.rank, required this.stat, required this.max});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final podium = rank <= 3;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: pu2),
      child: Row(
        children: [
          // podium ranks get a filled badge so the top of the ranking stands out
          Container(
            width: 28,
            height: 28,
            alignment: .center,
            decoration: BoxDecoration(
              color: podium ? colors.primaryContainer : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$rank',
              style: textTheme.labelMedium?.copyWith(
                color: podium ? colors.onPrimaryContainer : colors.onSurfaceVariant,
                fontWeight: podium ? FontWeight.w700 : null,
              ),
            ),
          ),
          Gap(pu3),
          if (stat.leading != null) ...[stat.leading!, Gap(pu3)],
          Expanded(
            child: Column(
              crossAxisAlignment: .stretch,
              spacing: pu2,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(stat.label, style: textTheme.bodyMedium, maxLines: 1, overflow: .ellipsis),
                    ),
                    Gap(pu2),
                    Text(
                      '${stat.value}',
                      style: textTheme.labelLarge?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                    ),
                  ],
                ),
                StatBar(value: stat.value, max: max, color: podium ? colors.primary : colors.secondary),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
