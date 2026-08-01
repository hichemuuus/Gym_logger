import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'constants.dart';

/// Singleton Dio HTTP client configured for the FORGE backend.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: ForgeConstants.apiBaseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 60), // AI calls can be slow
    headers: {'Content-Type': 'application/json'},
  ));

  if (kDebugMode) {
    dio.interceptors.add(LogInterceptor(
      requestBody: false,
      responseBody: false,
      error: true,
    ));
  }

  return dio;
});

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Generic JSON fetch helper with error wrapping.
Future<T> fetchJson<T>(
  Dio dio, {
  required String path,
  Map<String, dynamic>? query,
  Object? body,
  String method = 'GET',
  T Function(dynamic)? parser,
}) async {
  try {
    final response = await dio.request<dynamic>(
      path,
      queryParameters: query,
      data: body,
      options: Options(method: method),
    );
    if (parser != null) return parser(response.data);
    return response.data as T;
  } on DioException catch (e) {
    final msg = e.response?.data?['error'] ?? e.message ?? 'Network error';
    throw ForgeApiException(msg.toString());
  }
}

class ForgeApiException implements Exception {
  final String message;
  ForgeApiException(this.message);
  @override
  String toString() => message;
}
