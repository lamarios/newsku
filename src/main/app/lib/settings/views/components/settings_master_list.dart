import 'dart:io';
import 'dart:ui';

import 'package:app/home/state/local_preferences.dart';
import 'package:app/identity/states/identity.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/main.dart';
import 'package:app/router.dart';
import 'package:app/settings/states/main_settings.dart';
import 'package:app/settings/views/components/settings_widgets.dart';
import 'package:app/user/views/components/user_profile_picture.dart';
import 'package:app/utils/motion.dart';
import 'package:app/utils/utils.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motor/motor.dart';

const _appColors = [
  Colors.deepOrange,
  Colors.deepPurple,
  Colors.amber,
  Colors.green,
  Colors.pink,
  Colors.blue,
  Colors.grey,
  Colors.red,
  Colors.teal,
];

class SettingsMasterList extends StatelessWidget {
  final String selectedRouteName;
  final Function(PageRouteInfo route) onTap;

  const SettingsMasterList({super.key, required this.selectedRouteName, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final locals = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final isAndroid = !kIsWeb && Platform.isAndroid;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final prefs = getIt.get<LocalPreferencesCubit>();

    // only highlight the current page when it's displayed next to the list
    bool selected(String routeName) => isSettingsWide(context) && selectedRouteName == routeName;

    return BlocProvider(
      create: (context) => MainSettingsCubit(MainSettingsState()),
      child: BlocBuilder<MainSettingsCubit, MainSettingsState>(
        builder: (context, state) {
          final digest = context.select((IdentityCubit c) => c.currentUser?.emailDigest ?? []);
          final dynamicColor = context.select((LocalPreferencesCubit p) => p.state.dynamicColor);

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(pu4, pu2, pu4, pu6 + bottomInset),
            child: Column(
              crossAxisAlignment: .stretch,
              spacing: pu6,
              children: [
                _ProfileHeader(selected: selected(UserSettingsRoute.name), onTap: () => onTap(UserSettingsRoute())),
                SettingsGroup(
                  title: locals.content,
                  children: [
                    SettingsTile(
                      icon: Icons.rss_feed,
                      title: locals.feeds,
                      subtitle: Text(locals.nFeedsAndCategories(state.categories, state.feeds)),
                      trailing: SettingsTile.navigate,
                      selected: selected(FeedsSettingsRoute.name),
                      onTap: () => onTap(FeedsSettingsRoute()),
                    ),
                    SettingsTile(
                      icon: Icons.grid_view_rounded,
                      title: locals.layout,
                      trailing: SettingsTile.navigate,
                      selected: selected(LayoutSettingsRoute.name),
                      onTap: () => onTap(LayoutSettingsRoute()),
                    ),
                    SettingsTile(
                      icon: Icons.auto_awesome,
                      title: locals.articlePreference,
                      subtitle: Text(locals.articlePreferencesSubtitle),
                      trailing: SettingsTile.navigate,
                      selected: selected(GeneralSettingsRoute.name),
                      onTap: () => onTap(GeneralSettingsRoute()),
                    ),
                    if (isAndroid)
                      SettingsTile(
                        icon: Icons.notifications_outlined,
                        title: locals.notifications,
                        subtitle: Text(locals.notificationsSubtitle),
                        trailing: SettingsTile.navigate,
                        selected: selected(NotificationsRoute.name),
                        onTap: () => onTap(NotificationsRoute()),
                      ),
                  ],
                ),
                SettingsGroup(
                  title: locals.integrations,
                  children: [
                    SettingsTile(
                      key: const Key('settings-rss-feed'),
                      icon: Icons.podcasts,
                      title: locals.rssFeed,
                      subtitle: Text(locals.rssFeedSubtitle),
                      trailing: SettingsTile.navigate,
                      selected: selected(RssFeedSettingsRoute.name),
                      onTap: () => onTap(RssFeedSettingsRoute()),
                    ),
                  ],
                ),
                SettingsGroup(
                  title: locals.appearance,
                  description: Row(
                    spacing: pu,
                    children: [
                      Icon(Icons.smartphone, size: 14, color: colors.onSurfaceVariant),
                      Expanded(child: Text(locals.deviceOnlySettings)),
                    ],
                  ),
                  children: [
                    SettingsTile(
                      icon: Icons.contrast,
                      title: locals.theme,
                      below: SegmentedButton<ThemeMode>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_outlined),
                            label: Text(locals.appTheme(ThemeMode.light.name)),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_outlined),
                            label: Text(locals.appTheme(ThemeMode.dark.name)),
                          ),
                          ButtonSegment(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto_outlined),
                            label: Text(locals.appTheme(ThemeMode.system.name)),
                          ),
                        ],
                        selected: {context.select((LocalPreferencesCubit p) => p.state.theme)},
                        onSelectionChanged: (value) => prefs.setBrightness(value.first),
                      ),
                    ),
                    if (isAndroid)
                      SettingsSwitchTile(
                        icon: Icons.wallpaper,
                        title: locals.dynamicColor,
                        subtitle: locals.dynamicColorExplanation,
                        value: dynamicColor,
                        onChanged: prefs.setDynamicColor,
                      ),
                    if (!dynamicColor)
                      SettingsTile(icon: Icons.palette_outlined, title: locals.appColor, below: _ColorPicker()),
                    SettingsSwitchTile(
                      icon: Icons.dark_mode,
                      title: locals.blackBackground,
                      subtitle: locals.blackBackgroundExplanation,
                      value: context.select((LocalPreferencesCubit p) => p.state.blackBackground),
                      onChanged: prefs.setBlackBackground,
                    ),
                    SettingsSwitchTile(
                      icon: Icons.animation,
                      title: locals.reduceMotion,
                      subtitle: locals.reduceMotionExplanation,
                      value: context.select((LocalPreferencesCubit p) => p.state.reduceMotion),
                      onChanged: prefs.setReduceMotion,
                    ),
                  ],
                ),
                SettingsGroup(
                  title: locals.account,
                  children: [
                    SettingsTile(
                      icon: Icons.mail_outline,
                      title: locals.emailDigestTitle,
                      subtitle: Text(
                        digest.isEmpty
                            ? locals.emailDigestExplanation
                            : digest.map((d) => locals.emailDigest(d.name)).join(', '),
                      ),
                      trailing: SettingsTile.navigate,
                      selected: selected(EmailDigestRoute.name),
                      onTap: () => onTap(EmailDigestRoute()),
                    ),
                    SettingsTile(
                      icon: Icons.person_outline,
                      title: locals.emailAndPassword,
                      trailing: SettingsTile.navigate,
                      selected: selected(UserSettingsRoute.name),
                      onTap: () => onTap(UserSettingsRoute()),
                    ),
                    SettingsTile(
                      icon: Icons.key,
                      title: locals.apiKeys,
                      subtitle: Text(locals.apiKeysSubtitle),
                      trailing: SettingsTile.navigate,
                      selected: selected(ApiKeysSettingsRoute.name),
                      onTap: () => onTap(ApiKeysSettingsRoute()),
                    ),
                  ],
                ),
                SettingsGroup(
                  children: [
                    SettingsTile(
                      icon: Icons.info_outline,
                      title: locals.about,
                      trailing: SettingsTile.navigate,
                      selected: selected(InfoRoute.name),
                      onTap: () => onTap(InfoRoute()),
                    ),
                    SettingsTile(
                      key: const Key('settings-logout'),
                      icon: Icons.logout,
                      title: locals.logout,
                      color: colors.error,
                      onTap: () => getIt.get<IdentityCubit>().logout(),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Who is logged in, opens the account settings
class _ProfileHeader extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;

  const _ProfileHeader({required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final user = context.select((IdentityCubit c) => c.currentUser);

    return Material(
      color: selected ? colors.secondaryContainer : colors.surfaceContainer,
      borderRadius: .circular(28),
      clipBehavior: .antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(pu4),
          child: Row(
            children: [
              const UserProfilePicture(size: 56),
              Gap(pu4),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(user?.username ?? '', style: textTheme.titleLarge, maxLines: 1, overflow: .ellipsis),
                    if ((user?.email ?? '').isNotEmpty)
                      Text(
                        user!.email!,
                        style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                        maxLines: 1,
                        overflow: .ellipsis,
                      ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _ColorPicker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final selectedColor = context.select((LocalPreferencesCubit p) => p.state.themeColor).toARGB32();

    return Wrap(
      spacing: pu3,
      runSpacing: pu3,
      children: _appColors.map((c) {
        final isSelected = selectedColor == c.toARGB32();
        return InkWell(
          customBorder: const CircleBorder(),
          onTap: () => getIt.get<LocalPreferencesCubit>().setColor(c),
          child: SingleMotionBuilder(
            from: 0,
            value: isSelected ? 1 : 0,
            motion: motionOrNone(context, MaterialSpringMotion.expressiveSpatialSlow()),
            builder: (context, springValue, child) {
              // the spring overshoots past 0 and 1, which would give the check mark a negative size
              final value = springValue.clamp(0.0, 1.0);
              return Container(
                width: 40,
                height: 40,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(width: 2, color: Color.lerp(Colors.transparent, colors.primary, value)!),
                ),
                child: Container(
                  decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                  child: Opacity(
                    opacity: value,
                    child: Icon(Icons.check, size: lerpDouble(0, 18, value), color: Colors.white),
                  ),
                ),
              );
            },
          ),
        );
      }).toList(),
    );
  }
}
