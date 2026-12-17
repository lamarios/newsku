import 'package:app/l10n/app_localizations.dart';
import 'package:app/settings/states/rss_feed.dart';
import 'package:app/settings/views/components/settings_widgets.dart';
import 'package:app/utils/dialog.dart';
import 'package:app/utils/utils.dart';
import 'package:app/utils/views/components/error_listener.dart';
import 'package:auto_route/annotations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_loading_indicator/loading_indicator.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class RssFeedSettingsTab extends StatelessWidget {
  const RssFeedSettingsTab({super.key});

  void toggle(BuildContext context, bool enable) {
    final cubit = context.read<RssFeedSettingsCubit>();
    final locals = AppLocalizations.of(context)!;
    if (cubit.state.loading) return;

    if (enable) {
      cubit.enable();
    } else {
      // turning it off breaks the URL in the user's readers
      okCancelDialog(
        context,
        title: locals.disableRssFeedTitle,
        content: Text(locals.disableRssFeedExplanation),
        onOk: cubit.disable,
      );
    }
  }

  void regenerate(BuildContext context) {
    final cubit = context.read<RssFeedSettingsCubit>();
    final locals = AppLocalizations.of(context)!;
    okCancelDialog(
      context,
      title: locals.regenerateRssFeedUrl,
      content: Text(locals.regenerateRssFeedUrlExplanation),
      onOk: cubit.enable,
    );
  }

  @override
  Widget build(BuildContext context) {
    final locals = AppLocalizations.of(context)!;

    return BlocProvider(
      create: (context) => RssFeedSettingsCubit(RssFeedSettingsState()),
      child: ErrorHandler<RssFeedSettingsCubit, RssFeedSettingsState>(
        child: BlocBuilder<RssFeedSettingsCubit, RssFeedSettingsState>(
          builder: (context, state) {
            final feedUrl = state.feedUrl;

            return SettingsPage(
              title: locals.rssFeed,
              children: [
                SettingsInfoBanner(text: locals.rssFeedExplanation, icon: Icons.rss_feed),
                if (state.status == null)
                  Padding(
                    padding: .all(pu4),
                    child: Center(child: SizedBox(width: 50, height: 50, child: LoadingIndicator())),
                  )
                else ...[
                  SettingsGroup(
                    children: [
                      SettingsSwitchTile(
                        key: Key('rss-feed-toggle'),
                        icon: Icons.rss_feed,
                        title: locals.enableRssFeed,
                        subtitle: locals.enableRssFeedExplanation,
                        value: state.status!.enabled,
                        onChanged: (value) => toggle(context, value),
                      ),
                    ],
                  ),
                  if (feedUrl != null)
                    SettingsGroup(
                      title: locals.rssFeedUrl,
                      description: Text(locals.rssFeedUrlWarning),
                      children: [
                        SettingsCardContent(children: [_FeedUrl(url: feedUrl)]),
                        SettingsTile(
                          key: Key('rss-feed-regenerate'),
                          icon: Icons.refresh,
                          title: locals.regenerateRssFeedUrl,
                          enabled: !state.loading,
                          onTap: () => regenerate(context),
                        ),
                      ],
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FeedUrl extends StatelessWidget {
  final String url;

  const _FeedUrl({required this.url});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final locals = AppLocalizations.of(context)!;

    return Container(
      padding: .all(pu2),
      decoration: BoxDecoration(borderRadius: .circular(5), color: colors.surfaceContainerHighest),
      child: Row(
        spacing: pu2,
        children: [
          Expanded(
            child: SelectableText(
              url,
              key: Key('rss-feed-url'),
              style: textTheme.bodyMedium?.copyWith(fontFamily: 'monospace'),
            ),
          ),
          IconButton(
            key: Key('rss-feed-copy'),
            tooltip: locals.copy,
            icon: Icon(Icons.copy),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: url));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(locals.copiedToClipboard)));
              }
            },
          ),
        ],
      ),
    );
  }
}
