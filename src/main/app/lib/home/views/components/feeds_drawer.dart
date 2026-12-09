import 'dart:math';

import 'package:app/feed/models/feed.dart';
import 'package:app/feed/models/feed_category.dart';
import 'package:app/feed/states/main_feed.dart';
import 'package:app/home/views/components/drawer_feed_category.dart';
import 'package:app/home/views/components/drawer_user_menu.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/utils/models/breakpoints.dart';
import 'package:app/utils/utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FeedsDrawer extends StatelessWidget {
  static double drawerWidth = 400;

  final double width;

  const FeedsDrawer({super.key, required this.width});

  Iterable<Feed> catFeeds(FeedCategory cat, List<Feed> feeds) => feeds.where((f) => f.category?.id == cat.id);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final locals = AppLocalizations.of(context)!;

    return LayoutBuilder(
      builder: (context, constraints) {
        return BlocBuilder<MainFeedCubit, MainFeedState>(
          builder: (context, state) {
            final drawerMaxWidth = min(width, constraints.maxWidth);

            final categories = List.from(state.categories);

            categories.add(FeedCategory(name: locals.uncategorized, id: null));

            return Container(
              width: drawerMaxWidth - pu2,
              decoration: BoxDecoration(
                borderRadius: .only(topRight: .circular(20), bottomRight: .circular(20)),

                color: colors.surfaceContainer,
              ),
              child: Column(
                crossAxisAlignment: .stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      // the drawer is shifted left by pu2 off screen, same insets as the user card below
                      padding: const EdgeInsets.fromLTRB(pu4, pu4, pu2, pu4),
                      child: Column(
                        crossAxisAlignment: .stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(pu4, 0, pu4, pu3),
                            child: Text(locals.feeds, style: textTheme.titleLarge),
                          ),
                          DrawerItem(
                            key: const Key('all-news-button'),
                            selected: state.feedsMode,
                            leading: const Icon(Icons.newspaper),
                            label: locals.allNews,
                            onTap: () {
                              final cubit = context.read<MainFeedCubit>();
                              if (!state.feedsMode) {
                                cubit.selectFeed(null);
                              }
                              if (BreakPoint.get(context) == .mobile) {
                                cubit.toggleDrawer();
                              }
                            },
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: pu4, vertical: pu2),
                            child: Divider(height: 1, color: colors.outlineVariant),
                          ),
                          ...categories
                              .where((cat) => catFeeds(cat, state.feeds).isNotEmpty)
                              .map(
                                (cat) => DrawerFeedCategory(
                                  key: ValueKey(cat.id ?? '__uncategorized'),
                                  category: cat,
                                  feeds: catFeeds(cat, state.feeds).toList(),
                                  selectedFeedId: state.singleFeedMode ? state.selectedFeed?.id : null,
                                ),
                              ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    // the drawer is shifted left by pu2 off screen, compensate so the card looks evenly inset
                    padding: const EdgeInsets.fromLTRB(pu4, 0, pu2, pu2),
                    child: const DrawerUserMenu(key: Key('profile-button')),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
