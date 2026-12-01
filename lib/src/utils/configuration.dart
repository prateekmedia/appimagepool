import 'package:appimagepool/src/utils/utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

abstract class ConfigurationImpl {
  Future<void> init();
}

class Configuration extends ConfigurationImpl {
  static void initWindowManager() {
    final window = WindowManager.instance.getCurrent();
    if (window == null) return;

    window
      ..title = 'AppImage Pool'
      ..setSize(const Size(1000, 600).toNative(), false)
      ..minimumSize = const Size(400, 450).toNative()
      ..isVisibleInTaskbar = true
      ..backgroundColor = Colors.transparent.toNative()
      ..titleBarStyle = TitleBarStyle.hidden
      ..setFrameless(true)
      ..show()
      ..focus();
  }

  @override
  Future<void> init() async {
    initWindowManager();
    await MyPrefs().init();
  }
}
