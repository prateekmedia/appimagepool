import 'package:appimagepool/src/features/home/data/portable_appimage_provider.dart';
import 'package:appimagepool/src/utils/program_utils.dart';

typedef LaunchedProgram = ({
  String location,
  String program,
  bool isPortableHome,
  bool isPortableConfig,
});

class FakeProgramUtils extends ProgramUtils {
  FakeProgramUtils(
    this._portableNotifier,
    this._defaultLocation,
    this._launchedPrograms,
  ) : super(_portableNotifier, _defaultLocation);

  final PortableAppImageNotifier _portableNotifier;
  final String _defaultLocation;
  final List<LaunchedProgram> _launchedPrograms;

  @override
  Future<int> runProgram({String? location, required String program}) async {
    _launchedPrograms.add((
      location: location ?? _defaultLocation,
      program: program,
      isPortableHome: _portableNotifier.isPortableHome,
      isPortableConfig: _portableNotifier.isPortableConfig,
    ));
    return 0;
  }
}
