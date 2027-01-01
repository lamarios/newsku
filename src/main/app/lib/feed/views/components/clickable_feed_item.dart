import 'package:app/feed/models/feed_item.dart';
import 'package:app/feed/services/feed_service.dart';
import 'package:app/feed/states/main_feed.dart';
import 'package:app/identity/states/identity.dart';
import 'package:app/utils/states/simple_cubit.dart';
import 'package:app/utils/utils.dart';
import 'package:app/utils/views/components/conditional_wrap.dart';
import 'package:app/utils/views/components/simple_cubit_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:visibility_detector/visibility_detector.dart';

final _log = Logger('ClickableFeedItem');

class ClickableFeedItem extends StatelessWidget {
  final FeedItem item;
  final Widget Function(bool hovered) builder;
  final bool noDimming;

  /// what the item is displayed on, read items are faded towards it. Defaults to the theme's surface, it must be set
  /// when the item is on something else or has its own theme.
  final Color? backgroundColor;

  const ClickableFeedItem({
    super.key,
    required this.item,
    required this.builder,
    this.noDimming = false,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return SimpleCubitView<bool>(
      builder: (context, hovered) {
        var currentUser = context.read<IdentityCubit>().currentUser;
        return MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (event) => context.read<SimpleCubit<bool>>().setValue(true),
          onExit: (event) => context.read<SimpleCubit<bool>>().setValue(false),

          child: ConditionalWrap(
            wrapIf: item.read,
            wrapper: (child) {
              return !noDimming &&
                      (currentUser?.readItemHandling == .dim || currentUser?.readItemHandling == .unreadFirstThenDim)
                  // same result as a 0.5 Opacity as the background is a plain color, but Opacity would render each item
                  // to an offscreen buffer on every frame
                  ? DecoratedBox(
                      position: .foreground,
                      decoration: BoxDecoration(
                        color: (backgroundColor ?? Theme.of(context).colorScheme.surface).withValues(alpha: 0.5),
                      ),
                      child: child,
                    )
                  : child;
            },
            wrapElse: (child) => VisibilityDetector(
              key: ValueKey(item.id),
              onVisibilityChanged: (VisibilityInfo info) {
                if (info.visibleFraction >= 0.9) {
                  context.read<MainFeedCubit>().readItem(item.id);
                }
              },
              child: child,
            ),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                final id = item.id;
                if (id != null) {
                  FeedService(serverUrl!).click(id).catchError((e) => _log.warning('Failed to record click', e));
                }
                var itemUrl = (item.url ?? '');
                if (!itemUrl.startsWith("http") && (item.guid?.startsWith('http') ?? false)) {
                  itemUrl = item.guid!;
                }
                final uri = Uri.tryParse(itemUrl.trim());
                if (uri == null || !uri.hasScheme) {
                  _log.warning('Not opening item ${item.id}, invalid url: $itemUrl');
                  return;
                }
                launchUrl(uri).catchError((e) {
                  _log.warning('Failed to open $uri', e);
                  return false;
                });
              },
              child: builder(hovered),
            ),
          ),
        );
      },
      initialValue: false,
    );
  }
}
