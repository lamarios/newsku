import 'package:app/utils/models/breakpoints.dart';
import 'package:app/utils/utils.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// From this width the settings are shown as a master / detail layout, see [SettingsShellScreen]
const double settingsWideMinWidth = 840;

bool isSettingsWide(BuildContext context) => MediaQuery.sizeOf(context).width >= settingsWideMinWidth;

/// Wrapper for a settings detail page.
///
/// On narrow screens the page is a full screen route with its own app bar. On wide screens it's displayed next to the
/// settings list, inside the shell's scaffold, so it only shows its title as a heading.
///
/// Give either [children], laid out in a scrollable column, or [child] for pages that handle their own scrolling.
class SettingsPage extends StatelessWidget {
  final String title;
  final List<Widget>? children;
  final Widget? child;
  final List<Widget>? actions;

  /// when embedded somewhere else (e.g. the first time setup), only the content is displayed
  final bool embedded;

  const SettingsPage({super.key, required this.title, this.children, this.child, this.actions, this.embedded = false})
    : assert((children == null) != (child == null), 'Either children or child must be provided');

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final wide = isSettingsWide(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final content =
        child ??
        SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(pu4, wide || embedded ? 0 : pu2, pu4, pu6 + bottomInset),
          child: Column(crossAxisAlignment: .stretch, spacing: pu6, children: children!),
        );

    if (embedded) return content;

    if (wide) {
      // opaque so pages don't show through each other while transitioning in the settings detail pane
      return ColoredBox(
        color: colors.surface,
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(pu4, pu2, pu2, pu4),
              child: Row(
                children: [
                  Expanded(child: Text(title, style: textTheme.headlineSmall)),
                  ...?actions,
                ],
              ),
            ),
            Expanded(child: content),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: Text(title),
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        actions: actions,
      ),
      body: Align(
        alignment: .topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: BreakPoint.tablet.maxWidth),
          child: content,
        ),
      ),
    );
  }
}

/// A titled group of settings, each child is shown as its own rounded card, stacked closely together
class SettingsGroup extends StatelessWidget {
  final String? title;

  /// small text below the title, to explain the whole group
  final Widget? description;
  final List<Widget> children;

  const SettingsGroup({super.key, this.title, this.description, required this.children});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    const outer = Radius.circular(20);
    const inner = Radius.circular(6);

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(left: pu4, bottom: pu2),
            child: Text(title!, style: textTheme.labelLarge?.copyWith(color: colors.primary)),
          ),
        if (description != null)
          Padding(
            padding: const EdgeInsets.only(left: pu4, right: pu4, bottom: pu3),
            child: DefaultTextStyle.merge(
              style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              child: description!,
            ),
          ),
        ...children.indexed.map((e) {
          final (index, child) = e;
          final first = index == 0;
          final last = index == children.length - 1;
          return Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 2),
            child: Material(
              color: colors.surfaceContainer,
              clipBehavior: .antiAlias,
              borderRadius: BorderRadius.vertical(top: first ? outer : inner, bottom: last ? outer : inner),
              child: child,
            ),
          );
        }),
      ],
    );
  }
}

/// A single setting row, meant to be used in a [SettingsGroup]
class SettingsTile extends StatelessWidget {
  final IconData? icon;
  final String title;
  final Widget? subtitle;
  final Widget? trailing;

  /// content shown below the title row, full width (e.g. a slider or a text field)
  final Widget? below;
  final VoidCallback? onTap;
  final bool selected;
  final bool enabled;

  /// colors the icon and title, e.g. for destructive actions
  final Color? color;

  const SettingsTile({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.below,
    this.onTap,
    this.selected = false,
    this.enabled = true,
    this.color,
  });

  /// chevron used for tiles opening another page
  static const Widget navigate = Icon(Icons.chevron_right);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    final titleColor = color ?? (selected ? colors.onSecondaryContainer : colors.onSurface);
    final subtitleColor = selected ? colors.onSecondaryContainer : colors.onSurfaceVariant;

    final tile = Ink(
      color: selected ? colors.secondaryContainer : null,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: pu4, vertical: pu3),
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              Row(
                children: [
                  if (icon != null) ...[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected ? colors.primary : color?.withValues(alpha: 0.12) ?? colors.secondaryContainer,
                      ),
                      child: Icon(
                        icon,
                        size: 20,
                        color: selected ? colors.onPrimary : color ?? colors.onSecondaryContainer,
                      ),
                    ),
                    Gap(pu4),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(title, style: textTheme.bodyLarge?.copyWith(color: titleColor)),
                        if (subtitle != null)
                          DefaultTextStyle.merge(
                            style: textTheme.bodyMedium?.copyWith(color: subtitleColor),
                            child: subtitle!,
                          ),
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    Gap(pu2),
                    IconTheme.merge(
                      data: IconThemeData(color: colors.onSurfaceVariant),
                      child: trailing!,
                    ),
                  ],
                ],
              ),
              if (below != null) ...[Gap(pu3), below!],
            ],
          ),
        ),
      ),
    );

    return enabled ? tile : Opacity(opacity: 0.5, child: tile);
  }
}

/// [SettingsTile] with a switch, the whole row toggles it
class SettingsSwitchTile extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const SettingsSwitchTile({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: SettingsTile(
        icon: icon,
        title: title,
        subtitle: subtitle == null ? null : Text(subtitle!),
        onTap: () => onChanged(!value),
        trailing: Switch(value: value, onChanged: onChanged),
      ),
    );
  }
}

/// Padded content for a [SettingsGroup] entry that isn't a simple row, e.g. a form
class SettingsCardContent extends StatelessWidget {
  final List<Widget> children;

  const SettingsCardContent({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(pu4),
      child: Column(crossAxisAlignment: .stretch, spacing: pu3, children: children),
    );
  }
}

/// Highlighted information message
class SettingsInfoBanner extends StatelessWidget {
  final String text;
  final IconData icon;

  const SettingsInfoBanner({super.key, required this.text, this.icon = Icons.info_outline});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(pu4),
      decoration: BoxDecoration(color: colors.tertiaryContainer, borderRadius: .circular(16)),
      child: Row(
        crossAxisAlignment: .start,
        spacing: pu3,
        children: [
          Icon(icon, size: 20, color: colors.onTertiaryContainer),
          Expanded(
            child: Text(text, style: textTheme.bodyMedium?.copyWith(color: colors.onTertiaryContainer)),
          ),
        ],
      ),
    );
  }
}
