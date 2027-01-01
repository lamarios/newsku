import 'dart:convert';

import 'package:app/feed/services/feed_service.dart';
import 'package:app/utils/json_parsing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../test_utils.dart';

void main() {
  setUp(() => setupTests());

  // the large response is parsed in an isolate, the small one isn't
  for (final (name, count) in [('small', 2), ('large', 500)]) {
    test('Parses a $name list of articles', () async {
      final items = [
        for (var i = 0; i < count; i++)
          {
            'id': '$i',
            'title': 'Café ☕ $i',
            'content': 'x' * 200,
            'tags': ['tag'],
            'feed': {'id': 'feed', 'name': 'Feed'},
          },
      ];
      final page = utf8.encode(jsonEncode({'content': items, 'totalElements': count}));
      expect(page.length >= backgroundParsingThreshold, name == 'large');

      final client = MockClient(
        (request) async => http.Response.bytes(
          request.url.path == '/api/search' ? utf8.encode(jsonEncode(items)) : page,
          200,
          headers: {'content-type': 'application/json'},
        ),
      );

      await http.runWithClient(() async {
        final service = FeedService(validServerUrl);

        final result = await service.getFeedItems(page: 0, pageSize: 10, from: 0, to: 1);
        expect(result.totalElements, count);
        expect(result.content.length, count);
        expect(result.content.last.title, 'Café ☕ ${count - 1}');
        expect(result.content.last.feed?.name, 'Feed');

        expect(await service.search(query: 'a'), result.content);
      }, () => client);
    });
  }
}
