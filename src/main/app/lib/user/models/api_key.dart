import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_key.freezed.dart';

part 'api_key.g.dart';

enum ApiKeyType {
  /// created by the user
  standard,

  /// managed by the RSS feed setting, can't be deleted from the API keys list
  rss,
}

@freezed
sealed class ApiKey with _$ApiKey {
  const factory ApiKey({
    required String id,
    required String name,
    required int timeCreated,
    int? expiresAt,
    int? lastUsed,
    @Default(false) bool expired,
    @JsonKey(unknownEnumValue: ApiKeyType.standard) @Default(ApiKeyType.standard) ApiKeyType type,
  }) = _ApiKey;

  factory ApiKey.fromJson(Map<String, Object?> json) => _$ApiKeyFromJson(json);
}

/// Only returned when creating a key, the plain [key] can't be retrieved afterwards
@freezed
sealed class CreatedApiKey with _$CreatedApiKey {
  const factory CreatedApiKey({required ApiKey apiKey, required String key}) = _CreatedApiKey;

  factory CreatedApiKey.fromJson(Map<String, Object?> json) => _$CreatedApiKeyFromJson(json);
}
