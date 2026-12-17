import 'package:app/user/models/rss_feed_status.dart';
import 'package:app/user/services/rss_feed_service.dart';
import 'package:app/utils/models/with_error.dart';
import 'package:app/utils/utils.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'rss_feed.freezed.dart';

class RssFeedSettingsCubit extends Cubit<RssFeedSettingsState> {
  RssFeedSettingsCubit(super.initialState) {
    getStatus();
  }

  Future<void> getStatus() => _run(() => RssFeedService(serverUrl!).getStatus());

  /// Also used to regenerate the URL, enabling an enabled feed replaces its key
  Future<void> enable() => _run(() => RssFeedService(serverUrl!).enable());

  Future<void> disable() => _run(() => RssFeedService(serverUrl!).disable());

  Future<void> _run(Future<RssFeedStatus> Function() call) async {
    try {
      emit(state.copyWith(loading: true));
      final status = await call();
      emit(state.copyWith(loading: false, status: status));
    } catch (e, s) {
      emit(state.copyWith(loading: false, error: e, stackTrace: s));
    }
  }
}

@freezed
sealed class RssFeedSettingsState with _$RssFeedSettingsState implements WithError {
  const RssFeedSettingsState._();

  @Implements<WithError>()
  const factory RssFeedSettingsState({
    @Default(true) bool loading,
    RssFeedStatus? status,
    dynamic error,
    StackTrace? stackTrace,
  }) = _RssFeedSettingsState;

  String? get feedUrl {
    final key = status?.key;
    return status?.enabled == true && key != null && serverUrl != null ? rssFeedUrl(serverUrl!, key) : null;
  }
}
