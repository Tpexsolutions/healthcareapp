/// lib\services\auth_service.dart
///
/// Auto-generated documentation comments.
import 'package:dio/dio.dart';
import 'package:tpex_healthcare/data/datasources/remote/api_client.dart';
import 'package:tpex_healthcare/core/constants/api_endpoints.dart';

// AuthService handles the direct login flow (OTP REMOVED).
//
// directLogin(email): directly authenticates the user with just email.
//
// If a token is received, it is set on ApiClient so future API requests
// automatically include Authorization: Bearer <token>.
class AuthService {
  final ApiClient _apiClient = ApiClient();

  // OTP REMOVED: Send OTP to user's email
  // Kept as a stub so legacy OTP screens can still compile.
  Future<Map<String, dynamic>> sendOtp(String email) async {
    return {
      'success': false,
      'message': 'OTP is temporarily disabled. Please use direct login.',
      'retryAfterSeconds': 0,
      'email': email,
    };
  }

  // OTP REMOVED: Verify OTP and get access token
  // Kept for backwards-compatibility; routes to direct login.
  Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    return directLogin(email);
  }

  /// Direct login with email (OTP REMOVED)
  Future<Map<String, dynamic>> directLogin(String email) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.login,
        data: {'email': email},
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data;
        final token = data['accessToken'];
        if (token != null) {
          _apiClient.setAuthToken(token);
        }
        return {
          'success': true,
          'accessToken': token,
          'user': data['user'],
          'isRegistered': data['isRegistered'],
          'role': data['role'],
        };
      }
      throw Exception(response.data['message'] ?? 'Login failed');
    } on DioException catch (e) {
      String errorMessage = 'Login failed';
      if (e.response != null) {
        errorMessage = e.response?.data['message'] ?? errorMessage;
      } else if (e.message != null) {
        errorMessage = e.message!;
      }
      throw Exception(errorMessage);
    } catch (e) {
      throw Exception('Network error: ${e.toString()}');
    }
  }
}
