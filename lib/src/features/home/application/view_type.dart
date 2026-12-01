import 'package:appimagepool/src/utils/utils.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final viewTypeProvider = NotifierProvider<ViewTypeNotifier, int>(
  ViewTypeNotifier.new,
);

class ViewTypeNotifier extends Notifier<int> {
  @override
  int build() {
    return MyPrefs().prefs.getInt('viewType') ?? 0;
  }

  void update() {
    state = state == 1 ? 0 : state + 1;
    MyPrefs().prefs.setInt('viewType', state);
  }

  void reset() {
    state = 0;
    MyPrefs().prefs.remove('viewType');
  }
}
