import 'dart:convert';

import 'package:app/base_service.dart';
import 'package:app/user/models/rss_feed_status.dart';
import 'package:http/http.dart' as http;

const _rssPath = '/api/rss';
const _settingsPath = '$_rssPath/settings';

/// URL of the user's RSS feed, to paste in an RSS reader
String rssFeedUrl(String serverUrl, String key) {
  final root = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
  return '$root$_rssPath?key=${Uri.encodeQueryComponent(key)}';
}

class RssFeedService extends BaseService {
  @override
  final String url;

  const RssFeedService(this.url);

  Future<RssFeedStatus> getStatus() async {
    var response = await http.get(await formatUrl(_settingsPath), headers: await headers);
    processResponse(response);
    return RssFeedStatus.fromJson(jsonDecode(response.body));
  }

  /// Enables the feed, or replaces its key if it's already enabled
  Future<RssFeedStatus> enable() async {
    var response = await http.put(await formatUrl(_settingsPath), headers: await headers);
    processResponse(response);
    return RssFeedStatus.fromJson(jsonDecode(response.body));
  }

  Future<RssFeedStatus> disable() async {
    var response = await http.delete(await formatUrl(_settingsPath), headers: await headers);
    processResponse(response);
    return RssFeedStatus.fromJson(jsonDecode(response.body));
  }
}
