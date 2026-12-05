import 'dart:io';

import 'package:appimagepool/src/app.dart';
import 'package:appimagepool/src/features/download/data/download_provider.dart';
import 'package:appimagepool/src/features/home/data/portable_appimage_provider.dart';
import 'package:appimagepool/src/utils/utils.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:patrol_finders/patrol_finders.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_http_adapter.dart';
import 'fake_program_utils.dart';

const patrolTestConfig = PatrolTesterConfig(
  settlePolicy: SettlePolicy.trySettle,
  settleTimeout: Duration(milliseconds: 500),
);

void appTest(
  String description,
  Future<void> Function(PatrolTester $, TestAppHarness harness) callback,
) {
  patrolWidgetTest(description, config: patrolTestConfig, ($) async {
    final harness = TestAppHarness();
    addTearDown(harness.tearDown);
    await callback($, harness);
  });
}

class TestAppHarness {
  Directory? _rootTempDir;
  late Directory downloadDir;
  late FakeHttpAdapter httpAdapter;
  final List<LaunchedProgram> launchedPrograms = [];

  Future<void> setUp({
    Map<String, Object> initialPrefs = const {},
    bool failCatalogFetch = false,
  }) async {
    TestWidgetsFlutterBinding.ensureInitialized();

    final root = Directory.systemTemp.createTempSync('appimagepool_test_');
    _rootTempDir = root;
    downloadDir = Directory('${root.path}/Applications')..createSync();
    final applicationsDir = Directory('${root.path}/applications')
      ..createSync();
    final iconsDir = Directory('${root.path}/icons')..createSync();
    final cacheDir = Directory('${root.path}/cache')..createSync();

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (MethodCall methodCall) async => cacheDir.path,
        );

    SharedPreferences.setMockInitialValues({
      'path': '${downloadDir.path}/',
      'applicationsDir': '${applicationsDir.path}/',
      'iconsDir': '${iconsDir.path}/',
      ...initialPrefs,
    });
    await MyPrefs().init();

    httpAdapter = FakeHttpAdapter()..failCatalogFetch = failCatalogFetch;
  }

  Future<void> pumpApp(
    PatrolTester $, {
    Size surfaceSize = const Size(1280, 800),
  }) async {
    $.tester.view.physicalSize = surfaceSize;
    $.tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      $.tester.view.resetPhysicalSize();
      $.tester.view.resetDevicePixelRatio();
    });

    await $.pumpWidget(
      ProviderScope(
        overrides: [
          dioProvider.overrideWithValue(Dio()..httpClientAdapter = httpAdapter),
          programUtilsProvider.overrideWith(
            (ref) => FakeProgramUtils(
              ref.read(portableAppImageProvider),
              ref.watch(downloadPathProvider),
              launchedPrograms,
            ),
          ),
        ],
        child: const MyApp(),
      ),
    );
  }

  Future<void> pumpLoadedApp(PatrolTester $) async {
    if (_rootTempDir == null) {
      await setUp();
    }

    await pumpApp($);
    await waitForCatalogLoaded($);
  }

  Future<void> waitForCatalogLoaded(PatrolTester $) async {
    await waitUntilAppears($, $('Others'));
    await $('Featured Apps').waitUntilVisible();
    await $.pumpAndTrySettle();
  }

  Future<void> waitUntilAppears(PatrolTester $, PatrolFinder finder) async {
    await waitUntil($, () => finder.evaluate().isNotEmpty);
    await finder.waitUntilVisible();
  }

  Future<void> waitUntil(
    PatrolTester $,
    bool Function() condition, {
    Duration timeout = const Duration(seconds: 5),
  }) {
    return Future.doWhile(() async {
      if (condition()) return false;

      await $.tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await $.pump(const Duration(milliseconds: 50));
      return true;
    }).timeout(timeout);
  }

  Future<void> tearDown() async {
    final dir = _rootTempDir;
    if (dir != null && dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
  }
}
