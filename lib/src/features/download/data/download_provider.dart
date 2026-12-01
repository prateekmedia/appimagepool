import 'dart:io';

import 'package:appimagepool/src/utils/utils.dart';
import 'package:appimagepool/translations/translations.dart';
import 'package:desktop_notifications/desktop_notifications.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/legacy.dart';
import 'package:path/path.dart' as path;

import '../domain/query_app.dart';

final downloadPathProvider = NotifierProvider<DownloadPathNotifier, String>(
  DownloadPathNotifier.new,
);

class DownloadPathNotifier extends Notifier<String> {
  @override
  String build() {
    return MyPrefs().prefs.getString('path') ??
        '${path.join(Platform.environment['HOME']!, 'Applications')}/';
  }

  set update(String? value) {
    if (value != null) {
      state = value.endsWith('/') ? value : '$value/';
      MyPrefs().prefs.setString('path', state);
    }
  }
}

final downloadProvider = ChangeNotifierProvider<DownloadingStatusNotifier>((
  ref,
) {
  return DownloadingStatusNotifier(ref);
});

class DownloadingStatusNotifier extends ChangeNotifier {
  final Ref ref;
  DownloadingStatusNotifier(this.ref);

  void refresh() => notifyListeners();

  int downloadCount = 0;

  void increment() {
    downloadCount++;
    refresh();
  }

  void decrement() {
    downloadCount--;
    refresh();
  }

  List<QueryApp> downloadList = [];

  Future<void> addDownload({
    required String url,
    required String name,
    required BuildContext context,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final location = ref.watch(downloadPathProvider);
    if (!Directory(location).existsSync()) {
      try {
        Directory(location).createSync();
      } catch (e) {
        debugPrint('$e');
        return;
      }
    }
    increment();
    final CancelToken cancelToken = CancelToken();
    downloadList.insert(
      0,
      QueryApp(
        name: name,
        url: url,
        cancelToken: cancelToken,
        downloadLocation: location,
        actualBytes: 0,
        totalBytes: 0,
      ),
    );
    refresh();
    try {
      await ref
          .read(dioProvider)
          .download(
            url,
            location + name,
            onReceiveProgress: (recieved, total) {
              final idx = downloadList.indexWhere(
                (element) =>
                    (element.name == name) &&
                    (element.downloadLocation == location),
              );
              if (idx != -1) {
                downloadList[idx].actualBytes = recieved;
                downloadList[idx].totalBytes = total;
                refresh();
              }
            },
            cancelToken: cancelToken,
          );
    } on DioException catch (e) {
      if (e.type != DioExceptionType.cancel) {
        debugPrint('$e');
      }
    } finally {
      decrement();
      if (!cancelToken.isCancelled) {
        if (Platform.isLinux) {
          try {
            final client = NotificationsClient();
            await client.notify(
              l10n.downloadCompleted,
              body: '$name ${l10n.hasBeenDownloadedSuccessfully}',
              appName: 'AppImage Pool',
              appIcon: 'success',
            );
            await client.close();
          } catch (e) {
            debugPrint('$e');
          }
        }

        ProgramUtils.makeProgramExecutable(location: location, program: name);
      }
    }
  }
}
