/// lib\data\datasources\remote\api_client.dart
///
/// Auto-generated documentation comments.
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:tpex_healthcare/core/constants/api_endpoints.dart';

// ApiClient is a small wrapper around Dio (HTTP client).
//
// It centralizes:
// - baseUrl (from ApiEndpoints)
// - timeouts and default headers
// - attaching/removing the Authorization token
class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  late Dio _dio;

  /// ApiClient.
  factory ApiClient() {
    return _instance;
  }

  ApiClient._internal() {
    // Configure Dio once when the singleton is created.
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(minutes: 2),
        receiveTimeout: const Duration(seconds: 30),
        contentType: Headers.jsonContentType,
        headers: {
          'Accept': 'application/json',
        },
      ),
    );

    // Logs network responses to help during development.
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: false,
          requestHeader: false,
          responseBody: false,
          responseHeader: false,
          error: true,
        ),
      );
    }
  }

  Dio get dio => _dio;

  // Update base URL (useful for switching between dev/prod)
  void updateBaseUrl(String baseUrl) {
    _dio.options.baseUrl = baseUrl;
  }

  // Add authorization token to headers
  void setAuthToken(String token) {
    // Adds Authorization header for all future requests.
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  // Remove authorization token
  void removeAuthToken() {
    // Removes Authorization header.
    _dio.options.headers.remove('Authorization');
  }
}
