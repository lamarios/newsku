import 'package:freezed_annotation/freezed_annotation.dart';

part 'rss_feed_status.freezed.dart';

part 'rss_feed_status.g.dart';

/// Whether the user's RSS feed is enabled, [key] goes in the feed URL when it is
@freezed
sealed class RssFeedStatus with _$RssFeedStatus {
  const factory RssFeedStatus({@Default(false) bool enabled, String? key}) = _RssFeedStatus;

  factory RssFeedStatus.fromJson(Map<String, Object?> json) => _$RssFeedStatusFromJson(json);
}
