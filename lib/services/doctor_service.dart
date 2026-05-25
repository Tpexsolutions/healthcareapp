/// lib\services\doctor_service.dart
///
/// Auto-generated documentation comments.
library doctor_service;

import 'dart:async';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:tpex_healthcare/core/constants/api_endpoints.dart';
import 'package:tpex_healthcare/data/datasources/remote/api_client.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entity.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

/// DoctorService.
class DoctorService {
  final ApiClient _apiClient = ApiClient();

  static final StreamController<void> _doctorStatusChangedController =
      StreamController<void>.broadcast();

  static Stream<void> get doctorStatusChanged =>
      _doctorStatusChangedController.stream;

  static void notifyDoctorStatusChanged() {
    _doctorStatusChangedController.add(null);
  }

  Future<Map<String, dynamic>> rateDoctor({
    required String doctorId,
    required int rating,
  }) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        throw Exception('Unauthorized. Please login again.');
      }

      final id = doctorId.trim();
      if (id.isEmpty) {
        throw Exception('Doctor id is required');
      }

      if (rating < 1 || rating > 5) {
        throw Exception('Rating must be between 1 and 5');
      }

      final response = await _apiClient.dio.post(
        ApiEndpoints.doctorRating(id),
        data: {'rating': rating},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return Map<String, dynamic>.from(response.data as Map);
      }

      throw Exception(response.data['message'] ?? 'Failed to submit rating');
    } on DioException catch (e) {
      String errorMessage = 'Failed to submit rating';
      if (e.response != null) {
        final data = e.response?.data;
        if (data is Map && data['message'] != null) {
          errorMessage = data['message'].toString();
        } else if (data is String && data.trim().isNotEmpty) {
          errorMessage = data.trim();
        } else {
          errorMessage = errorMessage;
        }
      } else if (e.message != null) {
        errorMessage = e.message!;
      }
      throw Exception(errorMessage);
    } catch (e) {
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  /// getDoctors.
  Future<List<DoctorEntity>> getDoctors() async {
    try {
      final response = await _apiClient.dio.get(ApiEndpoints.doctors);

      if (response.statusCode == 200 && response.data['success'] == true) {
        final rawDoctors = (response.data['doctors'] as List?) ?? const [];
        return rawDoctors.map((raw) {
          final m = (raw as Map).cast<String, dynamic>();

          int? parseRating(dynamic value) {
            if (value == null) return null;
            if (value is num) {
              final n = value.toInt();
              return (n >= 1 && n <= 5) ? n : null;
            }
            if (value is String) {
              final n = int.tryParse(value.trim());
              return (n != null && n >= 1 && n <= 5) ? n : null;
            }
            return null;
          }

          double? parseAvgRating(dynamic value) {
            if (value == null) return null;
            if (value is num) {
              final n = value.toDouble();
              if (n >= 0 && n <= 5) return n;
              return null;
            }
            if (value is String) {
              final n = double.tryParse(value.trim());
              if (n != null && n >= 0 && n <= 5) return n;
              return null;
            }
            return null;
          }

          int? parseCount(dynamic value) {
            if (value == null) return null;
            if (value is num) return value.toInt();
            if (value is String) return int.tryParse(value.trim());
            return null;
          }

          final name = (m['fullName'] as String?) ?? '';
          final specialtyRaw = (m['specialty'] as String?)?.trim() ?? '';
          final highestDegreeRaw = (m['highestDegree'] as String?)?.trim() ?? '';
          final specialty = specialtyRaw.isNotEmpty ? specialtyRaw : highestDegreeRaw;
          final instituteName = (m['instituteName'] as String?) ?? '';
          final city = (m['city'] as String?) ?? '';
          final state = (m['state'] as String?) ?? '';
          final location = [city, state].where((v) => v.trim().isNotEmpty).join(', ');

          /// DoctorEntity.
          return DoctorEntity(
            id: (m['id'] as String?) ?? '',
            name: name,
            specialty: specialty,
            photoUrl: (m['photoUrl'] as String?) ?? '',
            isAvailable: (m['isAvailable'] as bool?) ?? false,
            isOnline: (m['isOnline'] as bool?) ?? false,
            yearsOfExperience: ((m['yearsOfExperience'] as num?) ?? 0).toInt(),
            education: instituteName,
            location: location,
            consultationFee: ((m['consultationFee'] as num?) ?? 0).toInt(),
            adminRating: parseRating(m['adminRating']),
            averageRating: parseAvgRating(m['averageRating']),
            ratingCount: parseCount(m['ratingCount']),
          );
        }).toList(growable: false);
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to fetch doctors');
    } on DioException catch (e) {
      String errorMessage = 'Failed to fetch doctors';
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

  Future<DoctorEntity?> getDoctorById(String doctorId) async {
    final id = doctorId.trim();
    if (id.isEmpty) return null;
    final doctors = await getDoctors();
    for (final d in doctors) {
      if (d.id.trim() == id) return d;
    }
    return null;
  }

  Future<Map<String, dynamic>> updateMyConsultationFee({
    required int consultationFee,
  }) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.put(
        ApiEndpoints.doctorConsultationFee,
        data: {
          'consultationFee': consultationFee,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final out = Map<String, dynamic>.from(response.data as Map);
        _doctorStatusChangedController.add(null);
        return out;
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to update consultation fee');
    } on DioException catch (e) {
      String errorMessage = 'Failed to update consultation fee';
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

  /// updateMyOnlineStatus.
  Future<Map<String, dynamic>> updateMyOnlineStatus({
    required bool isOnline,
  }) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.put(
        ApiEndpoints.doctorOnlineStatus,
        data: {
          'isOnline': isOnline,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final out = Map<String, dynamic>.from(response.data as Map);
        _doctorStatusChangedController.add(null);
        return out;
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to update online status');
    } on DioException catch (e) {
      String errorMessage = 'Failed to update online status';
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

  /// registerDoctorMultipart.
  Future<Map<String, dynamic>> registerDoctorMultipart({
    required FormData formData,
  }) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.post(
        ApiEndpoints.doctorRegister,
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
          sendTimeout: const Duration(minutes: 2),
          receiveTimeout: const Duration(minutes: 2),
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return Map<String, dynamic>.from(response.data as Map);
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to register doctor');
    } on DioException catch (e) {
      String errorMessage = 'Failed to register doctor';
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

  /// registerDoctor.
  Future<Map<String, dynamic>> registerDoctor({
    required Map<String, dynamic> payload,
  }) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.post(
        ApiEndpoints.doctorRegister,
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
      throw Exception(response.data['message'] ?? 'Failed to register doctor');
    } on DioException catch (e) {
      String errorMessage = 'Failed to register doctor';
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

  /// getMyDoctorProfile.
  Future<Map<String, dynamic>> getMyDoctorProfile() async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.get(
        ApiEndpoints.doctorMe,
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
      throw Exception(response.data['message'] ?? 'Failed to fetch doctor profile');
    } on DioException catch (e) {
      String errorMessage = 'Failed to fetch doctor profile';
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

  /// updateMyDoctorProfile.
  Future<Map<String, dynamic>> updateMyDoctorProfile({
    required String fullName,
    required String phone,
    required String specialty,
    required String highestDegree,
    required String instituteName,
    required int yearOfPassing,
    required String clinicAddress,
    required String state,
    required String city,
    required String pinCode,
    required String aadharNumber,
    required String secondaryIdType,
    required String secondaryIdNumber,
    required String councilName,
    required String registrationNumber,
    required int registrationYear,
    required int totalExperience,
    required bool setTimeForAllDays,
    required bool sessionOneEnabled,
    required String? sessionOneFrom,
    required String? sessionOneTo,
    required bool sessionTwoEnabled,
    required String? sessionTwoFrom,
    required String? sessionTwoTo,
    required int appointmentDuration,
  }) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.put(
        ApiEndpoints.doctorMe,
        data: {
          'fullName': fullName,
          'phone': phone,
          'specialty': specialty,
          'highestDegree': highestDegree,
          'instituteName': instituteName,
          'yearOfPassing': yearOfPassing,
          'clinicAddress': clinicAddress,
          'state': state,
          'city': city,
          'pinCode': pinCode,
          'aadharNumber': aadharNumber,
          'secondaryIdType': secondaryIdType,
          'secondaryIdNumber': secondaryIdNumber,
          'councilName': councilName,
          'registrationNumber': registrationNumber,
          'registrationYear': registrationYear,
          'totalExperience': totalExperience,
          'setTimeForAllDays': setTimeForAllDays,
          'sessionOneEnabled': sessionOneEnabled,
          'sessionOneFrom': sessionOneFrom,
          'sessionOneTo': sessionOneTo,
          'sessionTwoEnabled': sessionTwoEnabled,
          'sessionTwoFrom': sessionTwoFrom,
          'sessionTwoTo': sessionTwoTo,
          'appointmentDuration': appointmentDuration,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final out = Map<String, dynamic>.from(response.data as Map);
        _doctorStatusChangedController.add(null);
        return out;
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to update doctor profile');
    } on DioException catch (e) {
      String errorMessage = 'Failed to update doctor profile';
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

  /// updateMyDoctorRegistrationCertificate.
  Future<Map<String, dynamic>> updateMyDoctorRegistrationCertificate({
    required List<int> bytes,
    required String fileName,
  }) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final formData = FormData.fromMap({
        'registrationCertificate': MultipartFile.fromBytes(
          bytes,
          filename: fileName,
          contentType: MediaType('application', 'pdf'),
        ),
      });

      final response = await _apiClient.dio.put(
        ApiEndpoints.doctorRegistrationCertificate,
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
          sendTimeout: const Duration(minutes: 2),
          receiveTimeout: const Duration(minutes: 2),
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return Map<String, dynamic>.from(response.data as Map);
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to update registration certificate');
    } on DioException catch (e) {
      String errorMessage = 'Failed to update registration certificate';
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

  /// updateMyDoctorIdentityDocuments.
  Future<Map<String, dynamic>> updateMyDoctorIdentityDocuments({
    List<int>? aadharFrontBytes,
    String? aadharFrontFileName,
    List<int>? aadharBackBytes,
    String? aadharBackFileName,
    List<int>? secondaryIdBytes,
    String? secondaryIdFileName,
  }) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final map = <String, dynamic>{};

      if (aadharFrontBytes != null && aadharFrontFileName != null) {
        map['aadharFront'] = MultipartFile.fromBytes(
          aadharFrontBytes,
          filename: aadharFrontFileName,
        );
      }
      if (aadharBackBytes != null && aadharBackFileName != null) {
        map['aadharBack'] = MultipartFile.fromBytes(
          aadharBackBytes,
          filename: aadharBackFileName,
        );
      }
      if (secondaryIdBytes != null && secondaryIdFileName != null) {
        map['secondaryId'] = MultipartFile.fromBytes(
          secondaryIdBytes,
          filename: secondaryIdFileName,
        );
      }

      if (map.isEmpty) {
        /// Exception.
        throw Exception('No documents selected');
      }

      final formData = FormData.fromMap(map);

      final response = await _apiClient.dio.put(
        ApiEndpoints.doctorIdentityDocs,
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
          sendTimeout: const Duration(minutes: 2),
          receiveTimeout: const Duration(minutes: 2),
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return Map<String, dynamic>.from(response.data as Map);
      }

      /// Exception.
      throw Exception(response.data['message'] ?? 'Failed to update identity documents');
    } on DioException catch (e) {
      String errorMessage = 'Failed to update identity documents';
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
