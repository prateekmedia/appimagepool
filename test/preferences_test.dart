import 'dart:io';

import 'package:appimagepool/src/utils/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libadwaita/libadwaita.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol_finders/patrol_finders.dart';

import 'helpers/test_app.dart';

void main() {
  group('Preferences', () {
    appTest(
      'persists dark theme and portable flags, passes flags on launch, and restores defaults',
      ($, harness) async {
        await harness.setUp();
        File('${harness.downloadDir.path}/Demo.AppImage')
            .writeAsBytesSync(List.filled(1024, 1));

        await harness.pumpLoadedApp($);

        await $('List').tap();
        expect(MyPrefs().prefs.getInt('viewType'), 1);

        await _openPreferences($);

        expect($('Download path'), findsOneWidget);
        expect($('${harness.downloadDir.path}/'), findsOneWidget);
        expect($('Force dark theme'), findsOneWidget);
        expect($('Portable Home'), findsOneWidget);
        expect($('Portable Config'), findsOneWidget);

        await $('Force dark theme').tap();

        expect(MyPrefs().prefs.getInt('forceDark'), ThemeMode.dark.index);
        expect(_activeThemeMode($), ThemeMode.dark);

        await $('Portable Home').tap();
        await $('Portable Config').tap();

        expect(MyPrefs().prefs.getBool('is_portable_home'), isTrue);
        expect(MyPrefs().prefs.getBool('is_portablec_onfig'), isTrue);
        expect(_isSwitchOn($, 'Portable Home'), isTrue);
        expect(_isSwitchOn($, 'Portable Config'), isTrue);

        await $.tester.tapAt(const Offset(10, 10));
        await $.pumpAndTrySettle();

        await $('Installed').tap();
        await $('Demo').tap();

        expect(harness.launchedPrograms, hasLength(1));
        expect(harness.launchedPrograms.first.isPortableHome, isTrue);
        expect(harness.launchedPrograms.first.isPortableConfig, isTrue);

        await _openPreferences($);

        await $('Restore Defaults').scrollTo(view: $(Dialog).$(ListView)).tap();

        expect(MyPrefs().prefs.getInt('forceDark'), isNull);
        expect(MyPrefs().prefs.getInt('viewType'), isNull);
        expect(MyPrefs().prefs.getBool('is_portable_home'), isNull);
        expect(MyPrefs().prefs.getBool('is_portablec_onfig'), isNull);
        expect(_activeThemeMode($), ThemeMode.system);
        expect(_isSwitchOn($, 'Portable Home'), isFalse);
        expect(_isSwitchOn($, 'Portable Config'), isFalse);
      },
    );

    appTest('resets portable switches in UI when theme is already default', (
      $,
      harness,
    ) async {
      await harness.pumpLoadedApp($);

      await _openPreferences($);

      await $('Portable Home').tap();
      await $('Portable Config').tap();

      expect(_isSwitchOn($, 'Portable Home'), isTrue);
      expect(_isSwitchOn($, 'Portable Config'), isTrue);

      await $('Restore Defaults').scrollTo(view: $(Dialog).$(ListView)).tap();

      expect(_isSwitchOn($, 'Portable Home'), isFalse);
      expect(_isSwitchOn($, 'Portable Config'), isFalse);
    });
  });
}

Future<void> _openPreferences(PatrolTester $) async {
  await $(GtkPopupMenu).tap();
  await $('Preferences').tap();
  await $(Dialog).waitUntilVisible();
}

bool _isSwitchOn(PatrolTester $, String label) =>
    $.tester.widget<AdwSwitchRow>($(AdwSwitchRow).containing($(label))).value;

ThemeMode _activeThemeMode(PatrolTester $) =>
    $.tester.widget<MaterialApp>($(MaterialApp)).themeMode!;
