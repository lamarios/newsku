import 'dart:io';

import 'package:app/feed/models/feed.dart';
import 'package:app/feed/models/feed_item.dart';
import 'package:app/feed/views/components/feed_item_image.dart';
import 'package:app/feed/views/components/headline.dart';
import 'package:app/feed/views/components/item_title.dart';
import 'package:app/feed/views/components/search_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nock/nock.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../helper_widget/test_app_setup_widget.dart';
import '../test_utils.dart';

class _FakeUrlLauncher extends Fake with MockPlatformInterfaceMixin implements UrlLauncherPlatform {
  final List<String> launched = [];

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched.add(url);
    return true;
  }
}

final _item = FeedItem(
  id: 'aaaa',
  guid: 'aaa',
  url: 'http://test.com/aaa',
  description: 'item description',
  content: 'item content',
  importance: 50,
  timeCreated: DateTime.utc(2026, 1, 1).millisecondsSinceEpoch,
  title: 'My title',
  read: true,
  tags: ['tag1'],
  feed: Feed(id: 'feed-id', name: 'feed name'),
);

void main() {
  late _FakeUrlLauncher launcher;

  setUpAll(() {
    nock.init();
  });

  setUp(() async {
    await setupTests(loggedIn: true);
    nock.cleanAll();
    launcher = _FakeUrlLauncher();
    UrlLauncherPlatform.instance = launcher;
  });

  // Taps a point where the block paints nothing (transparent background) and checks the article still opens.
  Future<void> tapEmptySpaceAndExpectLaunch(WidgetTester tester, Offset emptySpot) async {
    // the click tracking call is fire-and-forget, we only need it not to hit the network
    nock(
      validServerUrl,
    ).put('/api/feeds/items/${_item.id}/click', (List<int> body, ContentType? contentType) => true).reply(200, '');

    await tester.tapAt(emptySpot);
    await tester.pumpAndSettle();

    expect(launcher.launched, [_item.url]);
  }

  testWidgets('Search result opens the article when tapping the gap between image and text', (tester) async {
    await tester.pumpWidget(TestSetup(child: SearchResult(item: _item)));
    await tester.pumpAndSettle();

    final imageRight = tester.getTopRight(find.byType(FeedItemImage));
    final titleLeft = tester.getTopLeft(find.byType(ItemTitle));
    final imageCenterY = tester.getCenter(find.byType(FeedItemImage)).dy;
    expect(titleLeft.dx - imageRight.dx, greaterThan(0), reason: 'there should be an empty gap to tap');

    await tapEmptySpaceAndExpectLaunch(tester, Offset((imageRight.dx + titleLeft.dx) / 2, imageCenterY));
  });

  testWidgets('Headline opens the article when tapping the gap between image and title', (tester) async {
    await tester.pumpWidget(TestSetup(child: Headline(item: _item)));
    await tester.pumpAndSettle();

    final imageBottom = tester.getBottomLeft(find.byType(FeedItemImage)).dy;
    final titleTop = tester.getTopLeft(find.byType(ItemTitle)).dy;
    final centerX = tester.getCenter(find.byType(Headline)).dx;
    expect(titleTop - imageBottom, greaterThan(0), reason: 'there should be an empty gap to tap');

    await tapEmptySpaceAndExpectLaunch(tester, Offset(centerX, (imageBottom + titleTop) / 2));
  });
}
