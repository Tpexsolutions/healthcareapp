/// lib\services\patient_service.dart
///
/// Auto-generated documentation comments.
import 'package:dio/dio.dart';
import 'package:tpex_healthcare/core/constants/api_endpoints.dart';
import 'package:tpex_healthcare/data/datasources/remote/api_client.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

/// PatientService.
class PatientService {
  final ApiClient _apiClient = ApiClient();

  /// registerPatient.
  Future<Map<String, dynamic>> registerPatient({
    required String fullName,
    required String phone,
    required String email,
    required String gender,
    required DateTime dob,
    required String currentLocation,
  }) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.post(
        ApiEndpoints.patientRegister,
        data: {
          'fullName': fullName,
          'phone': phone,
          'email': email,
          'gender': gender,
          'dob': dob.toIso8601String(),
          'currentLocation': currentLocation,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return Map<String, dynamic>.from(response.data as Map);
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to register patient');
    } on DioException catch (e) {
      String errorMessage = 'Failed to register patient';
      if (e.response != null) {
        errorMessage = e.response?.data['message'] ?? errorMessage;
      } else if (e.message != null) {
        errorMessage = e.message!;
      }
      /// Exception.
      throw Exception(errorMessage);
    } catch (e) {
      /// Exception.
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  /// getMyPatientProfile.
  Future<Map<String, dynamic>> getMyPatientProfile() async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.get(
        ApiEndpoints.patientMe,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return Map<String, dynamic>.from(response.data as Map);
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to fetch patient profile');
    } on DioException catch (e) {
      String errorMessage = 'Failed to fetch patient profile';
      if (e.response != null) {
        errorMessage = e.response?.data['message'] ?? errorMessage;
        if (e.response?.statusCode == 401) {
          errorMessage = 'Unauthorized. Please login again.';
          try {
            await StorageService.logout();
          } catch (_) {
            // Ignore.
          }
        }
      } else if (e.message != null) {
        errorMessage = e.message!;
      }
      /// Exception.
      throw Exception(errorMessage);
    } catch (e) {
      /// Exception.
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  /// updateMyPatientProfile.
  Future<Map<String, dynamic>> updateMyPatientProfile({
    required String fullName,
    required String phone,
    required String gender,
    required DateTime dob,
    String? currentLocation,
  }) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final payload = <String, dynamic>{
        'fullName': fullName,
        'phone': phone,
        'gender': gender,
        'dob': dob.toIso8601String(),
      };
      if (currentLocation != null) {
        payload['currentLocation'] = currentLocation;
      }

      final response = await _apiClient.dio.put(
        ApiEndpoints.patientMe,
        data: payload,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return Map<String, dynamic>.from(response.data as Map);
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to update patient profile');
    } on DioException catch (e) {
      String errorMessage = 'Failed to update patient profile';
      if (e.response != null) {
        errorMessage = e.response?.data['message'] ?? errorMessage;
      } else if (e.message != null) {
        errorMessage = e.message!;
      }
      /// Exception.
      throw Exception(errorMessage);
    } catch (e) {
      /// Exception.
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }
}
