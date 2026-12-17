import 'package:app/l10n/app_localizations.dart';
import 'package:app/router.dart';
import 'package:app/settings/views/components/settings_empty_details.dart';
import 'package:app/settings/views/components/settings_master_list.dart';
import 'package:app/settings/views/components/settings_widgets.dart';
import 'package:app/utils/models/breakpoints.dart';
import 'package:app/utils/motion.dart';
import 'package:app/utils/utils.dart';
import 'package:app/utils/views/components/auto_leading_button.dart';
import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class SettingsShellScreen extends StatelessWidget {
  const SettingsShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locals = AppLocalizations.of(context)!;
    return AutoRouter(
      builder: (context, child) {
        if (!isSettingsWide(context))
          return child; // narrow: nested stack IS the UI — push/pop, back button, all normal

        final router = context.router; // the nested StackRouter for this shell
        final onListRoute = router.current.name == SettingsListRoute.name;

        return Scaffold(
          appBar: AppBar(
            leading: NewskuAutoLeadingButton(),
            title: Text(locals.settings),
            scrolledUnderElevation: 0,
            backgroundColor: Colors.transparent,
          ),
          body: Row(
            crossAxisAlignment: .stretch,
            children: [
              SizedBox(
                width: 380,
                child: SettingsMasterList(
                  // highlight the active detail route when wide
                  selectedRouteName: router.current.name,
                  onTap: (route) => router.replace(route), // swap, don't stack
                ),
              ),
              Expanded(
                child: onListRoute
                    ? const SettingsEmptyDetails()
                    // the pane's pages use their own transition, the default one depends on the platform (a zoom and
                    // fade on web and desktop) and is meant for full screen pages. Clipped so pages slide within the
                    // pane instead of over the list
                    : ClipRect(
                        child: Theme(
                          data: Theme.of(context).copyWith(
                            pageTransitionsTheme: reduceMotion(context)
                                ? noPageTransitionsTheme
                                : _detailPaneTransitionsTheme,
                          ),
                          child: Align(
                            alignment: .topCenter,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: BreakPoint.tablet.maxWidth),
                              child: Padding(
                                padding: const EdgeInsets.only(top: pu4, right: pu4),
                                child: child,
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

final _detailPaneTransitionsTheme = PageTransitionsTheme(
  builders: {for (final platform in TargetPlatform.values) platform: const _DetailPaneTransitionsBuilder()},
);

/// Slides the new settings page in from the right while fading it in.
///
/// Pages in the detail pane replace each other, which removes the previous page right away, so only the incoming page
/// is animated.
class _DetailPaneTransitionsBuilder extends PageTransitionsBuilder {
  const _DetailPaneTransitionsBuilder();

  static final _slide = Tween(
    begin: const Offset(0.08, 0),
    end: Offset.zero,
  ).chain(CurveTween(curve: Curves.easeOutCubic));
  static final _fade = CurveTween(curve: const Interval(0, 0.6, curve: Curves.easeOut));

  @override
  Duration get transitionDuration => const Duration(milliseconds: 300);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: animation.drive(_fade),
      child: SlideTransition(position: animation.drive(_slide), child: child),
    );
  }
}
