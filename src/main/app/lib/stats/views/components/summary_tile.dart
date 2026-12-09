import 'package:app/utils/utils.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Small card highlighting a single figure at the top of the stats screen
class SummaryTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget value;

  const SummaryTile({super.key, required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(pu4),
      decoration: BoxDecoration(color: colors.surfaceContainer, borderRadius: .circular(20)),
      child: Column(
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: colors.primaryContainer, shape: BoxShape.circle),
            child: Icon(icon, size: 20, color: colors.onPrimaryContainer),
          ),
          Gap(pu3),
          DefaultTextStyle.merge(
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: .ellipsis,
            child: value,
          ),
          Gap(pu),
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
            maxLines: 1,
            overflow: .ellipsis,
          ),
        ],
      ),
    );
  }
}
