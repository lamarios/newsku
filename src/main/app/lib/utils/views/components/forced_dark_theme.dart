import 'package:app/home/state/local_preferences.dart';
import 'package:app/utils/views/components/loading_indicator_theme_bridge.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Displays its content with the dark theme, whatever the theme of the app is.
class ForcedDarkThemeBuilder extends StatelessWidget {
  final Widget Function(BuildContext context) builder;

  const ForcedDarkThemeBuilder({super.key, required this.builder});

  /// Generating a theme is slow and every picture card needs the same one, so the last one is kept and shared
  static ({Color appColor, bool blackBackground, ThemeData theme})? _cached;

  static ThemeData _themeFor(Color appColor, bool blackBackground) {
    final cached = _cached;
    if (cached != null && cached.appColor == appColor && cached.blackBackground == blackBackground) {
      return cached.theme;
    }

    final theme = ThemeData(
      colorScheme: .fromSeed(
        seedColor: appColor,
        brightness: Brightness.dark,
        surface: blackBackground ? Colors.black : Color.fromARGB(255, 17, 18, 20),
        surfaceContainerHigh: Color.fromARGB(255, 35, 36, 40),
        onSurface: Colors.white,
      ),
    );
    _cached = (appColor: appColor, blackBackground: blackBackground, theme: theme);
    return theme;
  }

  @override
  Widget build(BuildContext context) {
    final (appColor, blackBackground) = context.select(
      (LocalPreferencesCubit c) => (c.state.appColor, c.state.blackBackground),
    );
    return Theme(
      data: _themeFor(appColor, blackBackground),
      child: LoadingIndicatorThemeBridge(child: Builder(builder: builder)),
    );
  }
}
