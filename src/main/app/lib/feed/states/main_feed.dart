import 'package:app/feed/models/feed.dart';
import 'package:app/feed/models/feed_category.dart';
import 'package:app/feed/models/feed_item.dart';
import 'package:app/feed/models/time_block.dart';
import 'package:app/feed/models/view_mode.dart';
import 'package:app/feed/services/feed_service.dart';
import 'package:app/identity/states/identity.dart';
import 'package:app/layouts/models/layout_block.dart';
import 'package:app/layouts/services/layout.dart';
import 'package:app/main.dart';
import 'package:app/utils/models/with_error.dart';
import 'package:app/utils/utils.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:easy_debounce/easy_throttle.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:logging/logging.dart';
import 'package:app/utils/motion.dart';

part 'main_feed.freezed.dart';

final pageSize = 100;

final _log = Logger('MainFeedCubit');

class MainFeedCubit extends Cubit<MainFeedState> {
  final ScrollController scrollController = ScrollController();
  final TextEditingController searchController = TextEditingController();

  /// items seen on screen that haven't been sent to the server yet
  final Set<String> _pendingReadItems = {};

  /// every item already reported as read, so we don't send them again each time they scroll in and out of view
  final Set<String> _reportedReadItems = {};

  /// bumped on every [refresh], day loads started before it are discarded
  int _feedGeneration = 0;
  Future<bool>? _feedLoad;
  int? _feedLoadGeneration;

  /// bumped on every search request, so a slow response can't override a newer one
  int _searchRequest = 0;

  late final String _readItemsTag = 'read-items-update-$hashCode';
  late final String _loadFeedTag = 'load-feed-$hashCode';
  late final String _searchTag = 'search-$hashCode';

  MainFeedCubit(super.initialState) {
    init();
  }

  Future<void> init() async {
    scrollController.addListener(() {
      if (!state.hasScrolled && scrollController.position.pixels > 0) {
        emit(state.copyWith(hasScrolled: true));
      } else if (state.hasScrolled && scrollController.position.pixels == 0) {
        emit(state.copyWith(hasScrolled: false));
      }
      if (state.viewMode == FeedViewMode.feeds &&
          scrollController.position.pixels > scrollController.position.maxScrollExtent * 0.95 &&
          !state.loading) {
        EasyThrottle.throttle(_loadFeedTag, Duration(seconds: 1), () {
          if (!state.loading) {
            getFeed();
          }
        });
      }
    });
    refresh();
  }

  /// Async work can finish after the screen is gone, ignore whatever it emits then
  @override
  void emit(MainFeedState state) {
    if (!isClosed) {
      super.emit(state);
    }
  }

  @override
  Future<void> close() async {
    // the read items debounce is left running, it doesn't touch the state so it can still send them after we're closed
    EasyDebounce.cancel(_searchTag);
    EasyThrottle.cancel(_loadFeedTag);
    scrollController.dispose();
    searchController.dispose();
    await super.close();
  }

  void readItem(String? id) {
    if (id == null || !_reportedReadItems.add(id)) {
      return;
    }
    _pendingReadItems.add(id);

    EasyDebounce.debounce(_readItemsTag, Duration(seconds: 1), _flushReadItems);
  }

  /// Sends the pending read items to the server, never throws
  Future<void> _flushReadItems() async {
    final url = serverUrl;
    if (_pendingReadItems.isEmpty || url == null) {
      return;
    }
    final ids = List<String>.from(_pendingReadItems);
    _pendingReadItems.clear();
    _log.info('set read status of ${ids.length} items');
    await FeedService(url).readItems(ids).catchError((e) {
      _log.severe('Failed to set read status', e);
      // allows them to be reported again next time they're seen
      _reportedReadItems.removeAll(ids);
    });
  }

  /// Loads the next day of the feed. Concurrent calls share the same request so the same day isn't loaded twice.
  ///
  /// Never throws, errors are emitted in the state. Returns whether a day was added.
  Future<bool> getFeed() {
    final generation = _feedGeneration;
    if (_feedLoad != null && _feedLoadGeneration == generation) {
      return _feedLoad!;
    }

    final load = _loadNextDay(generation);
    _feedLoad = load;
    _feedLoadGeneration = generation;
    return load.whenComplete(() {
      if (identical(_feedLoad, load)) {
        _feedLoad = null;
      }
    });
  }

  Future<bool> _loadNextDay(int generation) async {
    try {
      emit(state.copyWith(loading: true));
      var identityCubit = getIt.get<IdentityCubit>();
      var service = FeedService(identityCubit.state.serverUrl ?? '');

      final categoriesAsync = service.getFeedCategories();

      final now = state.currentTime;
      final from = now.add(-state.timeBlock.duration);

      var key = DateTimeRange(start: from, end: now);

      var data = List<FeedItem>.from(
        await service
            .getFeedItems(page: 0, pageSize: 999999, from: from.millisecondsSinceEpoch, to: now.millisecondsSinceEpoch)
            .then((value) => value.content),
      );
      final categories = await categoriesAsync;

      // the feed has been refreshed (or another load moved on) while we were waiting, this day is stale
      if (generation != _feedGeneration || state.currentTime != now) {
        return false;
      }

      // if required, we sort by read status then by the importance
      if (identityCubit.currentUser?.readItemHandling == .unreadFirstThenDim) {
        data.sort((a, b) {
          final readSort = (a.read == b.read ? 0 : (a.read ? 1 : -1));

          if (readSort == 0) {
            return b.importance.compareTo(a.importance);
          } else {
            return readSort;
          }
        });
      }

      // we need to sort the data into the headlines and stuff
      var map = Map<DateTimeRange, List<FeedItem>>.from(state.items);
      map[key] = data;

      emit(state.copyWith(loading: false, items: map, currentTime: from, categories: categories));
      return true;
    } catch (e, s) {
      _log.severe('Couldn\'t load feed', e, s);
      if (generation == _feedGeneration) {
        emit(state.copyWith(error: e, stackTrace: s, loading: false));
      }
      return false;
    }
  }

  void setSearch(bool enable) {
    // drop any pending or in flight search
    EasyDebounce.cancel(_searchTag);
    _searchRequest++;
    emit(
      state.copyWith(
        viewMode: enable ? .search : .feeds,
        page: 0,
        feedItems: [],
        searchTerms: '',
        drawerOpened: false,
        loading: false,
      ),
    );
    searchController.text = '';
    scrollTo(scrollController, 0, duration: Duration(milliseconds: 500), curve: Curves.easeOutQuart);
  }

  Future<void> refresh() async {
    final generation = ++_feedGeneration;
    try {
      emit(state.copyWith(loading: true));

      // items seen since the last debounce must be marked as read before we reload, otherwise the server could still
      // return them as unread
      EasyDebounce.cancel(_readItemsTag);
      await _flushReadItems();
      if (generation != _feedGeneration) {
        return;
      }

      final layout = LayoutService(serverUrl!).getLayout();

      var feedService = FeedService(serverUrl!);
      final errorCount = feedService.countLast24Hours();

      final feeds = feedService.getFeeds();

      final results = (await layout, await errorCount, await feeds);
      if (generation != _feedGeneration) {
        return;
      }

      emit(
        state.copyWith(
          currentTime: now().copyWith(hour: 23, minute: 59, second: 59, millisecond: 999),
          items: {},
          layout: results.$1,
          errorCount: results.$2,
          feeds: results.$3,
        ),
      );
    } catch (e, s) {
      if (generation == _feedGeneration) {
        emit(state.copyWith(error: e, stackTrace: s, loading: false));
      }
      _log.severe("Error getting layout or error count", e);
      return;
    }

    // loading 3 to have a minimum of things to see, stops if a newer refresh started or a load failed
    for (var i = 0; i < 3 && generation == _feedGeneration; i++) {
      if (!await getFeed()) {
        break;
      }
    }
  }

  void search(String value) {
    EasyDebounce.debounce(_searchTag, Duration(milliseconds: 500), () async {
      final request = ++_searchRequest;
      emit(state.copyWith(loading: true));
      try {
        final results = await FeedService(serverUrl!).search(query: value, page: 0, pageSize: pageSize);
        if (request != _searchRequest) return;
        emit(state.copyWith(page: 0, feedItems: results, searchTerms: value, loading: false));
      } catch (e, s) {
        if (request != _searchRequest) return;
        emit(state.copyWith(error: e, stackTrace: s, loading: false));
      }
    });
  }

  Future<void> loadMoreSearchResults() async {
    final request = ++_searchRequest;
    try {
      emit(state.copyWith(loading: true));
      final page = state.page + 1;
      final results = await FeedService(serverUrl!).search(query: state.searchTerms, page: page, pageSize: pageSize);
      if (request != _searchRequest) return;
      final feeds = List<FeedItem>.from(state.feedItems);
      feeds.addAll(results);
      emit(state.copyWith(feedItems: feeds, page: page, loading: false));
    } catch (e, s) {
      if (request != _searchRequest) return;
      emit(state.copyWith(loading: false, error: e, stackTrace: s));
    }
  }

  void toggleDrawer() {
    emit(state.copyWith(drawerOpened: !state.drawerOpened));
  }

  void selectFeed(Feed? f) {
    scrollController.jumpTo(0);
    emit(
      state.copyWith(
        selectedFeed: f,
        viewMode: f == null ? .feeds : .singleFeed,
        page: 0,
        feedItems: [],
        // a pending load of the previous feed will be discarded, so it can't reset this itself
        loading: false,
      ),
    );
    if (f != null) {
      getSingleFeedItems(0);
    }
  }

  Future<void> getSingleFeedItems(int page) async {
    final feed = state.selectedFeed;
    if (feed == null) return;

    bool stillSelected() => state.viewMode == FeedViewMode.singleFeed && state.selectedFeed?.id == feed.id;

    emit(state.copyWith(loading: true));

    try {
      final results = await FeedService(serverUrl!).getSingleFeedItems(feed, page: page, pageSize: pageSize);
      // the user moved to another feed while this was loading
      if (!stillSelected()) return;
      final feeds = List<FeedItem>.from(state.feedItems);
      feeds.addAll(results.content);
      emit(state.copyWith(feedItems: feeds, page: page, loading: false));
    } catch (e, s) {
      if (!stillSelected()) return;
      emit(state.copyWith(loading: false, error: e, stackTrace: s));
    }
  }
}

@freezed
sealed class MainFeedState with _$MainFeedState implements WithError {
  @Implements<WithError>()
  const factory MainFeedState({
    @Default(false) bool hasScrolled,
    required DateTime currentTime,
    @Default(TimeBlock.one_day) TimeBlock timeBlock,
    @Default(true) bool loading,
    @Default({}) Map<DateTimeRange, List<FeedItem>> items,
    @Default([]) List<FeedCategory> categories,
    @Default([]) List<Feed> feeds,
    Feed? selectedFeed,
    @Default('') String searchTerms,
    @Default([]) List<FeedItem> feedItems,
    @Default(0) int page,
    @Default([]) List<LayoutBlock> layout,
    @Default(0) int errorCount,
    @Default(false) bool drawerOpened,
    @Default(FeedViewMode.feeds) FeedViewMode viewMode,
    dynamic error,
    StackTrace? stackTrace,
  }) = _MainFeedState;

  const MainFeedState._();

  bool get searchMode => viewMode == FeedViewMode.search;

  bool get singleFeedMode => viewMode == FeedViewMode.singleFeed;

  bool get feedsMode => viewMode == FeedViewMode.feeds;
}
