import 'dart:math';
import 'dart:ui';

import 'package:app/feed/states/main_feed.dart';
import 'package:app/feed/utils.dart';
import 'package:app/feed/views/components/date_bar.dart';
import 'package:app/feed/views/components/search_result.dart';
import 'package:app/home/views/components/feeds_drawer.dart';
import 'package:app/identity/states/identity.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/main.dart';
import 'package:app/router.dart';
import 'package:app/user/views/components/user_profile_picture.dart';
import 'package:app/utils/models/breakpoints.dart';
import 'package:app/utils/utils.dart';
import 'package:app/utils/views/components/app_name.dart';
import 'package:app/utils/views/components/conditional_wrap.dart';
import 'package:app/utils/views/components/error_listener.dart';
import 'package:app/utils/views/components/progressive_blur.dart';
import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:material_loading_indicator/loading_indicator.dart';
import 'package:motor/motor.dart';
import 'package:app/utils/motion.dart';

final articleDateFormat = DateFormat.Hm();
final fullArticleDateFormat = DateFormat.yMMMd().add_Hm();
final double feedItemBorderRadius = 8;

@RoutePage()
class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final locals = AppLocalizations.of(context)!;
    final isMobile = BreakPoint.get(context) == .mobile;
    final topInset = MediaQuery.paddingOf(context).top;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (Theme.of(context).brightness == .dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
      ),
      child: BlocProvider(
        create: (context) => MainFeedCubit(
          MainFeedState(currentTime: now().copyWith(hour: 23, minute: 59, second: 59, millisecond: 999)),
        ),
        child: ErrorHandler<MainFeedCubit, MainFeedState>(
          child: BlocBuilder<MainFeedCubit, MainFeedState>(
            builder: (context, state) {
              var cubit = context.read<MainFeedCubit>();
              return LayoutBuilder(
                builder: (context, constraints) {
                  final double padding = max(0, (constraints.maxWidth - BreakPoint.desktop.maxWidth) / 2) + pu4;
                  final drawerMaxWidth = min(FeedsDrawer.drawerWidth, constraints.maxWidth);

                  return Center(
                    child: SingleMotionBuilder(
                      motion: motionOrNone(context, MaterialSpringMotion.expressiveSpatialDefault()),
                      from: 0,
                      value: state.drawerOpened ? drawerMaxWidth : 0,
                      builder: (context, value, child) {
                        final EdgeInsets computedPadding = .only(
                          left: isMobile ? padding : max(padding, value),
                          right: padding,
                        );
                        return Stack(
                          clipBehavior: .none,
                          children: [
                            Center(
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Padding(
                                      padding: .symmetric(horizontal: 0),
                                      child: RefreshIndicator(
                                        onRefresh: () => cubit.refresh(),
                                        child: CustomScrollView(
                                          key: Key('scrollable-feed'),
                                          controller: cubit.scrollController,
                                          slivers: [
                                            SliverAppBar(
                                              key: Key('app-bar'),
                                              floating: true,
                                              snap: true,
                                              pinned: state.viewMode == .singleFeed,
                                              elevation: 0,
                                              scrolledUnderElevation: 0,
                                              backgroundColor: colors.surface,
                                              title: AnimatedSwitcher(
                                                duration: durationOrZero(context, Duration(milliseconds: 250)),
                                                child: state.searchMode
                                                    ? TextField(
                                                        controller: cubit.searchController,
                                                        autofocus: true,
                                                        onChanged: (value) => cubit.search(value),
                                                        decoration: InputDecoration(
                                                          border: UnderlineInputBorder(),
                                                          label: Text(locals.search),
                                                        ),
                                                      )
                                                    : Row(
                                                        children: [
                                                          Gap(pu2),
                                                          AppName(style: textTheme.titleLarge),
                                                        ],
                                                      ),
                                              ),
                                              leading: state.searchMode
                                                  ? null
                                                  : InkWell(
                                                      onTap: () => cubit.toggleDrawer(),
                                                      child: Container(
                                                        padding: .symmetric(horizontal: pu4),
                                                        alignment: .centerLeft,
                                                        child: AnimatedIcon(
                                                          key: Key('drawer-button'),
                                                          icon: AnimatedIcons.menu_arrow,
                                                          progress: AlwaysStoppedAnimation<double>(
                                                            value / drawerMaxWidth,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                              actions: [
                                                IconButton(
                                                  onPressed: () => cubit.setSearch(!state.searchMode),
                                                  icon: Icon(state.searchMode ? Icons.close : Icons.search),
                                                ),
                                                if (!state.searchMode) ...[
                                                  IconButton(
                                                    onPressed: () => cubit.refresh(),
                                                    icon: Icon(Icons.refresh),
                                                  ),
                                                ],
                                                MenuAnchor(
                                                  key: Key('profile-button'),
                                                  builder: (context, controller, child) => IconButton(
                                                    onPressed: () =>
                                                        controller.isOpen ? controller.close() : controller.open(),
                                                    icon: UserProfilePicture(),
                                                  ),
                                                  menuChildren: [
                                                    MenuItemButton(
                                                      leadingIcon: Icon(Icons.show_chart),
                                                      onPressed: () => AutoRouter.of(context).push(StatsRoute()),
                                                      child: Text(locals.stats),
                                                    ),
                                                    if (!(context.read<IdentityCubit>().state.config?.demoMode ??
                                                        false))
                                                      MenuItemButton(
                                                        key: Key('settings-button'),
                                                        leadingIcon: ConditionalWrap(
                                                          wrapIf: state.errorCount > 0,
                                                          wrapper: (child) => Badge(
                                                            offset: Offset(5, 0),
                                                            backgroundColor: colors.errorContainer,
                                                            textColor: colors.error,
                                                            label: Text('${state.errorCount}'),
                                                            child: child,
                                                          ),

                                                          child: Icon(Icons.settings),
                                                        ),
                                                        child: Text(locals.settings),
                                                        onPressed: () => AutoRouter.of(
                                                          context,
                                                        ).push(SettingsShellRoute()).then((value) => cubit.refresh()),
                                                      ),
                                                    Divider(),
                                                    MenuItemButton(
                                                      leadingIcon: Icon(Icons.logout),
                                                      onPressed: () => getIt.get<IdentityCubit>().logout(),
                                                      child: Text(locals.logout),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            ...switch (state.viewMode) {
                                              .search => [
                                                SliverPadding(
                                                  padding: .symmetric(horizontal: padding),
                                                  sliver: SliverList.builder(
                                                    itemCount: state.feedItems.length,
                                                    itemBuilder: (context, index) {
                                                      return SearchResult(
                                                        key: ValueKey(state.feedItems[index]),
                                                        item: state.feedItems[index],
                                                        fullDate: true,
                                                        noDimming: true,
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ],
                                              .feeds => state.items.keys.map((value) {
                                                var feed = state.items[value] ?? [];
                                                final totalItemCount = feed.length;
                                                // if the user wants ti hide read item, we do so

                                                var unreadCount = totalItemCount;
                                                if (context.read<IdentityCubit>().currentUser?.readItemHandling ==
                                                    .hide) {
                                                  feed = feed.where((element) => !element.read).toList();
                                                  unreadCount = feed.length;
                                                }

                                                if (feed.isNotEmpty) {
                                                  return FeedUtils.buildDaySliver(
                                                    context: context,
                                                    timeRange: value,
                                                    immutableItems: feed,
                                                    blocks: state.layout,
                                                    categories: state.categories,
                                                    readItems: totalItemCount - unreadCount,
                                                    padding: computedPadding,
                                                  );
                                                } else {
                                                  return SliverPadding(
                                                    padding: .symmetric(vertical: padding),
                                                    sliver: SliverLayoutBuilder(
                                                      builder: (context, constraints) => SliverStickyHeader.builder(
                                                        // see DateBarSpacer
                                                        overlapsContent: true,
                                                        builder: (context, state) => DateBar(
                                                          overlap: constraints.overlap,
                                                          date: value.end,
                                                          isPinned: state.isPinned,
                                                          isFirst: true,
                                                          padding: .symmetric(horizontal: padding),
                                                        ),
                                                        sliver: SliverToBoxAdapter(
                                                          child: Column(
                                                            children: [
                                                              DateBarSpacer(date: value.end),
                                                              SizedBox(
                                                                height: 500,
                                                                child: Column(
                                                                  mainAxisAlignment: .center,
                                                                  spacing: pu6,
                                                                  children: [
                                                                    Icon(
                                                                      unreadCount == 0 && totalItemCount > 0
                                                                          ? Icons.task_alt_outlined
                                                                          : Icons.newspaper,
                                                                      size: 50,
                                                                      color: colors.onSurface,
                                                                    ),
                                                                    if (totalItemCount == 0)
                                                                      Text(locals.noNews, style: textTheme.titleLarge),
                                                                    // this is our read item count
                                                                    if (unreadCount == 0 && totalItemCount > 0)
                                                                      Text(
                                                                        locals.readItems(totalItemCount - unreadCount),
                                                                        style: textTheme.titleLarge,
                                                                      ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                }
                                              }),
                                              .singleFeed => FeedUtils.buildSingleFeedSliver(
                                                context: context,
                                                feed: state.selectedFeed,
                                                items: state.feedItems,
                                                padding: computedPadding,
                                              ),
                                            },
                                            if (state.loading)
                                              SliverToBoxAdapter(
                                                child: Center(
                                                  child: SizedBox(width: 50, height: 50, child: LoadingIndicator()),
                                                ),
                                              )
                                            else if (state.viewMode == .feeds ||
                                                (state.feedItems.length == pageSize * (state.page + 1)))
                                              SliverToBoxAdapter(
                                                child: Center(
                                                  child: FilledButton.tonalIcon(
                                                    onPressed: () => switch (state.viewMode) {
                                                      .search => cubit.loadMoreSearchResults(),
                                                      .feeds => cubit.getFeed(),
                                                      .singleFeed => cubit.getSingleFeedItems(state.page + 1),
                                                    },
                                                    label: Text(locals.loadMore),
                                                    icon: Icon(Icons.expand_more),
                                                  ),
                                                ),
                                              ),
                                            // keeps the end of the feed clear of the gesture bar
                                            SliverToBoxAdapter(child: SizedBox(height: bottomInset)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // same treatment behind the gesture bar
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              height: bottomInset,
                              child: ProgressiveBlur(
                                fromBottom: true,
                                child: SizedBox.expand(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: .bottomCenter,
                                        end: .topCenter,
                                        colors: [
                                          colors.surface.withValues(alpha: 0.7),
                                          colors.surface.withValues(alpha: 0),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SingleMotionBuilder(
                              motion: motionOrNone(context, MaterialSpringMotion.expressiveSpatialDefault()),
                              from: 0,
                              value: state.hasScrolled ? 1 : 0,
                              builder: (context, value, child) => Positioned(
                                right: 30,
                                bottom: lerpDouble(-100, 30 + bottomInset, value),
                                child: Opacity(opacity: value.clamp(0, 1), child: child!),
                              ),
                              child: FloatingActionButton(
                                onPressed: () => scrollTo(
                                  cubit.scrollController,
                                  0,
                                  duration: Duration(milliseconds: 500),
                                  curve: Curves.easeInOutQuart,
                                ),
                                child: Icon(Icons.arrow_upward),
                              ),
                            ),
                            // blur + gradient behind the status bar so its text stays readable while the feed scrolls underneath
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              height: topInset,
                              child: ProgressiveBlur(
                                child: SizedBox.expand(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: .topCenter,
                                        end: .bottomCenter,
                                        colors: [
                                          colors.surface.withValues(alpha: 0.7),
                                          colors.surface.withValues(alpha: 0),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 70 + topInset,
                              left: (value - drawerMaxWidth) - pu2,
                              bottom: pu4,
                              child: Opacity(
                                opacity: (value / drawerMaxWidth).clamp(0, 1),
                                child: FeedsDrawer(width: drawerMaxWidth),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
