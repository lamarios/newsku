import 'package:app/l10n/app_localizations.dart';
import 'package:app/settings/states/general.dart';
import 'package:app/settings/views/components/settings_widgets.dart';
import 'package:app/user/models/read_item_handling.dart';
import 'package:app/utils/views/components/error_listener.dart';
import 'package:auto_route/annotations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_loading_indicator/loading_indicator.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class GeneralSettingsTab extends StatelessWidget {
  const GeneralSettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final locals = AppLocalizations.of(context)!;

    return BlocProvider(
      create: (context) => GeneralSettingsCubit(GeneralSettingsState()),
      child: ErrorHandler<GeneralSettingsCubit, GeneralSettingsState>(
        child: BlocBuilder<GeneralSettingsCubit, GeneralSettingsState>(
          builder: (context, state) {
            final cubit = context.read<GeneralSettingsCubit>();
            final importance = state.user?.minimumImportance ?? 0;

            if (state.loading) {
              return SettingsPage(
                title: locals.articlePreference,
                child: Center(child: SizedBox(width: 50, height: 50, child: LoadingIndicator())),
              );
            }

            return SettingsPage(
              title: locals.articlePreference,
              children: [
                SettingsGroup(
                  description: Text(locals.articlePreferencesExplanation),
                  children: [
                    SettingsCardContent(
                      children: [
                        TextField(
                          key: Key('article-preferences'),
                          controller: cubit.preferenceController,
                          minLines: 4,
                          maxLines: 8,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: colors.surfaceContainerHighest,
                            border: OutlineInputBorder(borderRadius: .circular(12), borderSide: BorderSide.none),
                          ),
                        ),
                        Align(
                          alignment: .centerRight,
                          child: FilledButton.icon(
                            onPressed: () async {
                              await cubit.setAiPreferences();
                              if (context.mounted) {
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(SnackBar(content: Text(locals.preferenceUpdated)));
                              }
                            },
                            label: Text(locals.update),
                            icon: Icon(Icons.save),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SettingsGroup(
                  title: locals.feeds,
                  children: [
                    SettingsTile(
                      icon: Icons.filter_alt_outlined,
                      title: locals.minimumNewsScore,
                      subtitle: Text(locals.minimumNewsScoreExplanation),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(color: colors.primaryContainer, borderRadius: .circular(100)),
                        child: Text(
                          '$importance',
                          style: textTheme.labelLarge?.copyWith(color: colors.onPrimaryContainer),
                        ),
                      ),
                      below: Slider(
                        min: 0,
                        max: 100,
                        divisions: 20,
                        label: importance.toString(),
                        value: importance.toDouble(),
                        onChanged: (double value) => cubit.setAndSaveImportance(value),
                      ),
                    ),
                    SettingsTile(
                      icon: Icons.mark_email_read_outlined,
                      title: locals.readItemHandling,
                      subtitle: Text(locals.readItemHandlingExplanation),
                      below: DropdownMenu<ReadItemHandling>(
                        key: Key('read-item-handling'),
                        expandedInsets: EdgeInsets.zero,
                        initialSelection: state.user?.readItemHandling ?? ReadItemHandling.none,
                        onSelected: cubit.setReadItemPreference,
                        dropdownMenuEntries: ReadItemHandling.values
                            .map((h) => DropdownMenuEntry(value: h, label: h.getLabel(context)))
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
