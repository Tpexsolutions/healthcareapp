/// lib\services\admin_service.dart
///
/// Auto-generated documentation comments.
library admin_service;

import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:tpex_healthcare/core/constants/api_endpoints.dart';
import 'package:tpex_healthcare/data/datasources/remote/api_client.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

/// AdminService.
class AdminService {
  // Thin API wrapper around admin-only backend endpoints.
  //
  // All requests require a valid access token in the Authorization header.
  // If the token is missing/expired, callers should redirect the user to login.
  final ApiClient _apiClient = ApiClient();

  bool _isTrustedUrl(String url) {
    final u = url.trim();
    if (u.isEmpty) return false;
    final uri = Uri.tryParse(u);
    if (uri == null) return false;
    if (!uri.isAbsolute) {
      // Allow relative paths returned by the backend (e.g. '/files/..' or 'uploads/..'),
      // but block scheme-relative URLs like '//evil.com/x'.
      return !u.startsWith('//');
    }
    final scheme = uri.scheme.toLowerCase();
    if (scheme != 'http' && scheme != 'https') return false;
    final base = Uri.parse(ApiEndpoints.baseUrl);
    return uri.host == base.host;
  }

  /// downloadBytes.
  Future<Uint8List> downloadBytes(String url) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      if (!_isTrustedUrl(url)) {
        /// Exception.
        throw Exception('Untrusted download URL');
      }

      // Used for downloading protected assets (e.g., profile photos, PDFs)
      // where `Image.network`/direct links won't work without auth headers.
      //
      // `url` is expected to be a fully qualified URL served by the backend.
      final response = await _apiClient.dio.get<List<int>>(
        url,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
          responseType: ResponseType.bytes,
        ),
      );

      final data = response.data;
      if ((response.statusCode == 200 || response.statusCode == 304) && data != null) {
        return Uint8List.fromList(data);
      }

      /// Exception.
      throw Exception('Failed to download file');
    } on DioException catch (e) {
      String errorMessage = 'Failed to download file';
      if (e.response != null) {
        // Backend usually returns `{ message: string }` on failures.
        final data = e.response?.data;
        if (data is Map && data['message'] != null) {
          errorMessage = data['message'].toString();
        } else if (data is String && data.trim().isNotEmpty) {
          errorMessage = data.trim();
        } else if (e.response?.statusCode == 401) {
          errorMessage = 'Unauthorized. Please login again.';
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

  /// setDoctorAdminRating.
  Future<Map<String, dynamic>> setDoctorAdminRating({
    required String doctorId,
    required int rating,
  }) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      if (rating < 0 || rating > 5) {
        /// Exception.
        throw Exception('Rating must be between 0 and 5');
      }

      final response = await _apiClient.dio.put(
        ApiEndpoints.adminDoctorRating(doctorId),
        data: {'rating': rating},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return (response.data as Map).cast<String, dynamic>();
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to set doctor rating');
    } on DioException catch (e) {
      String errorMessage = 'Failed to set doctor rating';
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

  /// listPendingDoctors.
  Future<List<Map<String, dynamic>>> listPendingDoctors() async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.get(
        ApiEndpoints.adminPendingDoctors,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final raw = (response.data['doctors'] as List?) ?? const [];
        return raw.map((e) => (e as Map).cast<String, dynamic>()).toList(growable: false);
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to fetch pending doctors');
    } on DioException catch (e) {
      String errorMessage = 'Failed to fetch pending doctors';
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

  /// listVerifiedDoctors.
  Future<List<Map<String, dynamic>>> listVerifiedDoctors() async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.get(
        ApiEndpoints.adminVerifiedDoctors,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final raw = (response.data['doctors'] as List?) ?? const [];
        return raw.map((e) => (e as Map).cast<String, dynamic>()).toList(growable: false);
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to fetch verified doctors');
    } on DioException catch (e) {
      String errorMessage = 'Failed to fetch verified doctors';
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

  /// registerDoctorByAdmin.
  Future<Map<String, dynamic>> registerDoctorByAdmin({
    required FormData formData,
  }) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.post(
        ApiEndpoints.adminRegisterDoctor,
        data: formData,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
          sendTimeout: const Duration(minutes: 2),
          receiveTimeout: const Duration(minutes: 2),
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return (response.data as Map).cast<String, dynamic>();
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to add doctor');
    } on DioException catch (e) {
      String errorMessage = 'Failed to add doctor';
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

  /// getDoctorForApproval.
  Future<Map<String, dynamic>> getDoctorForApproval(String doctorId) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.get(
        ApiEndpoints.adminDoctorDetails(doctorId),
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return (response.data as Map).cast<String, dynamic>();
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to fetch doctor details');
    } on DioException catch (e) {
      String errorMessage = 'Failed to fetch doctor details';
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

  /// approveDoctor.
  Future<Map<String, dynamic>> approveDoctor(String doctorId) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.put(
        ApiEndpoints.adminApproveDoctor(doctorId),
        data: const {},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return (response.data as Map).cast<String, dynamic>();
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to approve doctor');
    } on DioException catch (e) {
      String errorMessage = 'Failed to approve doctor';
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

  /// addAdmin.
  Future<Map<String, dynamic>> addAdmin(String email) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.post(
        ApiEndpoints.adminAddAdmin,
        data: {'email': email},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return (response.data as Map).cast<String, dynamic>();
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to add admin');
    } on DioException catch (e) {
      String errorMessage = 'Failed to add admin';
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

  /// listAppointmentDoctors.
  Future<List<Map<String, dynamic>>> listAppointmentDoctors() async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.get(
        ApiEndpoints.adminAppointmentDoctors,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final raw = (response.data['doctors'] as List?) ?? const [];
        return raw.map((e) => (e as Map).cast<String, dynamic>()).toList(growable: false);
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to fetch appointments');
    } on DioException catch (e) {
      String errorMessage = 'Failed to fetch appointments';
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

  /// getDoctorAppointments.
  Future<Map<String, dynamic>> getDoctorAppointments(String doctorId) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.get(
        ApiEndpoints.adminDoctorAppointments(doctorId),
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return (response.data as Map).cast<String, dynamic>();
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to fetch appointments');
    } on DioException catch (e) {
      String errorMessage = 'Failed to fetch appointments';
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

  /// listPatients.
  Future<List<Map<String, dynamic>>> listPatients() async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.get(
        ApiEndpoints.adminPatients,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final raw = (response.data['patients'] as List?) ?? const [];
        return raw.map((e) => (e as Map).cast<String, dynamic>()).toList(growable: false);
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to fetch patients');
    } on DioException catch (e) {
      String errorMessage = 'Failed to fetch patients';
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

  /// getPatientDetails.
  Future<Map<String, dynamic>> getPatientDetails(String patientId) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.get(
        ApiEndpoints.adminPatientDetails(patientId),
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return (response.data as Map).cast<String, dynamic>();
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to fetch patient details');
    } on DioException catch (e) {
      String errorMessage = 'Failed to fetch patient details';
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
