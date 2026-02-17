/// lib\services\appointment_service.dart
///
/// Auto-generated documentation comments.
import 'dart:async';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:tpex_healthcare/core/constants/api_endpoints.dart';
import 'package:tpex_healthcare/data/datasources/remote/api_client.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

/// AppointmentService.
class AppointmentService {
  final ApiClient _apiClient = ApiClient();

  static final StreamController<void> _appointmentsChangedController =
      StreamController<void>.broadcast();

  static Stream<void> get appointmentsChanged =>
      _appointmentsChangedController.stream;

  static void notifyAppointmentsChanged() {
    _appointmentsChangedController.add(null);
  }

  /// getAppointmentById.
  Future<Map<String, dynamic>> getAppointmentById({
    required String appointmentId,
  }) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.get(
        ApiEndpoints.appointmentById(appointmentId),
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return Map<String, dynamic>.from(response.data as Map);
      }

      throw Exception(response.data['message'] ?? 'Failed to load appointment');
    } on DioException catch (e) {
      String errorMessage = 'Failed to load appointment';
      if (e.response != null) {
        errorMessage = e.response?.data['message'] ?? errorMessage;
      } else if (e.message != null) {
        errorMessage = e.message!;
      }
      throw Exception(errorMessage);
    } catch (e) {
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  /// getAvailableSlots.
  Future<Map<String, dynamic>> getAvailableSlots({
    required String doctorId,
    required DateTime date,
  }) async {
    try {
      final dateKey = date.toIso8601String().substring(0, 10);

      final response = await _apiClient.dio.get(
        ApiEndpoints.appointmentAvailableSlots,
        queryParameters: {
          'doctorId': doctorId,
          'date': dateKey,
        },
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to load available slots');
    } on DioException catch (e) {
      String errorMessage = 'Failed to load available slots';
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

  /// bookAppointment.
  Future<Map<String, dynamic>> bookAppointment({
    required String doctorId,
    required DateTime dateTime,
    required String timeSlot,
    required int fee,
    String consultationType = 'in_clinic',
    String patientName = 'Self',
    String patientRelation = 'self',
    String? patientGender,
    int? patientAge,
    String? patientContactEmail,
    String? patientContactPhone,
    String? notes,
    String paymentStatus = 'pending',
    String? paymentMethod,
    String? transactionId,
  }) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.post(
        ApiEndpoints.appointments,
        data: {
          'doctorId': doctorId,
          'dateTime': dateTime.toIso8601String(),
          'timeSlot': timeSlot,
          'consultationType': consultationType,
          'patientName': patientName,
          'patientRelation': patientRelation,
          'patientGender': patientGender,
          'patientAge': patientAge,
          'patientContactEmail': patientContactEmail,
          'patientContactPhone': patientContactPhone,
          'notes': notes,
          'paymentStatus': paymentStatus,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 201 && response.data['success'] == true) {
        _appointmentsChangedController.add(null);
        return Map<String, dynamic>.from(response.data as Map);
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to book appointment');
    } on DioException catch (e) {
      String errorMessage = 'Failed to book appointment';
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

  /// getMyAppointments.
  Future<Map<String, dynamic>> getMyAppointments() async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.get(
        ApiEndpoints.myAppointments,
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
      throw Exception(response.data['message'] ?? 'Failed to load appointments');
    } on DioException catch (e) {
      String errorMessage = 'Failed to load appointments';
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

  /// getMyDoctorAppointments.
  Future<Map<String, dynamic>> getMyDoctorAppointments() async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.get(
        ApiEndpoints.myDoctorAppointments,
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
      throw Exception(response.data['message'] ?? 'Failed to load doctor appointments');
    } on DioException catch (e) {
      String errorMessage = 'Failed to load doctor appointments';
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

  /// getMyDoctorPatients.
  Future<Map<String, dynamic>> getMyDoctorPatients() async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.get(
        ApiEndpoints.myDoctorPatients,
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
      throw Exception(response.data['message'] ?? 'Failed to load doctor patients');
    } on DioException catch (e) {
      String errorMessage = 'Failed to load doctor patients';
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

  /// getMyDoctorPatientHistory.
  Future<Map<String, dynamic>> getMyDoctorPatientHistory({required String patientId}) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.get(
        ApiEndpoints.myDoctorPatientHistory(patientId),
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
      throw Exception(response.data['message'] ?? 'Failed to load patient history');
    } on DioException catch (e) {
      String errorMessage = 'Failed to load patient history';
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

  /// getMyDoctorPatientProfilePhotoBytes.
  ///
  /// Downloads the patient's profile photo as bytes using the doctor's auth token.
  /// Returns null when the photo is missing (404).
  Future<Uint8List?> getMyDoctorPatientProfilePhotoBytes({required String patientId}) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.get<List<int>>(
        ApiEndpoints.myDoctorPatientProfilePhoto(patientId),
        options: Options(
          responseType: ResponseType.bytes,
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        return Uint8List.fromList(response.data!);
      }

      return null;
    } on DioException catch (e) {
      // If photo doesn't exist, treat as no avatar.
      if (e.response?.statusCode == 404) return null;
      String errorMessage = 'Failed to load profile photo';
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

  /// cancelAppointment.
  Future<void> cancelAppointment({
    required String appointmentId,
    String? reason,
  }) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.put(
        ApiEndpoints.cancelAppointment(appointmentId),
        data: {
          'reason': reason,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        _appointmentsChangedController.add(null);
        return;
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to cancel appointment');
    } on DioException catch (e) {
      String errorMessage = 'Failed to cancel appointment';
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

  /// rescheduleAppointment.
  Future<void> rescheduleAppointment({
    required String appointmentId,
    required DateTime dateTime,
    required String timeSlot,
  }) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.put(
        ApiEndpoints.rescheduleAppointment(appointmentId),
        data: {
          'dateTime': dateTime.toIso8601String(),
          'timeSlot': timeSlot,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        _appointmentsChangedController.add(null);
        return;
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to reschedule appointment');
    } on DioException catch (e) {
      String errorMessage = 'Failed to reschedule appointment';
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
