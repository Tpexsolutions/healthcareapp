import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:tpex_healthcare/core/constants/api_endpoints.dart';
import 'package:tpex_healthcare/data/datasources/remote/api_client.dart';
import 'package:tpex_healthcare/services/storage_service.dart';
import 'dart:typed_data';

class ChatService {
  final ApiClient _apiClient = ApiClient();

  MediaType _inferMediaType(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) return MediaType('image', 'png');
    if (lower.endsWith('.webp')) return MediaType('image', 'webp');
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return MediaType('image', 'jpeg');
    return MediaType('application', 'octet-stream');
  }

  Future<Uint8List?> downloadPhotoBytes(String photoUrl) async {
    try {
      final url = photoUrl.trim();
      if (url.isEmpty) return null;

      final token = await StorageService.getAuthToken();

      final response = await _apiClient.dio.get<List<int>>(
        url,
        options: Options(
          headers: {
            if (token != null && token.trim().isNotEmpty) 'Authorization': 'Bearer $token',
          },
          responseType: ResponseType.bytes,
        ),
      );

      final data = response.data;
      if (response.statusCode == 200 && data != null) {
        return Uint8List.fromList(data);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>> getMyConversations() async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.get(
        ApiEndpoints.chatsMe,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return Map<String, dynamic>.from(response.data as Map);
      }

      throw Exception(response.data['message'] ?? 'Failed to load chats');
    } on DioException catch (e) {
      String errorMessage = 'Failed to load chats';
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

  Future<Map<String, dynamic>> createOrGetConversation({
    String? doctorId,
    String? patientId,
  }) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.post(
        ApiEndpoints.chatsConversation,
        data: {
          if (doctorId != null) 'doctorId': doctorId,
          if (patientId != null) 'patientId': patientId,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return Map<String, dynamic>.from(response.data as Map);
      }

      throw Exception(response.data['message'] ?? 'Failed to open chat');
    } on DioException catch (e) {
      String errorMessage = 'Failed to open chat';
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

  Future<Map<String, dynamic>> getMessages({
    required String conversationId,
    int limit = 50,
    String? before,
  }) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.get(
        ApiEndpoints.chatMessages(conversationId),
        queryParameters: {
          'limit': limit,
          if (before != null && before.trim().isNotEmpty) 'before': before.trim(),
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return Map<String, dynamic>.from(response.data as Map);
      }

      throw Exception(response.data['message'] ?? 'Failed to load messages');
    } on DioException catch (e) {
      String errorMessage = 'Failed to load messages';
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

  Future<Map<String, dynamic>> sendMessage({
    required String conversationId,
    required String text,
    String? clientMessageId,
  }) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        throw Exception('Unauthorized. Please login again.');
      }

      final response = await _apiClient.dio.post(
        ApiEndpoints.chatMessages(conversationId),
        data: {
          'text': text,
          if (clientMessageId != null && clientMessageId.trim().isNotEmpty)
            'clientMessageId': clientMessageId.trim(),
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 201 && response.data['success'] == true) {
        return Map<String, dynamic>.from(response.data as Map);
      }

      throw Exception(response.data['message'] ?? 'Failed to send message');
    } on DioException catch (e) {
      String errorMessage = 'Failed to send message';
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

  Future<Map<String, dynamic>> sendPhotoMessage({
    required String conversationId,
    required Uint8List bytes,
    required String fileName,
    required String clientMessageId,
    String? text,
  }) async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) {
        throw Exception('Unauthorized. Please login again.');
      }

      final formData = FormData.fromMap({
        if (text != null && text.trim().isNotEmpty) 'text': text.trim(),
        'clientMessageId': clientMessageId,
        'photo': MultipartFile.fromBytes(
          bytes,
          filename: fileName,
          contentType: _inferMediaType(fileName),
        ),
      });

      final response = await _apiClient.dio.post(
        ApiEndpoints.chatMessages(conversationId),
        data: formData,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
          sendTimeout: const Duration(minutes: 2),
          receiveTimeout: const Duration(minutes: 2),
        ),
      );

      if (response.statusCode == 201 && response.data['success'] == true) {
        return Map<String, dynamic>.from(response.data as Map);
      }

      throw Exception(response.data['message'] ?? 'Failed to send photo');
    } on DioException catch (e) {
      String errorMessage = 'Failed to send photo';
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
}
