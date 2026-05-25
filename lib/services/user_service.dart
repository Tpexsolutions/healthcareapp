/// lib\services\user_service.dart
///
/// Auto-generated documentation comments.
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:tpex_healthcare/core/constants/api_endpoints.dart';
import 'package:tpex_healthcare/data/datasources/remote/api_client.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

/// UserService.
class UserService {
  final ApiClient _apiClient = ApiClient();

  /// _inferMediaType.
  MediaType _inferMediaType(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) return MediaType('image', 'png');
    if (lower.endsWith('.webp')) return MediaType('image', 'webp');
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return MediaType('image', 'jpeg');
    /// MediaType.
    return MediaType('application', 'octet-stream');
  }

  /// getMyUser.
  Future<Map<String, dynamic>> getMyUser() async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.get(
        '/users/me',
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
      throw Exception(response.data['message'] ?? 'Failed to fetch user');
    } on DioException catch (e) {
      String errorMessage = 'Failed to fetch user';
      if (e.response != null) {
        final data = e.response?.data;
        if (data is Map && data['message'] != null) {
          errorMessage = data['message'].toString();
        } else if (data is String && data.trim().isNotEmpty) {
          errorMessage = data.trim();
        } else if (e.response?.statusCode == 401) {
          errorMessage = 'Unauthorized. Please login again.';
        }
        if (e.response?.statusCode == 401) {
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

  /// updateMyProfilePhoto.
  Future<Map<String, dynamic>> updateMyProfilePhoto({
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
        'profilePhoto': MultipartFile.fromBytes(
          bytes,
          filename: fileName,
          contentType: _inferMediaType(fileName),
        ),
      });

      final response = await _apiClient.dio.put(
        '/users/me/profile-photo',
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
      throw Exception(response.data['message'] ?? 'Failed to upload profile photo');
    } on DioException catch (e) {
      String errorMessage = 'Failed to upload profile photo';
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

  /// downloadFileBytes.
  Future<Uint8List> downloadFileBytes(String fileId) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.get<List<int>>(
        ApiEndpoints.fileById(fileId),
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
          responseType: ResponseType.bytes,
        ),
      );

      final data = response.data;
      if (response.statusCode == 200 && data != null) {
        return Uint8List.fromList(data);
      }

      /// Exception.
      throw Exception('Failed to download file');
    } on DioException catch (e) {
      String errorMessage = 'Failed to download file';
      if (e.response != null) {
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
}
