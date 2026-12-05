import 'dart:async';
import 'dart:io';

import 'package:appimagepool/src/features/app_info/presentation/app_info.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol_finders/patrol_finders.dart';

import 'helpers/test_app.dart';

void main() {
  group('AppInfo and downloads', () {
    appTest(
      'renders fallback text when metadata and download URL are missing',
      ($, harness) async {
        await harness.pumpLoadedApp($);

        await _openAppInfoFromSearch($, 'Mystery', 'Mystery Tool');

        expect($('Mystery Tool'), findsWidgets);
        expect($('No description found'), findsOneWidget);
        expect($('N.A.'), findsWidgets);
        expect($('Download'), findsNothing);
      },
    );

    appTest(
      'lists only AppImage release assets and updates when switching versions',
      ($, harness) async {
        await harness.pumpLoadedApp($);

        await _openAppInfoFromSearch($, 'VLC', 'VLC Media Player');

        expect($('AudioVideo, Video'), findsOneWidget);
        expect($('GPL-2.0'), findsOneWidget);

        await $('Download').tap();
        await $(Dialog).waitUntilVisible();

        expect($('v3.0.21'), findsOneWidget);
        expect($('VLC-3.0.21-x86_64.AppImage'), findsOneWidget);
        expect($('VLC-3.0.21-arm64.AppImage'), findsOneWidget);
        expect($('VLC-3.0.21-source.tar.gz'), findsNothing);

        final dialogDownloadButton = $(Dialog).$('Download');
        expect(dialogDownloadButton, findsNothing);

        await $('VLC-3.0.21-x86_64.AppImage').tap();
        expect(dialogDownloadButton, findsOneWidget);

        await $('v3.0.21').tap();
        await $('v3.0.20').last.tap();

        expect($('No AppImage found in this release'), findsOneWidget);
        expect(dialogDownloadButton, findsNothing);
      },
    );

    appTest(
      'downloads an AppImage, opens it, searches it, and deletes it from Downloads',
      ($, harness) async {
        await harness.pumpLoadedApp($);

        await _openAppInfoFromSearch($, 'VLC', 'VLC Media Player');

        await $('Download').tap();
        await $(Dialog).waitUntilVisible();

        await $('VLC-3.0.21-x86_64.AppImage').tap();
        await $(Dialog).$('Download').tap();

        await $(AppInfo).$(LucideIcons.chevronLeft).tap();
        await $(LucideIcons.chevronLeft).tap();

        await $('Downloads').tap();
        await harness.waitUntilAppears($, $('Download completed'));

        final downloadedFile = File(
          '${harness.downloadDir.path}/VLC-3.0.21-x86_64.AppImage',
        );
        expect(downloadedFile.existsSync(), isTrue);
        expect(
          downloadedFile.lengthSync(),
          harness.httpAdapter.appImageBytes.length,
        );

        await $('VLC-3.0.21-x86_64.AppImage').tap();

        expect(harness.launchedPrograms, hasLength(1));
        expect(
          harness.launchedPrograms.first.program,
          'VLC-3.0.21-x86_64.AppImage',
        );
        expect(
          harness.launchedPrograms.first.location,
          '${harness.downloadDir.path}/',
        );

        await $(Icons.search).tap();
        await $(EditableText).enterText('VLC');
        expect($('VLC-3.0.21-x86_64.AppImage'), findsOneWidget);

        await $(LucideIcons.chevronLeft).tap();

        await $(LucideIcons.trash).tap();

        expect(downloadedFile.existsSync(), isFalse);
        expect($('VLC-3.0.21-x86_64.AppImage'), findsNothing);
        expect($('No Downloads found'), findsOneWidget);
      },
    );

    appTest('cancels an in-progress download without error', (
      $,
      harness,
    ) async {
      await harness.setUp();
      final resumeDownload = Completer<void>();
      harness.httpAdapter.pauseDownloadUntil = resumeDownload;

      await harness.pumpLoadedApp($);

      await _openAppInfoFromSearch($, 'VLC', 'VLC Media Player');

      await $('Download').tap();
      await $(Dialog).waitUntilVisible();

      await $('VLC-3.0.21-x86_64.AppImage').tap();
      await $(Dialog).$('Download').tap();

      await $(AppInfo).$(LucideIcons.chevronLeft).tap();
      await $(LucideIcons.chevronLeft).tap();

      await harness.waitUntilAppears($, $('1'));

      await $('Downloads').tap();
      await $('VLC-3.0.21-x86_64.AppImage').waitUntilVisible();

      await $(LucideIcons.x).tap();
      await harness.waitUntilAppears($, $('Cancelled'));

      if (!resumeDownload.isCompleted) resumeDownload.complete();
    });
  });
}

Future<void> _openAppInfoFromSearch(
  PatrolTester $,
  String query,
  String displayName,
) async {
  await $(Icons.search).tap();
  await $(EditableText).enterText(query);
  await $(displayName).last.tap();
  await $(AppInfo).waitUntilVisible();
}
