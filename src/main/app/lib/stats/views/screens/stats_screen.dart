import 'package:app/feed/views/components/feed_image.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/stats/model/stats.dart';
import 'package:app/stats/states/stats_state.dart';
import 'package:app/stats/views/components/no_stats.dart';
import 'package:app/stats/views/components/ranked_stats_card.dart';
import 'package:app/stats/views/components/summary_tile.dart';
import 'package:app/utils/models/breakpoints.dart';
import 'package:app/utils/utils.dart';
import 'package:app/utils/views/components/auto_leading_button.dart';
import 'package:app/utils/views/components/error_listener.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:material_loading_indicator/loading_indicator.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class StatsScreen extends StatelessWidget {
  /// above this width the tags and feeds rankings are shown side by side
  static const double twoColumnsMinWidth = 720;

  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locals = AppLocalizations.of(context)!;

    return BlocProvider(
      create: (context) => StatsCubit(StatsState()),
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(
            leading: NewskuAutoLeadingButton(),
            title: Text(locals.stats),
            actions: [IconButton(onPressed: () => context.read<StatsCubit>().getStats(), icon: Icon(Icons.refresh))],
          ),
          body: ErrorHandler<StatsCubit, StatsState>(
            child: BlocBuilder<StatsCubit, StatsState>(
              builder: (context, state) => state.loading
                  ? Center(child: LoadingIndicator())
                  : RefreshIndicator(
                      onRefresh: () => context.read<StatsCubit>().getStats(),
                      child: _StatsBody(stats: state.stats),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatsBody extends StatelessWidget {
  final Stats stats;

  const _StatsBody({required this.stats});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final locals = AppLocalizations.of(context)!;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final tags = stats.tagClicks;
    final feeds = stats.feedClicks;
    // every click is on an article of exactly one feed, so the feed clicks add up to the number of articles read
    final articlesRead = feeds.fold(0, (total, f) => total + f.clicks);

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= StatsScreen.twoColumnsMinWidth;

        final tiles = [
          SummaryTile(icon: Icons.auto_stories_outlined, label: locals.articlesRead, value: Text('$articlesRead')),
          SummaryTile(icon: Icons.rss_feed, label: locals.feedsRead, value: Text('${feeds.length}')),
          SummaryTile(icon: Icons.sell_outlined, label: locals.topTag, value: Text(tags.firstOrNull?.tag ?? '-')),
          SummaryTile(
            icon: Icons.emoji_events_outlined,
            label: locals.topFeed,
            value: feeds.isEmpty
                ? Text('-')
                : Row(
                    children: [
                      ClipRRect(
                        borderRadius: .circular(6),
                        child: FeedImage(item: feeds.first.feed, width: 22, height: 22),
                      ),
                      Gap(pu2),
                      Flexible(child: Text(feeds.first.feed.name ?? '', maxLines: 1, overflow: .ellipsis)),
                    ],
                  ),
          ),
        ];

        final tagsCard = RankedStatsCard(
          icon: Icons.sell_outlined,
          title: locals.tags,
          // side by side the page is wide enough for the full lists
          collapsible: !wide,
          subtitle: locals.tagStatsExplanation,
          items: tags.map((t) => RankedStat(label: t.tag, value: t.clicks)).toList(),
        );

        final feedsCard = RankedStatsCard(
          icon: Icons.rss_feed,
          title: locals.feeds,
          // side by side the page is wide enough for the full lists
          collapsible: !wide,
          subtitle: locals.feedStatsExplanation,
          items: feeds
              .map(
                (f) => RankedStat(
                  label: f.feed.name ?? '',
                  value: f.clicks,
                  leading: ClipRRect(
                    borderRadius: .circular(6),
                    child: FeedImage(item: f.feed, width: 24, height: 24),
                  ),
                ),
              )
              .toList(),
        );

        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(pu4, pu2, pu4, pu6 + bottomInset),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: BreakPoint.desktop.maxWidth),
              child: Column(
                crossAxisAlignment: .stretch,
                spacing: pu4,
                children: [
                  Text(locals.statsSubtitle, style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
                  if (wide)
                    _TileRow(children: tiles)
                  else ...[
                    _TileRow(children: tiles.sublist(0, 2)),
                    _TileRow(children: tiles.sublist(2)),
                  ],
                  if (tags.isEmpty && feeds.isEmpty)
                    NoStats()
                  else if (wide)
                    Row(
                      crossAxisAlignment: .start,
                      spacing: pu4,
                      children: [
                        Expanded(child: tagsCard),
                        Expanded(child: feedsCard),
                      ],
                    )
                  else ...[
                    tagsCard,
                    feedsCard,
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Row of equally sized summary tiles, all as tall as the tallest one
class _TileRow extends StatelessWidget {
  final List<Widget> children;

  const _TileRow({required this.children});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: .stretch,
        spacing: pu3,
        children: children.map((c) => Expanded(child: c)).toList(),
      ),
    );
  }
}
