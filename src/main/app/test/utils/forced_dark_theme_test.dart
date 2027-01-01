import 'package:app/home/state/local_preferences.dart';
import 'package:app/main.dart';
import 'package:app/utils/views/components/forced_dark_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helper_widget/test_app_setup_widget.dart';
import '../test_utils.dart';

void main() {
  setUp(() => setupTests());

  testWidgets('The dark theme is shared and follows the preferences', (tester) async {
    final themes = <int, ThemeData>{};
    Widget card(int index) => ForcedDarkThemeBuilder(
      builder: (context) {
        themes[index] = Theme.of(context);
        return SizedBox();
      },
    );

    await tester.pumpWidget(TestSetup(child: Column(children: [card(0), card(1)])));
    await tester.pumpAndSettle();

    final initial = themes[0]!;
    expect(initial.brightness, Brightness.dark);
    expect(themes[1]!.colorScheme, same(initial.colorScheme));

    final preferences = getIt.get<LocalPreferencesCubit>();
    await preferences.setBlackBackground(true);
    await tester.pumpAndSettle();
    expect(themes[0]!.colorScheme.surface, Colors.black);
    expect(themes[1]!.colorScheme, same(themes[0]!.colorScheme));

    await preferences.setColor(Colors.blue);
    await tester.pumpAndSettle();
    expect(themes[0]!.colorScheme.primary, isNot(initial.colorScheme.primary));
    expect(themes[0]!.colorScheme.surface, Colors.black);
  });
}
