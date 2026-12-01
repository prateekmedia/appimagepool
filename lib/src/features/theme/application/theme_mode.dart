import 'package:appimagepool/src/utils/utils.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    return ThemeMode.values.firstWhere(
      (ele) => ele.index == (MyPrefs().prefs.getInt('forceDark') ?? 0),
    );
  }

  void toggle(bool isDark) {
    state = isDark ? ThemeMode.light : ThemeMode.dark;
    MyPrefs().prefs.setInt('forceDark', state.index);
  }

  void reset() {
    state = ThemeMode.system;
    MyPrefs().prefs.remove('forceDark');
  }
}
