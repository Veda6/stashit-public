import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mime/mime.dart';
import 'package:saveitai/models/media_content.dart';
import 'package:saveitai/services/gemini/temp_file_manager.dart';

import '../../models/content-processing-request.dart';
import '../api_service.dart';
import 'gemini_constants.dart';

class GeminiInputHandler {
  final Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  GeminiInputHandler() : _dio = Dio();
  final ApiService _apiService = ApiService();

  bool isSupportedMimeType(String? mimeType) {
    if (mimeType == null) return false;
    return supportedMimeTypes.any((type) {
      if (mimeType == type) {
        return true;
      }
      final category = type.split('/')[0];
      return mimeType.startsWith('$category/');
    });
  }

  // Future<List<MediaContent>?> handleAndSendToGemini(String? sourceUrl, File? sourceFile) async {
  //   List<MediaContent>? mediaContentList;
  //   if ((sourceUrl == null || sourceUrl.isEmpty) && sourceFile == null) {
  //     throw Exception('No input provided.');
  //   }
  //   if (sourceUrl != null) {
  //     mediaContentList =
  //         await _apiService.createMediaContent(new ContentProcessRequest(sourceUrl: sourceUrl, gcsFileUri: null, gcsFileMimeType: null)); // Fire and forget
  //   } else if (sourceFile != null) {
  //     final tempPath = await copyToTempFile(file: sourceFile, prefix: 'temp'); // Copy to temp to ensure consistent file extension
  //     final fileBytes = await File(tempPath).readAsBytes();
  //     final mimeType = lookupMimeType(tempPath, headerBytes: fileBytes);
  //     if (mimeType == null || !supportedMimeTypes.contains(mimeType)) {
  //       throw Exception('Failed to determine MIME type.');
  //     }
  //     String fileName = tempPath.split(Platform.pathSeparator).last;
  //     final gcpSignedUrlResponse = await _apiService.generateUploadUrl(fileName, mimeType);
  //     final uploadUrl = gcpSignedUrlResponse.uploadUrl;
  //     final success = await uploadFileToSignedUrl(uploadUrl, tempPath, mimeType);
  //     final gsFileUri = "gs://" + gcpSignedUrlResponse.objectName;
  //     if (success) {
  //       mediaContentList = await _apiService
  //           .createMediaContent(new ContentProcessRequest(sourceUrl: null, gcsFileUri: gsFileUri, gcsFileMimeType: mimeType)); // Fire and forget
  //     } else {
  //       throw Exception('Unsuccessful file upload.');
  //     }
  //   }
  //   if (mediaContentList == null || mediaContentList.isEmpty) {
  //     throw Exception('No media content was processed.');
  //   }
  //   return mediaContentList;
  // }

  Future<void> handleAndSendToGemini(String? sourceUrl, File? sourceFile, {
    String? personalMessage,
    String? processingLevel,
    List<String>? userCategories,
  }) async {
    if ((sourceUrl == null || sourceUrl.isEmpty) && sourceFile == null) {
      throw Exception('No input provided.');
    }
    if (sourceUrl != null) {
      await _apiService.createMediaContent(ContentProcessRequest(
        sourceUrl: sourceUrl,
        gcsFileUri: null,
        gcsFileMimeType: null,
        personalMessage: personalMessage,
        processingLevel: processingLevel,
        userCategories: userCategories,
      )); // Fire and forget
    } else if (sourceFile != null) {
      final tempPath = await copyToTempFile(file: sourceFile, prefix: 'temp');
      final fileBytes = await File(tempPath).readAsBytes();
      final mimeType = lookupMimeType(tempPath, headerBytes: fileBytes);
      if (mimeType == null || !supportedMimeTypes.contains(mimeType)) {
        throw Exception('Failed to determine MIME type.');
      }
      String fileName = tempPath.split(Platform.pathSeparator).last;
      final gcpSignedUrlResponse = await _apiService.generateUploadUrl(fileName, mimeType);
      final uploadUrl = gcpSignedUrlResponse.uploadUrl;
      final success = await uploadFileToSignedUrl(uploadUrl, tempPath, mimeType);
      final gsFileUri = "gs://" + gcpSignedUrlResponse.objectName;
      if (success) {
        await _apiService.createMediaContent(ContentProcessRequest(
          sourceUrl: null,
          gcsFileUri: gsFileUri,
          gcsFileMimeType: mimeType,
          personalMessage: personalMessage,
          processingLevel: processingLevel,
          userCategories: userCategories,
        )); // Fire and forget
      } else {
        throw Exception('Unsuccessful file upload.');
      }
    }
  }

  Future<String> copyToTempFile({String? downloadUrl, File? file, String prefix = 'temp'}) async {
    List<int> fileBytes;
    String sourcePath;
    if (downloadUrl != null) {
      final response = await _dio.get(downloadUrl, options: Options(responseType: ResponseType.bytes));
      fileBytes = response.data;
      sourcePath = downloadUrl;
    } else if (file != null) {
      fileBytes = await file.readAsBytes();
      sourcePath = file.path;
    } else {
      throw Exception('No source provided for temp file.');
    }
    final mimeType = lookupMimeType(sourcePath, headerBytes: fileBytes);
    final extension = extensionFromMime(mimeType ?? 'application/octet-stream') ?? 'bin';
    final tempPath = await TempFileManager.generateTempFilePath(extension: extension, prefix: prefix);
    await File(tempPath).writeAsBytes(fileBytes);
    return tempPath;
  }

  Future<bool> uploadFileToSignedUrl(String signedUrl, String filePath, String mimeType) async {
    try {
      final headers = {
        'Content-Type': mimeType,
      };
      final request = http.Request('PUT', Uri.parse(signedUrl));
      request.headers.addAll(headers);
      request.bodyBytes = await File(filePath).readAsBytes();
      final response = await request.send();

      if (response.statusCode == 200) {
        print('File uploaded successfully!');
        return true;
      } else {
        print('File upload failed with status: ${response.statusCode}');
        print('Response body: ${await response.stream.bytesToString()}');
      }
    } catch (e) {
      print('Error during file upload: $e');
    }
    return false;
  }
}
