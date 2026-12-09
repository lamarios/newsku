import 'package:app/l10n/app_localizations.dart';
import 'package:app/utils/utils.dart';
import 'package:material_ui/material_ui.dart';

class SettingsEmptyDetails extends StatelessWidget {
  const SettingsEmptyDetails({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final locals = AppLocalizations.of(context)!;

    return Center(
      child: Column(
        mainAxisSize: .min,
        spacing: pu4,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(color: colors.surfaceContainerHigh, shape: BoxShape.circle),
            child: Icon(Icons.tune, size: 44, color: colors.primary),
          ),
          Text(locals.selectSetting, style: textTheme.bodyLarge?.copyWith(color: colors.onSurfaceVariant)),
        ],
      ),
    );
  }
}
