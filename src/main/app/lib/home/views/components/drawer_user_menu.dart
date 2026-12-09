import 'package:app/feed/states/main_feed.dart';
import 'package:app/identity/states/identity.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/main.dart';
import 'package:app/router.dart';
import 'package:app/user/views/components/user_profile_picture.dart';
import 'package:app/utils/models/breakpoints.dart';
import 'package:app/utils/utils.dart';
import 'package:app/utils/views/components/conditional_wrap.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// User section pinned at the bottom of the feeds drawer: who is logged in, and the app level navigation (stats,
/// settings, logout)
class DrawerUserMenu extends StatelessWidget {
  const DrawerUserMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final locals = AppLocalizations.of(context)!;
    final cubit = context.read<MainFeedCubit>();
    final isMobile = BreakPoint.get(context) == .mobile;
    final identity = getIt.get<IdentityCubit>();
    final user = identity.currentUser;
    final demoMode = context.select<IdentityCubit, bool>((cubit) => cubit.state.config?.demoMode ?? false);
    final errorCount = context.select<MainFeedCubit, int>((cubit) => cubit.state.errorCount);

    // on mobile the drawer covers the feed, so we close it when leaving the screen
    void closeDrawerIfMobile() {
      if (isMobile && cubit.state.drawerOpened) {
        cubit.toggleDrawer();
      }
    }

    return Container(
      padding: const EdgeInsets.all(pu2),
      decoration: BoxDecoration(color: colors.surfaceContainerHigh, borderRadius: .circular(16)),
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: pu,
        children: [
          Padding(
            padding: const EdgeInsets.all(pu2),
            child: Row(
              children: [
                const UserProfilePicture(size: 40),
                Gap(pu3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(user?.username ?? '', style: textTheme.titleMedium, maxLines: 1, overflow: .ellipsis),
                      if ((user?.email ?? '').isNotEmpty)
                        Text(
                          user!.email!,
                          style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          maxLines: 1,
                          overflow: .ellipsis,
                        ),
                    ],
                  ),
                ),
                IconButton(
                  key: const Key('logout-button'),
                  tooltip: locals.logout,
                  onPressed: () => identity.logout(),
                  icon: const Icon(Icons.logout),
                ),
              ],
            ),
          ),
          _DrawerMenuItem(
            icon: const Icon(Icons.show_chart),
            label: locals.stats,
            onTap: () {
              closeDrawerIfMobile();
              AutoRouter.of(context).push(StatsRoute());
            },
          ),
          if (!demoMode)
            _DrawerMenuItem(
              key: const Key('settings-button'),
              icon: ConditionalWrap(
                wrapIf: errorCount > 0,
                wrapper: (child) => Badge(
                  offset: const Offset(5, 0),
                  backgroundColor: colors.errorContainer,
                  textColor: colors.error,
                  label: Text('$errorCount'),
                  child: child,
                ),
                child: const Icon(Icons.settings_outlined),
              ),
              label: locals.settings,
              onTap: () {
                closeDrawerIfMobile();
                AutoRouter.of(context).push(SettingsShellRoute()).then((value) => cubit.refresh());
              },
            ),
        ],
      ),
    );
  }
}

class _DrawerMenuItem extends StatelessWidget {
  final Widget icon;
  final String label;
  final VoidCallback onTap;

  const _DrawerMenuItem({super.key, required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.surfaceContainerHighest,
      borderRadius: .circular(12),
      clipBehavior: .antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: pu4, vertical: pu3),
          child: Row(
            children: [
              IconTheme.merge(
                data: IconThemeData(color: colors.onSurfaceVariant, size: 20),
                child: icon,
              ),
              Gap(pu4),
              Expanded(child: Text(label, style: textTheme.labelLarge)),
              Icon(Icons.chevron_right, size: 20, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
