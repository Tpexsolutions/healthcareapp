/// lib\services\file_download_service_io.dart
///
/// Auto-generated documentation comments.
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:open_filex/open_filex.dart';
import 'package:tpex_healthcare/core/constants/api_endpoints.dart';
import 'package:tpex_healthcare/data/datasources/remote/api_client.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

/// FileDownloadService.
class FileDownloadService {
  final ApiClient _apiClient = ApiClient();

  /// _sanitizeFileName.
  String _sanitizeFileName(String fileName) {
    final name = fileName.trim().isEmpty ? 'document' : fileName.trim();
    return name.replaceAll(RegExp(r'[\\/\n\r\t]'), '_');
  }

  /// downloadFileToTemp.
  Future<File> downloadFileToTemp({
    required String fileId,
    required String fileName,
  }) async {
    final token = await StorageService.getAuthToken();
    if (token == null || token.trim().isEmpty) {
      /// Exception.
      throw Exception('Unauthorized. Please login again.');
    }

    final tempDir = Directory.systemTemp;
    final safeName = _sanitizeFileName(fileName);
    final filePath = '${tempDir.path}${Platform.pathSeparator}$safeName';

    final response = await _apiClient.dio.get<List<int>>(
      ApiEndpoints.fileById(fileId),
      options: Options(
        headers: {'Authorization': 'Bearer $token'},
        responseType: ResponseType.bytes,
      ),
    );

    if (response.statusCode != 200 || response.data == null) {
      /// Exception.
      throw Exception('Failed to download file');
    }

    final file = File(filePath);
    await file.writeAsBytes(response.data!, flush: true);
    return file;
  }

  /// download.
  Future<void> download({
    required String fileId,
    required String fileName,
  }) async {
    /// downloadFileToTemp.
    await downloadFileToTemp(fileId: fileId, fileName: fileName);
  }

  /// downloadAndOpen.
  Future<void> downloadAndOpen({
    required String fileId,
    required String fileName,
  }) async {
    final file = await downloadFileToTemp(fileId: fileId, fileName: fileName);
    await OpenFilex.open(file.path);
  }
}
