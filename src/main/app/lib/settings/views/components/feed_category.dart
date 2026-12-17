import 'dart:math' as math;

import 'package:app/feed/models/feed.dart';
import 'package:app/feed/models/feed_category.dart';
import 'package:app/feed/views/components/feed_image.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/router.dart';
import 'package:app/settings/states/feeds.dart';
import 'package:app/settings/views/components/dragged_feed.dart';
import 'package:app/utils/dialog.dart';
import 'package:app/utils/models/breakpoints.dart';
import 'package:app/utils/states/simple_cubit.dart';
import 'package:app/utils/utils.dart';
import 'package:app/utils/views/components/simple_cubit_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:motor/motor.dart';
import 'package:app/utils/motion.dart';

class FeedCategoryView extends StatelessWidget {
  final FeedCategory category;
  final List<Feed> feeds;

  const FeedCategoryView({super.key, required this.category, required this.feeds});

  Future<void> renameCategory(BuildContext context) async {
    final locals = AppLocalizations.of(context)!;
    String? newName = await showTextInputDialog(context, locals.rename, initialValue: category.name);
    if (context.mounted && newName != null) {
      context.read<FeedsSettingsCubit>().updateCategory(category.copyWith(name: newName));
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final locals = AppLocalizations.of(context)!;
    var cubit = context.read<FeedsSettingsCubit>();

    // slivers so that only the feeds on screen get built, a category can hold a lot of them
    return SimpleCubitView<bool>(
      initialValue: true,
      builder: (context, expanded) {
        final simpleCubit = context.read<SimpleCubit<bool>>();
        return SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: .stretch,
                children: [
                  Gap(pu2),
                  InkWell(
                    onTap: () => simpleCubit.setValue(!expanded),
                    child: Row(
                      spacing: pu2,
                      children: [
                        SingleMotionBuilder(
                          value: expanded ? 0 : math.pi,
                          from: 0,
                          motion: motionOrNone(context, MaterialSpringMotion.expressiveEffectsSlow()),
                          builder: (BuildContext context, double value, Widget? child) =>
                              Transform.rotate(angle: value, child: child),
                          child: Icon(Icons.expand_less),
                        ),
                        Expanded(
                          child: Text(
                            category.id == null ? locals.uncategorized : category.name,
                            style: textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (expanded) ...[
                    if (category.id != null)
                      Row(
                        children: [
                          TextButton.icon(
                            onPressed: () => renameCategory(context),
                            label: Text(locals.rename),
                            icon: Icon(Icons.edit),
                          ),
                          TextButton.icon(
                            onPressed: () => okCancelDialog(
                              context,
                              title: locals.delete,
                              content: Text(locals.deleteCategoryExplanation),
                              onOk: () => cubit.deleteCategory(category),
                            ),
                            label: Text(locals.delete),
                            icon: Icon(Icons.delete),
                          ),
                        ],
                      ),
                    Gap(8),
                    if (feeds.isEmpty) Text(locals.noFeedInCategory, style: textTheme.labelSmall),
                  ],
                ],
              ),
            ),
            if (expanded)
              SliverList.builder(
                itemCount: feeds.length,
                itemBuilder: (context, index) => _FeedTile(key: ValueKey(feeds[index].id), feed: feeds[index]),
              ),
          ],
        );
      },
    );
  }
}

class _FeedTile extends StatelessWidget {
  final Feed feed;

  const _FeedTile({super.key, required this.feed});

  @override
  Widget build(BuildContext context) {
    final locals = AppLocalizations.of(context)!;
    final cubit = context.read<FeedsSettingsCubit>();

    return ListTile(
      leading: Draggable<Feed>(
        feedback: DraggedFeed(feed: feed),
        onDragStarted: cubit.dragStarted,
        onDragEnd: cubit.dragEnded,
        onDragCompleted: () => cubit.dragEnded(null),
        onDraggableCanceled: (velocity, offset) => cubit.dragEnded(null),
        data: feed,
        child: Icon(Icons.drag_handle),
      ),
      title: Row(
        spacing: pu,
        children: [
          ClipRRect(
            borderRadius: .circular(20),
            child: FeedImage(item: feed, width: 20, height: 20),
          ),
          Expanded(child: Text(feed.name ?? '')),
        ],
      ),
      subtitle: SelectableText(feed.url ?? ''),
      trailing: Row(
        mainAxisAlignment: .end,
        crossAxisAlignment: .center,
        mainAxisSize: .min,
        children: [
          _ErrorButton(feed: feed),
          IconButton(
            onPressed: () {
              okCancelDialog(
                context,
                title: locals.deleteFeed,
                content: Text(locals.deleteFeedMessage),
                onOk: () => cubit.deleteFeed(feed),
              );
            },
            icon: Icon(Icons.delete),
          ),
        ],
      ),
    );
  }
}

class FeedCategoryDragTarget extends StatelessWidget {
  final FeedCategory category;

  const FeedCategoryDragTarget({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final locals = AppLocalizations.of(context)!;

    var cubit = context.read<FeedsSettingsCubit>();
    return DragTarget<Feed>(
      onAcceptWithDetails: (details) => cubit.setFeedCategory(category, details),
      builder: (context, List<Feed?> candidates, List<dynamic> rejected) {
        return Padding(
          padding: .all(pu),
          child: SingleMotionBuilder(
            from: 0,
            value: candidates.isNotEmpty ? 1 : 0,
            motion: motionOrNone(context, MaterialSpringMotion.expressiveSpatialDefault()),
            builder: (context, value, child) => Container(
              padding: EdgeInsets.all(pu2),
              margin: .only(bottom: pu2, left: pu, right: pu),
              decoration: BoxDecoration(
                borderRadius: .circular(pu3),
                border: Border.all(color: colors.primary),
                color: Color.lerp(colors.surface, colors.primary, value) ?? colors.surface,
              ),
              child: child,
            ),
            child: Text(category.id == null ? locals.uncategorized : category.name, style: textTheme.bodyLarge),
          ),
        );
      },
    );
  }
}

class _ErrorButton extends StatelessWidget {
  final Feed feed;

  const _ErrorButton({required this.feed});

  void openErrors(BuildContext context) {
    AutoRouter.of(context).push(FeedErrorsRoute(feed: feed));
  }

  @override
  Widget build(BuildContext context) {
    final device = BreakPoint.get(context);
    final colors = Theme.of(context).colorScheme;

    final locals = AppLocalizations.of(context)!;
    final hasErrors = feed.lastRefreshErrors > 0;

    var icon = Icon(
      hasErrors ? Icons.error_outline : Icons.check,
      color: hasErrors ? colors.error : Colors.lightGreen.withValues(alpha: 0.5),
    );

    return Tooltip(
      message: locals.duringLastRefreshAttempt,
      child: device == .mobile
          ? IconButton(onPressed: () => openErrors(context), icon: icon)
          : TextButton.icon(
              onPressed: () => openErrors(context),
              icon: icon,
              label: Text(
                locals.nErrors(feed.lastRefreshErrors),
                style: TextStyle(color: hasErrors ? colors.error : colors.onSurface.withValues(alpha: 0.5)),
              ),
            ),
    );
  }
}
