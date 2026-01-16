/// lib\services\auth_service.dart
///
/// Auto-generated documentation comments.
import 'package:dio/dio.dart';
import 'package:tpex_healthcare/data/datasources/remote/api_client.dart';
import 'package:tpex_healthcare/core/constants/api_endpoints.dart';

// AuthService handles the OTP login flow.
//
// 1) sendOtp(email): asks the backend to send an OTP to the email.
// 2) verifyOtp(email, otp): verifies the OTP and returns a login token.
//
// If a token is received, it is set on ApiClient so future API requests
// automatically include Authorization: Bearer <token>.
class AuthService {
  final ApiClient _apiClient = ApiClient();

  /// Send OTP to user's email
  Future<Map<String, dynamic>> sendOtp(String email) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.login,
        data: {'email': email},
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'OTP sent successfully',
          'email': response.data['email'] ?? email,
        };
      }
      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to send OTP');
    } on DioException catch (e) {
      String errorMessage = 'Failed to send OTP';
      if (e.response != null) {
        errorMessage = e.response?.data['message'] ?? errorMessage;
      } else if (e.message != null) {
        errorMessage = e.message!;
      }
      /// Exception.
      throw Exception(errorMessage);
    } catch (e) {
      /// Exception.
      throw Exception('Network error: ${e.toString()}');
    }
  }

  /// Verify OTP and get access token
  Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.verifyOtp,
        data: {
          'email': email,
          'otp': otp,
        },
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
      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to verify OTP');
    } on DioException catch (e) {
      String errorMessage = 'Invalid OTP';
      if (e.response != null) {
        errorMessage = e.response?.data['message'] ?? errorMessage;
      } else if (e.message != null) {
        errorMessage = e.message!;
      }
      /// Exception.
      throw Exception(errorMessage);
    } catch (e) {
      /// Exception.
      throw Exception('Network error: ${e.toString()}');
    }
  }
}
