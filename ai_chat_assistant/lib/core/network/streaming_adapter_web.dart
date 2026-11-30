import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fetch_client/fetch_client.dart';
import 'package:http/http.dart' as http;

/// Web only. Dio's default web adapter (XHR) returns the whole body at the
/// end. This one uses the browser's Fetch API, so the answer arrives
/// piece by piece.
HttpClientAdapter? createStreamingAdapter() => FetchStreamAdapter();

class FetchStreamAdapter implements HttpClientAdapter {
  final FetchClient _client = FetchClient(mode: RequestMode.cors);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    // "Stop" in this app cancels the stream subscription in the bloc,
    // so cancelFuture is not needed here.
    final request = http.Request(options.method, options.uri)
      ..persistentConnection = false;

    options.headers.forEach((name, value) {
      // The browser sets Content-Length itself and refuses ours.
      if (name.toLowerCase() == 'content-length') return;
      request.headers[name] = '$value';
    });

    if (requestStream != null) {
      final body = BytesBuilder(copy: false);
      await for (final chunk in requestStream) {
        body.add(chunk);
      }
      request.bodyBytes = body.takeBytes();
    }

    // Time allowed until the first bytes of the response arrive.
    final timeout = options.receiveTimeout ?? const Duration(seconds: 60);

    final http.StreamedResponse response;
    try {
      response = await _client.send(request).timeout(timeout);
    } on TimeoutException {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.receiveTimeout,
        error: 'No response within ${timeout.inSeconds}s',
      );
    } catch (e) {
      // Offline, blocked by CORS, DNS failure and so on.
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        error: e,
      );
    }

    return ResponseBody(
      response.stream.map(
        (chunk) => chunk is Uint8List ? chunk : Uint8List.fromList(chunk),
      ),
      response.statusCode,
      statusMessage: response.reasonPhrase,
      headers: {
        for (final entry in response.headers.entries) entry.key: [entry.value],
      },
    );
  }

  @override
  void close({bool force = false}) => _client.close();
}