/// lib\services\file_download_service_io.dart
///
/// Auto-generated documentation comments.
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_saver/file_saver.dart';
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

  MimeType _mimeTypeFromExtension(String ext) {
    final e = ext.trim().toLowerCase();
    switch (e) {
      case 'pdf':
        return MimeType.pdf;
      case 'png':
        return MimeType.png;
      case 'jpg':
      case 'jpeg':
        return MimeType.jpeg;
      default:
        return MimeType.other;
    }
  }

  Future<Uint8List> _downloadBytes({
    required String fileId,
  }) async {
    final token = await StorageService.getAuthToken();
    if (token == null || token.trim().isEmpty) {
      /// Exception.
      throw Exception('Unauthorized. Please login again.');
    }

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

    return Uint8List.fromList(response.data!);
  }

  /// downloadFileToTemp.
  Future<File> downloadFileToTemp({
    required String fileId,
    required String fileName,
  }) async {
    final tempDir = Directory.systemTemp;
    final safeName = _sanitizeFileName(fileName);
    final filePath = '${tempDir.path}${Platform.pathSeparator}$safeName';

    final bytes = await _downloadBytes(fileId: fileId);

    final file = File(filePath);
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  /// download.
  Future<String?> download({
    required String fileId,
    required String fileName,
  }) async {
    final safeName = _sanitizeFileName(fileName);
    final bytes = await _downloadBytes(fileId: fileId);

    final dotIndex = safeName.lastIndexOf('.');
    String baseName = safeName;
    String extension = '';
    if (dotIndex > 0 && dotIndex < safeName.length - 1) {
      baseName = safeName.substring(0, dotIndex);
      extension = safeName.substring(dotIndex + 1);
    }
    if (extension.trim().isEmpty) {
      extension = 'bin';
    }

    final savedPath = await FileSaver.instance.saveAs(
      name: baseName,
      bytes: bytes,
      fileExtension: extension,
      mimeType: _mimeTypeFromExtension(extension),
    );
    return savedPath;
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
