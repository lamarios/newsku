import 'package:app/l10n/app_localizations.dart';
import 'package:app/settings/views/components/settings_master_list.dart';
import 'package:app/utils/models/breakpoints.dart';
import 'package:app/utils/views/components/auto_leading_button.dart';
import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class SettingsListScreen extends StatelessWidget {
  const SettingsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locals = AppLocalizations.of(context)!;

    final router = context.router; // the nested StackRouter for this shell
    return Scaffold(
      appBar: AppBar(
        leading: NewskuAutoLeadingButton(),
        title: Text(locals.settings),
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: BreakPoint.tablet.maxWidth),
          child: SettingsMasterList(onTap: (route) => router.push(route), selectedRouteName: router.current.name),
        ),
      ),
    );
  }
}
