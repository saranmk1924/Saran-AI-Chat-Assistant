import 'package:ai_chat_assistant/core/config/app_config.dart';
import 'package:ai_chat_assistant/core/network/streaming_adapter.dart';
import 'package:dio/dio.dart';

class ProxyClient {
  ProxyClient._();

  static Dio create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.proxyUrl,
        headers: {
          'Content-Type': 'application/json',
          'x-app-token': AppConfig.appToken,
        },
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );

    // On the web this streams through the Fetch API. On phones it is null,
    // and Dio's built-in adapter, which already streams, is kept.
    final adapter = createStreamingAdapter();
    if (adapter != null) dio.httpClientAdapter = adapter;

    return dio;
  }
}