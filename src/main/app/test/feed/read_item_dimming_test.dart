import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:app/feed/models/feed.dart';
import 'package:app/feed/models/feed_item.dart';
import 'package:app/feed/views/components/big_grid_item.dart';
import 'package:app/feed/views/components/big_grid_picture_item.dart';
import 'package:app/feed/views/components/headline.dart';
import 'package:app/feed/views/components/headline_picture.dart';
import 'package:app/feed/views/components/item_title.dart';
import 'package:app/feed/views/components/search_result.dart';
import 'package:app/feed/views/components/small_grid_item.dart';
import 'package:app/feed/views/components/top_stories.dart';
import 'package:app/identity/states/identity.dart';
import 'package:app/layouts/models/layout_block.dart';
import 'package:app/main.dart';
import 'package:app/user/models/read_item_handling.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nock/nock.dart';

import '../helper_widget/test_app_setup_widget.dart';
import '../test_utils.dart';

// the test user dims read items
final _read = FeedItem(
  id: 'aaaa',
  title: 'My title',
  description: 'item description',
  importance: 50,
  timeCreated: DateTime.utc(2026, 1, 1).millisecondsSinceEpoch,
  read: true,
  tags: ['tag1'],
  feed: Feed(id: 'feed-id', name: 'feed name'),
);

void main() {
  setUpAll(() => nock.init());

  setUp(() async {
    await setupTests(loggedIn: true);
    nock.cleanAll();
  });

  Future<void> disableDimming() async {
    final user = jsonDecode(loadFixture('user.json')) as Map<String, dynamic>;
    nock(validServerUrl).get('/api/users').reply(200, jsonEncode({...user, 'readItemHandling': 'none'}));
    await getIt.get<IdentityCubit>().getUser();
    expect(getIt.get<IdentityCubit>().currentUser?.readItemHandling, ReadItemHandling.none);
  }

  final boundary = GlobalKey();

  Future<Uint8List> render(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      TestSetup(
        child: RepaintBoundary(
          key: boundary,
          child: Builder(
            builder: (context) => ColoredBox(
              color: Theme.of(context).colorScheme.surface,
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final render = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    return (await tester.runAsync(() async {
      final image = await render.toImage();
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      return data!.buffer.asUint8List();
    }))!;
  }

  final blocks = <String, Widget Function(FeedItem)>{
    'big grid': (item) => SizedBox(height: 450, width: 400, child: BigGridItem(item: item)),
    'big grid picture': (item) => SizedBox(height: 450, width: 400, child: BigGridPictureItem(item: item)),
    'small grid': (item) => SizedBox(height: 150, width: 400, child: SmallGridItem(item: item)),
    'search result': (item) => SearchResult(item: item),
    'headline': (item) => Headline(item: item),
    'headline picture': (item) => HeadlinePicture(item: item),
  };

  for (final MapEntry(key: name, value: build) in blocks.entries) {
    testWidgets('A read $name looks the same as with a 0.5 opacity', (tester) async {
      final actual = await render(tester, build(_read));

      await tester.runAsync(() => disableDimming());
      final expected = await render(tester, Opacity(opacity: 0.5, child: build(_read)));

      var maxDifference = 0;
      for (var i = 0; i < expected.length; i++) {
        final difference = (expected[i] - actual[i]).abs();
        if (difference > maxDifference) maxDifference = difference;
      }
      // out of 255, blending rounds differently, mostly on gradients
      expect(maxDifference, lessThanOrEqualTo(3));
    });
  }

  testWidgets('Read top stories fade towards the color of their card', (tester) async {
    await render(
      tester,
      TopStories(
        items: [
          _read,
          _read.copyWith(id: 'bbbb'),
        ],
        block: LayoutBlock(type: .topStories, order: 1),
      ),
    );

    final card = Theme.of(tester.element(find.byType(TopStories))).colorScheme.surfaceContainerHigh;
    final overlays = tester
        .widgetList<DecoratedBox>(find.ancestor(of: find.byType(ItemTitle), matching: find.byType(DecoratedBox)))
        .where((box) => box.position == DecorationPosition.foreground)
        .map((box) => (box.decoration as BoxDecoration).color);
    expect(overlays, [card.withValues(alpha: 0.5), card.withValues(alpha: 0.5)]);
  });
}
