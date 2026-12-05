import 'package:appimagepool/src/utils/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/test_app.dart';

void main() {
  group('Browse and catalog', () {
    appTest('loads featured apps and categorized sections from catalog', (
      $,
      harness,
    ) async {
      await harness.setUp();
      await harness.pumpApp($);

      expect($('Fetching Software…'), findsOneWidget);

      await harness.waitForCatalogLoaded($);

      expect($('Featured Apps'), findsOneWidget);
      expect($('VLC Media Player'), findsWidgets);
      expect($('VS Code'), findsWidgets);
      expect($('Audacity'), findsWidgets);
      expect($('Krita'), findsWidgets);
      expect($('Mystery Tool'), findsWidgets);

      expect($('Multimedia'), findsWidgets);
      expect($('Development'), findsWidgets);
      expect($('Audio'), findsWidgets);
      expect($('Graphics'), findsWidgets);
      expect($('Others'), findsWidgets);
    });

    appTest('shows offline error when catalog fails and recovers on retry', (
      $,
      harness,
    ) async {
      await harness.setUp(failCatalogFetch: true);
      await harness.pumpApp($);

      await $("Can't connect").waitUntilVisible();
      expect($('Retry'), findsOneWidget);

      harness.httpAdapter.failCatalogFetch = false;
      await $('Retry').tap();
      await harness.waitForCatalogLoaded($);

      expect($("Can't connect"), findsNothing);
      expect($('Featured Apps'), findsOneWidget);
      expect($('VS Code'), findsWidgets);
    });

    appTest('filters by sidebar category and returns to Explore', (
      $,
      harness,
    ) async {
      await harness.pumpLoadedApp($);

      await $('Development').first.tap();

      expect($('Featured Apps'), findsNothing);
      expect($('VS Code'), findsOneWidget);
      expect($('Audacity'), findsNothing);

      await $('Explore').tap();

      expect($('Featured Apps'), findsOneWidget);
      expect($('Audacity'), findsWidgets);
    });

    appTest(
      'searches case-insensitively, shows empty state, and closes with Escape',
      ($, harness) async {
        await harness.pumpLoadedApp($);

        await $(Icons.search).tap();
        expect($(EditableText), findsOneWidget);

        await $(EditableText).enterText('aUdAc', hideKeyboard: false);
        expect($('Audacity'), findsOneWidget);
        expect($('VS Code'), findsNothing);

        await $(EditableText)
            .enterText('nonexistentapp12345', hideKeyboard: false);
        expect(
          $('No Results Found,\nTry changing search terms.'),
          findsOneWidget,
        );

        await $.tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await $.pump();

        expect($(EditableText), findsNothing);
        expect($('Featured Apps'), findsOneWidget);
      },
    );

    appTest('toggles Grid and List view and persists selection', (
      $,
      harness,
    ) async {
      await harness.pumpLoadedApp($);

      expect($('Code editing redefined.'), findsNothing);

      await $('List').tap();
      expect($('Code editing redefined.'), findsWidgets);
      expect(MyPrefs().prefs.getInt('viewType'), 1);

      await $('Grid').tap();
      expect($('Code editing redefined.'), findsNothing);
      expect(MyPrefs().prefs.getInt('viewType'), 0);
    });
  });
}
