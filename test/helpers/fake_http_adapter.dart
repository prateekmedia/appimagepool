import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'catalog_fixtures.dart';

class FakeHttpAdapter implements HttpClientAdapter {
  bool failCatalogFetch = false;
  Completer<void>? pauseDownloadUntil;
  final Uint8List appImageBytes = Uint8List.fromList(
    utf8.encode('#!/bin/sh\necho "fake appimage"\n'),
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final url = options.uri.toString();

    if (url.contains('appimage.github.io/feed.json') ||
        url.contains('gist.githubusercontent.com')) {
      if (failCatalogFetch) {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          message: 'Simulated offline error',
        );
      }

      final isFeed = url.contains('feed.json');
      return ResponseBody.fromString(
        isFeed ? jsonEncode(catalogFeedJson) : featuredAppsJson,
        200,
        headers: {
          Headers.contentTypeHeader: [
            isFeed ? Headers.jsonContentType : 'text/plain',
          ],
        },
      );
    }

    if (url == 'https://api.github.com/repos/videolan/vlc/releases') {
      return ResponseBody.fromString(
        jsonEncode(vlcReleasesJson),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }

    if (url.toLowerCase().endsWith('.appimage')) {
      return _streamAppImage(cancelFuture);
    }

    throw DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response(requestOptions: options, statusCode: 404),
      message: 'Unmocked URL: $url',
    );
  }

  ResponseBody _streamAppImage(Future<void>? cancelFuture) {
    final mid = appImageBytes.length ~/ 2;
    final controller = StreamController<Uint8List>();
    var cancelled = false;

    cancelFuture?.then((_) {
      cancelled = true;
      if (!controller.isClosed) controller.close();
    });

    Future<void>(() async {
      if (cancelled) return;
      controller.add(Uint8List.sublistView(appImageBytes, 0, mid));

      await pauseDownloadUntil?.future;

      if (cancelled) return;
      controller.add(Uint8List.sublistView(appImageBytes, mid));
      await controller.close();
    });

    return ResponseBody(
      controller.stream,
      200,
      headers: {
        Headers.contentLengthHeader: ['${appImageBytes.length}'],
        Headers.contentTypeHeader: ['application/octet-stream'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
