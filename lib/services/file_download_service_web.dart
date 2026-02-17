/// lib\services\file_download_service_web.dart
///
/// Auto-generated documentation comments.
import 'dart:typed_data';
import 'dart:html' as html;

import 'package:dio/dio.dart';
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

  /// download.
  Future<String?> download({
    required String fileId,
    required String fileName,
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

    final safeName = _sanitizeFileName(fileName);
    final bytes = Uint8List.fromList(response.data!);
    final blob = html.Blob([bytes]);
    final url = html.Url.createObjectUrlFromBlob(blob);

    try {
      final anchor = html.AnchorElement(href: url)
        ..download = safeName
        ..style.display = 'none';
      html.document.body?.children.add(anchor);
      anchor.click();
      anchor.remove();
    } finally {
      html.Url.revokeObjectUrl(url);
    }

    return safeName;
  }

  /// downloadAndOpen.
  Future<void> downloadAndOpen({
    required String fileId,
    required String fileName,
  }) async {
    /// download.
    await download(fileId: fileId, fileName: fileName);
  }
}
