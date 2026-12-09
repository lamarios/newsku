import 'package:app/feed/models/feed.dart';
import 'package:app/feed/models/feed_category.dart';
import 'package:app/feed/states/main_feed.dart';
import 'package:app/feed/views/components/feed_image.dart';
import 'package:app/utils/models/breakpoints.dart';
import 'package:app/utils/motion.dart';
import 'package:app/utils/utils.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Collapsible group of feeds in the feeds drawer
class DrawerFeedCategory extends StatefulWidget {
  final FeedCategory category;
  final List<Feed> feeds;
  final String? selectedFeedId;

  const DrawerFeedCategory({super.key, required this.category, required this.feeds, this.selectedFeedId});

  @override
  State<DrawerFeedCategory> createState() => _DrawerFeedCategoryState();
}

class _DrawerFeedCategoryState extends State<DrawerFeedCategory> {
  bool expanded = true;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final isMobile = BreakPoint.get(context) == .mobile;
    final cubit = context.read<MainFeedCubit>();
    final duration = durationOrZero(context, const Duration(milliseconds: 200));

    return Padding(
      padding: const EdgeInsets.only(bottom: pu2),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          InkWell(
            borderRadius: .circular(100),
            onTap: () => setState(() => expanded = !expanded),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(pu4, pu3, pu2, pu3),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.category.name,
                      style: textTheme.labelLarge?.copyWith(color: colors.onSurfaceVariant),
                      maxLines: 1,
                      overflow: .ellipsis,
                    ),
                  ),
                  Text(
                    '${widget.feeds.length}',
                    style: textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  Gap(pu),
                  AnimatedRotation(
                    turns: expanded ? 0 : -0.25,
                    duration: duration,
                    child: Icon(Icons.expand_more, size: 20, color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: duration,
            curve: Curves.easeInOutCubic,
            alignment: .topCenter,
            child: expanded
                ? Column(
                    crossAxisAlignment: .stretch,
                    children: widget.feeds
                        .map(
                          (f) => DrawerItem(
                            selected: f.id != null && f.id == widget.selectedFeedId,
                            leading: ClipRRect(
                              borderRadius: .circular(6),
                              child: FeedImage(item: f, width: 20, height: 20),
                            ),
                            label: f.name ?? '',
                            onTap: () {
                              cubit.selectFeed(f);
                              if (isMobile) {
                                cubit.toggleDrawer();
                              }
                            },
                          ),
                        )
                        .toList(),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// Pill shaped navigation entry of the feeds drawer, highlighted when [selected]
class DrawerItem extends StatelessWidget {
  final Widget leading;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const DrawerItem({super.key, required this.leading, required this.label, required this.onTap, this.selected = false});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final foreground = selected ? colors.onSecondaryContainer : colors.onSurface;

    return Material(
      color: selected ? colors.secondaryContainer : Colors.transparent,
      shape: const StadiumBorder(),
      clipBehavior: .antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: pu4, vertical: pu3),
          child: Row(
            children: [
              IconTheme.merge(
                data: IconThemeData(color: foreground, size: 20),
                child: leading,
              ),
              Gap(pu3),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: textTheme.labelLarge?.copyWith(
                    color: foreground,
                    fontWeight: selected ? FontWeight.w600 : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
