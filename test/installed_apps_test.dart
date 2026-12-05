import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/test_app.dart';

void main() {
  group('Installed AppImages', () {
    appTest('shows empty state when download folder has no AppImages', (
      $,
      harness,
    ) async {
      await harness.pumpLoadedApp($);

      await $('Installed').tap();
      expect(
        $('No AppImage found in this release ${harness.downloadDir.path}/'),
        findsOneWidget,
      );
    });

    appTest('lists only AppImage files, opens, searches, and deletes them', (
      $,
      harness,
    ) async {
      await harness.setUp();

      final vlcFile = File('${harness.downloadDir.path}/VLC.AppImage')
        ..writeAsBytesSync(List.filled(2048, 65));
      final kritaFile = File('${harness.downloadDir.path}/Krita.AppImage')
        ..writeAsBytesSync(List.filled(4096, 66));
      File('${harness.downloadDir.path}/README.txt')
          .writeAsStringSync('ignore me');

      await harness.pumpLoadedApp($);

      await $('Installed').tap();

      expect($('VLC'), findsOneWidget);
      expect($('Krita'), findsOneWidget);
      expect($('README'), findsNothing);
      expect($('2.0 KB'), findsOneWidget);
      expect($('4.0 KB'), findsOneWidget);

      await $('VLC').tap();

      expect(harness.launchedPrograms, hasLength(1));
      expect(harness.launchedPrograms.first.program, 'VLC.AppImage');
      expect(harness.launchedPrograms.first.location, harness.downloadDir.path);

      await $(Icons.search).tap();
      await $(EditableText).enterText('kri');

      expect($('Krita'), findsOneWidget);
      expect($('VLC'), findsNothing);

      await $(LucideIcons.chevronLeft).tap();
      expect($('VLC'), findsOneWidget);
      expect($('Krita'), findsOneWidget);

      await $(ListTile).containing($('VLC')).$(LucideIcons.trash).tap();
      await harness.waitUntil($, () => $('VLC').evaluate().isEmpty);

      expect(vlcFile.existsSync(), isFalse);
      expect(kritaFile.existsSync(), isTrue);
      expect($('VLC'), findsNothing);
      expect($('Krita'), findsOneWidget);
    });
  });
}
