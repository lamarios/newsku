import 'dart:convert';

import 'package:app/feed/models/feed.dart';
import 'package:app/stats/model/stats.dart';
import 'package:app/stats/views/components/no_stats.dart';
import 'package:app/stats/views/components/ranked_stats_card.dart';
import 'package:app/router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nock/nock.dart';
import 'package:snaptest/snaptest.dart';

import '../helper_widget/test_app_setup_widget.dart';
import '../test_utils.dart';

final _stats = Stats(
  // more tags than RankedStatsCard.collapsedCount so the list can be expanded
  tagClicks: List.generate(12, (i) => TagClick(tag: 'tag ${i + 1}', clicks: 24 - i * 2)),
  feedClicks: [
    FeedClick(
      feed: Feed(id: '1', name: 'Ars Technica'),
      clicks: 18,
    ),
    FeedClick(
      feed: Feed(id: '2', name: 'The Verge'),
      clicks: 9,
    ),
    FeedClick(
      feed: Feed(id: '3', name: 'Polygon'),
      clicks: 4,
    ),
  ],
);

void main() {
  setUpAll(() {
    nock.init();
  });

  setUp(() async {
    await setupTests(loggedIn: true);
    nock.cleanAll();
  });

  void mockStats(Stats stats) {
    nock(validServerUrl).get('/api/clicks')
      ..query((Map<String, String> params) => true)
      ..reply(200, jsonEncode(stats.toJson()))
      ..persist(true);
  }

  testWidgets('Stats on a phone stack the rankings and collapse long lists', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(Size(400, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    mockStats(_stats);

    await tester.pumpWidget(DeepLinkTestSetup(route: LoggedInRoute(children: [StatsRoute()])));
    await tester.pumpAndSettle();

    await snap(name: 'stats_phone', matchToGolden: true);

    // summary: 18 + 9 + 4 clicks, 3 feeds, top tag and top feed
    expect(find.text('31'), findsOneWidget);
    expect(find.text('tag 1'), findsNWidgets(2));
    expect(find.text('Ars Technica'), findsNWidgets(2));

    // stacked: the feeds card is below the tags card
    final cards = find.byType(RankedStatsCard);
    expect(cards, findsNWidgets(2));
    expect(tester.getTopLeft(cards.at(1)).dy, greaterThan(tester.getBottomLeft(cards.at(0)).dy));

    // only the top 10 tags are visible until expanded
    expect(find.text('tag 12'), findsNothing);
    await tester.ensureVisible(find.text('Show all (12)'));
    await tester.tap(find.text('Show all (12)'));
    await tester.pumpAndSettle();
    expect(find.text('tag 12'), findsOneWidget);
    expect(find.text('Show less'), findsOneWidget);
  });

  testWidgets('Stats on a tablet show the full rankings side by side', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(Size(1200, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    mockStats(_stats);

    await tester.pumpWidget(DeepLinkTestSetup(route: LoggedInRoute(children: [StatsRoute()])));
    await tester.pumpAndSettle();

    await snap(name: 'stats_tablet', matchToGolden: true);

    final cards = find.byType(RankedStatsCard);
    expect(cards, findsNWidgets(2));
    expect(tester.getTopLeft(cards.at(0)).dy, tester.getTopLeft(cards.at(1)).dy);
    expect(tester.getTopLeft(cards.at(1)).dx, greaterThan(tester.getTopRight(cards.at(0)).dx));

    // there is enough room for the full lists, so nothing is collapsed
    expect(find.text('tag 12'), findsOneWidget);
    expect(find.textContaining('Show all'), findsNothing);
  });

  testWidgets('Stats without any click show the empty state', (WidgetTester tester) async {
    mockStats(Stats());

    await tester.pumpWidget(DeepLinkTestSetup(route: LoggedInRoute(children: [StatsRoute()])));
    await tester.pumpAndSettle();

    expect(find.byType(NoStats), findsOneWidget);
    expect(find.byType(RankedStatsCard), findsNothing);
  });
}
