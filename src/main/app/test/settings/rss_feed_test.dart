import 'dart:convert';

import 'package:app/settings/views/tabs/rss_feed.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nock/nock.dart';
import 'package:snaptest/snaptest.dart';

import '../helper_widget/test_app_setup_widget.dart';
import '../test_utils.dart';

final _disabled = jsonEncode({'enabled': false, 'key': null});

String _enabled(String key) => jsonEncode({'enabled': true, 'key': key});

void main() {
  setUpAll(() {
    nock.init();
  });

  setUp(() async {
    await setupTests(loggedIn: true);
    nock.cleanAll();
  });

  testWidgets('RSS feed enable, copy, regenerate and disable', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(Size(1000, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    String? clipboard;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        clipboard = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

    nock(validServerUrl).get('/api/rss/settings').reply(200, _disabled);

    await tester.pumpWidget(TestSetup(child: RssFeedSettingsTab()));
    await tester.pumpAndSettle();

    expect(find.text('Enable the RSS feed'), findsOneWidget);
    expect(find.byKey(Key('rss-feed-url')), findsNothing);

    await snap(name: 'rss_feed_disabled', matchToGolden: true);

    // enabling shows the full URL, built from the server URL
    final enable = nock(validServerUrl).put('/api/rss/settings')..reply(200, _enabled('nsk_rss_first'));
    await tester.tap(find.byKey(Key('rss-feed-toggle')));
    await tester.pumpAndSettle();

    expect(enable.isDone, true);
    expect(find.text('$validServerUrl/api/rss?key=nsk_rss_first'), findsOneWidget);

    await snap(name: 'rss_feed_enabled', matchToGolden: true);

    await tester.tap(find.byKey(Key('rss-feed-copy')));
    await tester.pumpAndSettle();
    expect(clipboard, '$validServerUrl/api/rss?key=nsk_rss_first');

    // regenerating replaces the key after confirmation
    final regenerate = nock(validServerUrl).put('/api/rss/settings')..reply(200, _enabled('nsk_rss_second'));
    await tester.tap(find.byKey(Key('rss-feed-regenerate')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ok'));
    await tester.pumpAndSettle();

    expect(regenerate.isDone, true);
    expect(find.text('$validServerUrl/api/rss?key=nsk_rss_second'), findsOneWidget);

    // disabling asks for confirmation, cancelling keeps the feed
    await tester.tap(find.byKey(Key('rss-feed-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Disable the RSS feed?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byKey(Key('rss-feed-url')), findsOneWidget);

    final disable = nock(validServerUrl).delete('/api/rss/settings')..reply(200, _disabled);
    await tester.tap(find.byKey(Key('rss-feed-toggle')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ok'));
    await tester.pumpAndSettle();

    expect(disable.isDone, true);
    expect(find.byKey(Key('rss-feed-url')), findsNothing);
  });
}
