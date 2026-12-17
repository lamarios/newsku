import 'package:material_loading_indicator/loading_indicator.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/settings/states/feeds.dart';
import 'package:app/settings/views/components/feed_category.dart';
import 'package:app/settings/views/components/settings_widgets.dart';
import 'package:app/utils/dialog.dart';
import 'package:app/utils/utils.dart';
import 'package:app/utils/views/components/drag_auto_scroll.dart';
import 'package:app/utils/views/components/error_listener.dart';
import 'package:auto_route/auto_route.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const _validUrl = r"[(http(s)?):\/\/(www\.)?a-zA-Z0-9@:%._\+~#=]{2,256}\.[a-z]{2,6}\b([-a-zA-Z0-9@:%_\+.~#?&//=]*)";

final _formKey = GlobalKey<FormState>();

@RoutePage()
class FeedsSettingsTab extends StatelessWidget {
  final bool fromFirstTimeSetup;
  const FeedsSettingsTab({super.key, this.fromFirstTimeSetup = false});

  Future<void> addCategory(BuildContext context) async {
    final locals = AppLocalizations.of(context)!;
    String? name = await showTextInputDialog(context, locals.addCategory);

    if (context.mounted && name != null) {
      context.read<FeedsSettingsCubit>().addFeedCategory(name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final locals = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    return SettingsPage(
      embedded: fromFirstTimeSetup,
      title: locals.feeds,
      child: BlocProvider(
        create: (context) => FeedsSettingsCubit(FeedsSettingsState()),
        child: ErrorHandler<FeedsSettingsCubit, FeedsSettingsState>(
          child: BlocBuilder<FeedsSettingsCubit, FeedsSettingsState>(
            builder: (context, state) {
              var cubit = context.read<FeedsSettingsCubit>();

              // only the first load replaces the page with a spinner, reloads (adding, deleting or importing feeds)
              // keep the list on screen so it doesn't have to be rebuilt from scratch.
              return state.loading && state.feeds.isEmpty
                  ? Center(child: SizedBox(width: 50, height: 50, child: LoadingIndicator()))
                  : Stack(
                      children: [
                        Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: pu4),
                              child: Container(
                                padding: const EdgeInsets.all(pu4),
                                decoration: BoxDecoration(color: colors.surfaceContainer, borderRadius: .circular(20)),
                                child: Column(
                                  crossAxisAlignment: .stretch,
                                  spacing: pu3,
                                  children: [
                                    Form(
                                      key: _formKey,
                                      child: Row(
                                        crossAxisAlignment: .center,
                                        spacing: pu2,
                                        children: [
                                          Expanded(
                                            child: TextFormField(
                                              controller: cubit.newFeedController,
                                              autofillHints: [AutofillHints.url],
                                              keyboardType: TextInputType.url,
                                              decoration: InputDecoration(
                                                label: Text(locals.newFeedUrl),
                                                prefixIcon: Icon(Icons.rss_feed),
                                              ),
                                              validator: (value) {
                                                if (!RegExp(_validUrl).hasMatch(value ?? '')) {
                                                  return locals.invalidUrl;
                                                }
                                                return null;
                                              },
                                              onFieldSubmitted: (_) {
                                                if (_formKey.currentState!.validate()) {
                                                  cubit.addFeed();
                                                }
                                              },
                                            ),
                                          ),
                                          FilledButton.icon(
                                            onPressed: state.loading
                                                ? null
                                                : () {
                                                    if (_formKey.currentState!.validate()) {
                                                      cubit.addFeed();
                                                    }
                                                  },
                                            label: Text(locals.addFeed),
                                            icon: Icon(Icons.add),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Wrap(
                                      spacing: pu2,
                                      runSpacing: pu2,
                                      children: [
                                        if (state.feeds.isNotEmpty)
                                          ActionChip(
                                            key: Key('add-category'),
                                            onPressed: () => addCategory(context),
                                            label: Text(locals.addCategory),
                                            avatar: Icon(Icons.create_new_folder_outlined),
                                          ),
                                        ActionChip(
                                          onPressed: () => cubit.exportFeed(),
                                          label: Text(locals.export),
                                          avatar: Icon(Icons.download),
                                        ),
                                        ActionChip(
                                          onPressed: () async {
                                            PlatformFile? result = await FilePicker.pickFile(
                                              allowedExtensions: ['opml'],
                                              type: FileType.custom,
                                            );

                                            if (result != null) {
                                              final feeds = await cubit.importFeeds(await result.readAsBytes());
                                              if (context.mounted && feeds.isNotEmpty) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(content: Text(locals.importedNFeeds(feeds.length))),
                                                );
                                              }
                                            }
                                          },
                                          label: Text(locals.import),
                                          avatar: Icon(Icons.upload),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            state.feeds.isEmpty
                                ? Expanded(
                                    child: Column(
                                      crossAxisAlignment: .center,
                                      mainAxisAlignment: .center,
                                      spacing: pu6,
                                      children: [
                                        Icon(Icons.sentiment_neutral_outlined, size: 50),
                                        Text(locals.noFeeds, style: textTheme.bodyLarge),
                                      ],
                                    ),
                                  )
                                : Expanded(
                                    child: DragAutoScroll(
                                      // categories out of view can't be reached otherwise while dragging a feed
                                      enabled: state.draggingFeed,
                                      builder: (context, controller) => CustomScrollView(
                                        controller: controller,
                                        slivers: [
                                          SliverPadding(
                                            padding: const EdgeInsets.fromLTRB(pu4, pu2, pu4, pu6),
                                            sliver: state.draggingFeed
                                                ? SliverList.builder(
                                                    itemCount: state.categories.length,
                                                    itemBuilder: (context, index) =>
                                                        FeedCategoryDragTarget(category: state.categories[index]),
                                                  )
                                                : SliverMainAxisGroup(
                                                    slivers: [
                                                      for (final c in state.categories)
                                                        FeedCategoryView(
                                                          key: ValueKey(c.id),
                                                          category: c,
                                                          feeds: state.feeds
                                                              .where((f) => f.category?.id == c.id)
                                                              .toList(),
                                                        ),
                                                    ],
                                                  ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                          ],
                        ),
                        // over the content rather than above it, so the page doesn't jump when it shows up
                        if (state.loading) Positioned(top: 0, left: 0, right: 0, child: LinearProgressIndicator()),
                      ],
                    );
            },
          ),
        ),
      ),
    );
  }
}
