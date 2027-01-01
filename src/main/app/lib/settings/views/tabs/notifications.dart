import 'package:app/home/state/local_preferences.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/notifications/notification_handler.dart';
import 'package:app/settings/views/components/settings_widgets.dart';
import 'package:auto_route/annotations.dart';
import 'package:awesome_notifications/awesome_notifications.dart' hide NotificationHandler;
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class NotificationsTab extends StatelessWidget {
  const NotificationsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final locals = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (context) => LocalPreferencesCubit(LocalPreferencesState()),
      child: BlocBuilder<LocalPreferencesCubit, LocalPreferencesState>(
        builder: (context, state) {
          final cubit = context.read<LocalPreferencesCubit>();
          return SettingsPage(
            title: locals.notifications,
            children: [
              SettingsGroup(
                children: [
                  SettingsSwitchTile(
                    icon: Icons.notifications_outlined,
                    value: state.notifications,
                    title: locals.notifications,
                    subtitle: locals.notificationsSubtitle,
                    onChanged: (value) {
                      if (value) {
                        AwesomeNotifications().isNotificationAllowed().then((isAllowed) {
                          if (!isAllowed) {
                            AwesomeNotifications().requestPermissionToSendNotifications(openSettingsWhenDenied: true);
                          }
                        });
                      }
                      cubit.setNotifications(value);
                    },
                  ),
                  SettingsTile(
                    icon: Icons.schedule,
                    enabled: state.notifications,
                    title: locals.notificationFrequency,
                    subtitle: Text(locals.nHours(state.notificationsFrequency)),
                    below: Slider(
                      min: 1,
                      max: 24,
                      divisions: 23,
                      label: locals.nHours(state.notificationsFrequency),
                      value: state.notificationsFrequency.toDouble(),
                      onChanged: state.notifications
                          ? (double value) => cubit.setNotificationsFrequency(value.toInt())
                          : null,
                    ),
                  ),
                ],
              ),
              if (kDebugMode)
                SettingsGroup(
                  title: 'Debug',
                  children: [
                    SettingsTile(
                      icon: Icons.bug_report_outlined,
                      title: 'Test notification',
                      onTap: () => NotificationHandler.checkNewFeedItems(),
                    ),
                    SettingsTile(
                      icon: Icons.bug_report_outlined,
                      title: 'Test work manager',
                      onTap: () => NotificationHandler.testWorkmanager(),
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
