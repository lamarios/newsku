import 'package:app/l10n/app_localizations.dart';
import 'package:app/router.dart';
import 'package:app/settings/views/components/settings_empty_details.dart';
import 'package:app/settings/views/components/settings_master_list.dart';
import 'package:app/settings/views/components/settings_widgets.dart';
import 'package:app/utils/models/breakpoints.dart';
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
                    : Align(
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
            ],
          ),
        );
      },
    );
  }
}
