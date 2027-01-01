import 'package:app/feed/models/feed.dart';
import 'package:app/feed/models/feed_category.dart';
import 'package:app/feed/models/feed_item.dart';
import 'package:app/feed/states/main_feed.dart';
import 'package:app/feed/views/components/date_bar.dart';
import 'package:app/feed/views/components/feed_drawer_animation.dart';
import 'package:app/feed/views/components/feed_image.dart';
import 'package:app/feed/views/components/search_result.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/layouts/models/layout_block.dart';
import 'package:app/utils/utils.dart';
import 'package:app/utils/views/components/sliver_overlap_builder.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:gap/gap.dart';
import 'package:logging/logging.dart';
import 'package:sliver_tools/sliver_tools.dart';

class FeedUtils {
  static final Logger _log = Logger('FeedUtils');

  static List<Widget> buildSingleFeedSliver({
    required BuildContext context,
    Feed? feed,
    required List<FeedItem> items,
  }) {
    if (feed == null) {
      return [];
    }

    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final cubit = context.read<MainFeedCubit>();

    return [
      FeedSliverPadding(
        sliver: SliverAppBar(
          // the main app bar above already accounts for the status bar
          primary: false,
          pinned: true,
          backgroundColor: colors.surface,
          scrolledUnderElevation: 0,
          actions: [IconButton(onPressed: () => cubit.selectFeed(null), icon: Icon(Icons.close))],
          title: Row(
            children: [
              ClipRRect(
                borderRadius: .circular(30),
                child: FeedImage(item: feed, width: 30, height: 30),
              ),
              Gap(pu4),
              Expanded(child: Text(feed.name ?? '', style: textTheme.titleLarge)),
            ],
          ),
        ),
      ),
      FeedSliverPadding(
        sliver: SliverList.builder(
          itemCount: items.length,
          itemBuilder: (context, index) =>
              SearchResult(key: ValueKey(items[index].id), item: items[index], fullDate: true, noDimming: true),
        ),
      ),
    ];
  }

  /// Distributes [items] in [blocks], in order. Each block takes the first items left that match its category, up to its
  /// size, and the last one takes everything that is left. Blocks that end up empty are left out.
  ///
  /// This runs for every loaded day each time the feed is rebuilt.
  @visibleForTesting
  static List<({LayoutBlock block, List<FeedItem> items})> splitIntoBlocks(
    List<FeedItem> items,
    List<LayoutBlock> blocks,
  ) {
    final result = <({LayoutBlock block, List<FeedItem> items})>[];
    var remaining = items;

    for (final (index, block) in blocks.indexed) {
      if (remaining.isEmpty) {
        break;
      }
      if (index == blocks.length - 1) {
        result.add((block: block, items: remaining));
        break;
      }

      final blockSize = block.type.fixedItemSize ?? block.settings?.items ?? 0;
      final categoryId = block.settings?.categoryId;
      final taken = <FeedItem>[];
      final left = <FeedItem>[];
      for (final item in remaining) {
        final fits = taken.length < blockSize && (categoryId == null || item.feed?.category?.id == categoryId);
        (fits ? taken : left).add(item);
      }

      if (taken.isNotEmpty) {
        result.add((block: block, items: taken));
      }
      remaining = left;
    }

    return result;
  }

  static Widget buildDaySliver({
    required BuildContext context,
    required DateTimeRange<DateTime> timeRange,
    required List<FeedItem> immutableItems,
    required List<LayoutBlock> blocks,
    required List<FeedCategory> categories,
    required int readItems,
  }) {
    final locals = AppLocalizations.of(context)!;

    List<Widget> slivers = [];
    _log.fine(
      'Building Slivers, TimeRange: $timeRange, Layout blocks: ${blocks.length}, Items: ${immutableItems.length}',
    );

    for (final (:block, items: blockItems) in splitIntoBlocks(immutableItems, blocks)) {
      _log.fine('Adding block ${block.type} with ${blockItems.length} items');
      slivers.add(
        SliverPadding(
          padding: .only(bottom: pu4),
          sliver: block.type.getSliver(context: context, items: blockItems, block: block, categories: categories),
        ),
      );
    }

    /*
    for (int i = 0; i < slivers.length; i++) {
      slivers[i] = SliverPadding(
        padding: padding,
        sliver: SliverStickyHeader.builder(
          builder: (context, state) => DateBar(date: timeRange.end, isPinned: state.isPinned, isFirst: i == 0),

          sliver: slivers[i],
        ),
      );
    }
*/

    if (readItems > 0) {
      final colors = Theme.of(context).colorScheme;
      final textTheme = Theme.of(context).textTheme;

      slivers.add(
        SliverPadding(
          padding: .only(top: pu4),
          sliver: SliverToBoxAdapter(
            child: Row(
              mainAxisAlignment: .center,
              spacing: pu2,
              children: [
                Icon(Icons.task_alt, color: colors.secondary, size: 15),
                Text(locals.readItems(readItems), style: textTheme.bodySmall?.copyWith(color: colors.secondary)),
              ],
            ),
          ),
        ),
      );
    }

    return SliverOverlapBuilder(
      // DateBar only needs to know how much of the status bar is covered
      maxOverlap: MediaQuery.paddingOf(context).top,
      builder: (context, overlap) => SliverStickyHeader.builder(
        // the header doesn't take layout space, DateBarSpacer reserves it, see DateBarSpacer
        overlapsContent: true,
        builder: (context, state) => DateBar(
          date: timeRange.end,
          isPinned: state.isPinned,
          isFirst: true,
          padding: FeedDrawerAnimation.paddingOf(context),
          overlap: overlap,
        ),
        sliver: FeedSliverPadding(
          sliver: MultiSliver(
            children: [
              SliverToBoxAdapter(child: DateBarSpacer(date: timeRange.end)),
              ...slivers,
            ],
          ),
        ),
      ),
    );
  }
}
