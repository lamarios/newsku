import 'package:app/l10n/app_localizations.dart';
import 'package:app/settings/states/user_settings.dart';
import 'package:app/settings/views/components/settings_widgets.dart';
import 'package:app/user/models/email_digest_frequency.dart';
import 'package:app/utils/utils.dart';
import 'package:auto_route/annotations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class EmailDigestTab extends StatelessWidget {
  const EmailDigestTab({super.key});

  @override
  Widget build(BuildContext context) {
    final locals = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (context) => UserSettingsCubit(
        UserSettingsState(
          email: identityCubit.currentUser?.email ?? '',
          digest: identityCubit.currentUser?.emailDigest ?? [],
        ),
      ),
      child: BlocBuilder<UserSettingsCubit, UserSettingsState>(
        builder: (context, state) {
          final cubit = context.read<UserSettingsCubit>();
          final canSendEmails = config?.canResetPassword ?? false;
          return SettingsPage(
            title: locals.emailDigestTitle,
            children: [
              SettingsGroup(
                title: locals.emailDigestTitle,
                description: Text(locals.emailDigestExplanation),
                children: [
                  SettingsCardContent(
                    children: [
                      SegmentedButton<EmailDigestFrequency>(
                        multiSelectionEnabled: true,
                        emptySelectionAllowed: true,
                        onSelectionChanged: (values) =>
                            cubit.setDigestPreference(values.whereType<EmailDigestFrequency>().toList()),
                        segments: EmailDigestFrequency.values
                            .map(
                              (e) => ButtonSegment<EmailDigestFrequency>(
                                value: e,
                                enabled: canSendEmails,
                                label: Text(locals.emailDigest(e.name)),
                              ),
                            )
                            .toList(),
                        selected: state.digest.toSet(),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
