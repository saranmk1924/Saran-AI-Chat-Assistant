import 'package:dio/dio.dart';

/// On phones and desktop, Dio's built-in adapter already streams.
HttpClientAdapter? createStreamingAdapter() => null;