import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class StorageService {
  final String apiUrl;
  final String apiKey;

  StorageService({
    required this.apiUrl,
    required this.apiKey,
  });

  /// 파일을 S3에 업로드하고 URL을 반환합니다
  Future<String?> uploadFile({
    required File file,
    required String fileName,
    String contentType = 'image/jpeg',
  }) async {
    try {
      final bytes = await file.readAsBytes();
      final base64Data = base64Encode(bytes);

      // 백엔드 API를 통해 S3에 업로드
      final response = await http.post(
        Uri.parse('$apiUrl/api/trpc/photo.uploadImage'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'fileName': fileName,
          'imageData': base64Data,
          'contentType': contentType,
        }),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Upload timeout');
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['result'] != null && responseData['result']['url'] != null) {
          return responseData['result']['url'];
        }
      } else {
        debugPrint('Upload failed: ${response.statusCode} - ${response.body}');
      }

      return null;
    } catch (e) {
      debugPrint('Error uploading file: $e');
      return null;
    }
  }

  /// 여러 파일을 병렬로 업로드합니다
  Future<List<String>> uploadMultipleFiles({
    required List<File> files,
    required List<String> fileNames,
    String contentType = 'image/jpeg',
  }) async {
    try {
      if (files.length != fileNames.length) {
        throw Exception('Files and fileNames length mismatch');
      }

      final uploadTasks = <Future<String?>>[
        for (int i = 0; i < files.length; i++)
          uploadFile(
            file: files[i],
            fileName: fileNames[i],
            contentType: contentType,
          ),
      ];

      final results = await Future.wait(uploadTasks);
      return results.whereType<String>().toList();
    } catch (e) {
      debugPrint('Error uploading multiple files: $e');
      return [];
    }
  }

  /// 파일을 삭제합니다
  Future<bool> deleteFile({required String fileUrl}) async {
    try {
      final response = await http.post(
        Uri.parse('$apiUrl/api/trpc/photo.deleteImage'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'url': fileUrl,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error deleting file: $e');
      return false;
    }
  }
}
