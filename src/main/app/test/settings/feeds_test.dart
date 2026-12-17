import 'dart:convert';

import 'package:app/feed/models/feed_category.dart';
import 'package:app/settings/views/components/feed_category.dart';
import 'package:app/settings/views/tabs/feeds.dart';
import 'package:app/utils/views/components/drag_auto_scroll.dart';
import 'package:app/utils/views/components/error_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nock/nock.dart';
import 'package:snaptest/snaptest.dart';

import '../helper_widget/test_app_setup_widget.dart';
import '../test_utils.dart';

void main() {
  setUpAll(() {
    nock.init();
  });

  setUp(() async {
    await setupTests(loggedIn: true);
    nock.cleanAll();

    nock(validServerUrl).get('/api/users')
      ..reply(200, loadFixture('user.json'))
      ..persist(true);
  });

  testWidgets('Test happy path', (WidgetTester tester) async {
    final interceptor = nock(validServerUrl).get('/api/feeds')..reply(200, loadFixture('feeds.json'));
    final feedCategoryInterceptor = nock(validServerUrl).get('/api/feed-categories')..reply(200, '[]');

    await tester.pumpWidget(TestSetup(child: FeedsSettingsTab()));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorDialog), findsNothing);
    expect(interceptor.isDone, true);
    expect(feedCategoryInterceptor.isDone, true);

    await snap(name: 'feed_settings', matchToGolden: true);
    // one of the feeds has errors so we expect them to show up
    expect(find.textContaining('1337'), findsOneWidget);

    // now we want to add a feed
    final textField = find.byType(TextField);
    expect(textField, findsOneWidget);

    final putFeed = nock(validServerUrl).put('/api/feeds', (body) => true)..reply(200, loadFixture('one_feed.json'));
    nock(validServerUrl).get('/api/feeds')
      ..reply(200, loadFixture('feeds.json'))
      ..persist(true);

    await tester.enterText(textField, "http://someurl.com");
    await tester.tap(find.text('Add feed'));
    await tester.pumpAndSettle();

    expect(putFeed.isDone, true);

    /*
    issue with the delete button not triggering during test only


    final deleteFeed = nock(validServerUrl).delete('/api/feeds/1')..reply(200, 'true');

    final deleteButton = find.byKey(Key('delete_button')).first;
    expect(deleteButton, findsOne);
    await tester.ensureVisible(deleteButton);
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();


    final okButton = find.text("Ok");
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(okButton, findsOneWidget);

    await tester.tap(okButton);
    await tester.pumpAndSettle();

    expect(deleteFeed.isDone, true);
*/
  });

  testWidgets('Test URL validation', (WidgetTester tester) async {
    final interceptor = nock(validServerUrl).get('/api/feeds')..reply(200, loadFixture('feeds.json'));
    nock(validServerUrl).get('/api/feed-categories').reply(200, '[]');

    await tester.pumpWidget(TestSetup(child: FeedsSettingsTab()));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorDialog), findsNothing);
    expect(interceptor.isDone, true);

    final textField = find.byType(TextField);
    expect(textField, findsOneWidget);

    await tester.enterText(textField, "aaaaaa");
    await tester.tap(find.text('Add feed'));
    await tester.pumpAndSettle();

    await snap();

    expect(find.text('Invalid URL'), findsOneWidget);
  });

  testWidgets('test error while loading feeds', (WidgetTester tester) async {
    final interceptor = nock(validServerUrl).get('/api/feeds')..reply(500, '');
    nock(validServerUrl).get('/api/feed-categories').reply(200, '[]');

    await tester.pumpWidget(TestSetup(child: FeedsSettingsTab()));
    await tester.pumpAndSettle();

    await snap();

    expect(find.byType(ErrorDialog), findsOneWidget);
    expect(interceptor.isDone, true);
  });

  testWidgets('test add feed category button when no feeds', (WidgetTester tester) async {
    var feedInterceptor = nock(validServerUrl).get('/api/feeds')..reply(200, '[]');
    var feedCategoryInterceptor = nock(validServerUrl).get('/api/feed-categories')..reply(200, '[]');

    await tester.pumpWidget(TestSetup(child: FeedsSettingsTab()));
    await tester.pumpAndSettle();

    expect(feedInterceptor.isDone, true);
    expect(feedCategoryInterceptor.isDone, true);

    await snap();

    final addCategoryButton = find.byKey(Key('add-category'));
    expect(addCategoryButton, findsNothing);
  });

  testWidgets('test add feed category button when user has feeds', (WidgetTester tester) async {
    var feedInterceptor = nock(validServerUrl).get('/api/feeds')..reply(200, loadFixture('feeds.json'));
    var feedCategoryInterceptor = nock(validServerUrl).get('/api/feed-categories')..reply(200, '[]');

    final addCategoryButton = find.byKey(Key('add-category'));
    expect(addCategoryButton, findsNothing);

    await tester.pumpWidget(TestSetup(child: FeedsSettingsTab()));
    await tester.pumpAndSettle();

    expect(feedInterceptor.isDone, true);
    expect(feedCategoryInterceptor.isDone, true);

    expect(addCategoryButton, findsOneWidget);

    await tester.tap(addCategoryButton);
    await tester.pumpAndSettle();

    await snap();

    final nameTextField = find.byKey(Key('input-textfield'));
    expect(nameTextField, findsOneWidget);

    await tester.enterText(nameTextField, 'cat1');
    await tester.pumpAndSettle();

    final putFeedCategory = nock(validServerUrl).put('/api/feed-categories', (body) => true)
      ..reply(200, jsonEncode(FeedCategory(name: 'cat1', id: 'cat1-id').toJson()));

    await tester.tap(find.text('Ok'));
    await tester.pumpAndSettle();

    expect(putFeedCategory.isDone, true);
    await snap(name: 'new_feed_category');

    // there should be a single delete button as the uncategorized category can't be deleted
    final cat1 = find.text('cat1');
    final uncategorized = find.text('Uncategorized');
    final deleteButton = find.text('Delete');

    expect(cat1, findsOneWidget);
    expect(deleteButton, findsOneWidget);
    expect(uncategorized, findsOneWidget);

    // now we test the hide / show
    final arsTechnicaFeed = find.text('Ars Technica - All content');
    expect(arsTechnicaFeed, findsOneWidget);

    await tester.tap(uncategorized);
    await tester.pumpAndSettle();
    expect(arsTechnicaFeed, findsNothing);

    await tester.tap(uncategorized);
    await tester.pumpAndSettle();
    expect(arsTechnicaFeed, findsOneWidget);

    // we drag a feed to cat1
    final dragHandle = find.byIcon(Icons.drag_handle).first;
    expect(dragHandle, findsOneWidget);

    final Offset sourceLocation = tester.getCenter(dragHandle);

    // when we end the drag, we don't care about the result post as long as it's not an error.
    var interceptor = nock(validServerUrl).post('/api/feeds', (body) => true)..reply(200, '{}');

    final gesture = await tester.startGesture(sourceLocation);
    await gesture.moveTo(Offset(0, 10));

    await tester.pumpAndSettle();

    await snap(name: 'feed_drag_started');

    final Offset targetLocation = tester.getCenter(cat1);

    await gesture.moveTo(targetLocation);
    await tester.pumpAndSettle();

    await gesture.up();

    await tester.pumpAndSettle();

    await snap(name: 'after_drag_feed_into_category');

    expect(interceptor.isDone, true);

    final categories = find.byType(FeedCategoryView);
    expect(categories, findsNWidgets(2));

    // we count feeds in each categories
    final uncategorizedFeeds = find.descendant(of: categories.first, matching: find.byIcon(Icons.drag_handle));
    final cat1Feeds = find.descendant(of: categories.last, matching: find.byIcon(Icons.drag_handle));

    expect(uncategorizedFeeds, findsNWidgets(3));
    expect(cat1Feeds, findsNWidgets(1));
  });

  testWidgets('Dragging a feed to the bottom edge scrolls to the categories out of view', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(Size(800, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final categories = List.generate(30, (i) => FeedCategory(id: 'cat-$i', name: 'Category $i').toJson());
    nock(validServerUrl).get('/api/feeds').reply(200, loadFixture('feeds.json'));
    nock(validServerUrl).get('/api/feed-categories').reply(200, jsonEncode(categories));

    await tester.pumpWidget(TestSetup(child: FeedsSettingsTab()));
    await tester.pumpAndSettle();

    final scrollable = find.descendant(of: find.byType(DragAutoScroll), matching: find.byType(Scrollable)).first;
    double offset() => tester.state<ScrollableState>(scrollable).position.pixels;
    expect(offset(), 0);

    // start dragging the first feed
    final drag = await tester.startGesture(tester.getCenter(find.byIcon(Icons.drag_handle).first));
    await drag.moveBy(const Offset(0, 20));
    await tester.pump();
    expect(find.byType(FeedCategoryDragTarget), findsWidgets);
    expect(find.text('Category 29'), findsNothing);

    // holding it at the bottom edge scrolls down to the last category
    final bottom = tester.getBottomLeft(find.byType(DragAutoScroll)) + const Offset(200, -5);
    await drag.moveTo(bottom);
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(offset(), greaterThan(0));
    expect(find.text('Category 29'), findsOneWidget);

    // moving away from the edge stops scrolling
    await drag.moveTo(tester.getCenter(find.byType(DragAutoScroll)));
    await tester.pump(const Duration(milliseconds: 50));
    final stoppedAt = offset();
    await tester.pump(const Duration(milliseconds: 500));
    expect(offset(), stoppedAt);

    // dropping it on a category that was out of view moves the feed there
    final update = nock(validServerUrl).post('/api/feeds', (body) => true)..reply(200, loadFixture('one_feed.json'));
    await drag.moveTo(tester.getCenter(find.text('Category 29')));
    await tester.pump();
    await drag.up();
    await tester.pumpAndSettle();

    expect(update.isDone, true);
    expect(find.byType(FeedCategoryDragTarget), findsNothing);
  });
}
