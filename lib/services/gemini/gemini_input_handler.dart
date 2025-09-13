import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:mime/mime.dart';
import 'package:smartsave/models/media_content.dart';
import 'package:smartsave/services/gemini/temp_file_manager.dart';

import '../../models/content-processing-request.dart';
import '../api_service.dart';
import 'gemini_constants.dart';

class GeminiInputHandler {
  final Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  GeminiInputHandler() : _dio = Dio();
  final ApiService apiService = ApiService();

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

  Future<List<MediaContent>?> handleAndSendToGemini(String? sourceUrl, File? sourcefile) async {
    if ((sourceUrl == null || sourceUrl.isEmpty) && sourcefile == null) {
      throw Exception('No input provided.');
    }
    List<MediaContent>? mediaContentList;
    if (sourceUrl != null) {
      final accessibility = await apiService.checkUrlAccessibility(sourceUrl);
      if (accessibility.isPublic != true) {
        throw Exception('Input is private or inaccessible.');
      }
      if (accessibility.platform.toLowerCase() == 'youtube') {
        mediaContentList = await sendToGemini(sourceUrl, sourceUrl, null);
      } else {
        final downloadUrl = accessibility.downloadUrl;
        if (downloadUrl == null || downloadUrl.isEmpty) {
          throw Exception('Download URL is missing.');
        }
        final tempPath = await copyToTempFile(downloadUrl: downloadUrl, prefix: 'temp');
        mediaContentList = await sendToGemini(sourceUrl, null, tempPath);
        await TempFileManager.deleteFile(await File(tempPath));
      }
    } else if (sourcefile != null) {
      final tempPath = await copyToTempFile(file: sourcefile, prefix: 'temp');
      mediaContentList = await sendToGemini(null, null, tempPath);
    }
    if (mediaContentList == null || mediaContentList.isEmpty) {
      throw Exception('No media content was processed.');
    }
    print(mediaContentList);
    return mediaContentList;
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

  Future<List<MediaContent>> sendToGemini(String? sourceUrl, String? url, String? filePath) async {
    List<MediaContent> response = [];
    try {
      if (url != null) {
        response =
            await apiService.createMediaContent(ContentProcessingRequest(sourceUrl: sourceUrl, url: url, gcsFileUri: null, mimeType: null, gsObjectName: null));
      }
      if (filePath != null) {
        final fileBytes = await File(filePath).readAsBytes();
        final mimeType = lookupMimeType(filePath, headerBytes: fileBytes);
        String fileName = filePath.split(Platform.pathSeparator).last;
        if (mimeType == null || !supportedMimeTypes.contains(mimeType)) {
          throw Exception('Failed to determine MIME type.');
        }
        final gcpSignedUrlResponse = await apiService.generateUploadUrl(fileName, mimeType);
        final uploadUrl = gcpSignedUrlResponse.uploadUrl;
        final objectName = gcpSignedUrlResponse.objectName;
        final success = await uploadFileToSignedUrl(uploadUrl, filePath, mimeType);
        if (success) {
          response = await apiService.createMediaContent(
              ContentProcessingRequest(sourceUrl: sourceUrl, url: null, gcsFileUri: uploadUrl, mimeType: mimeType, gsObjectName: objectName));
        } else {
          throw Exception('Unsuccessful file upload.');
        }
      }
      return response;
    } catch (e) {
      throw Exception('Failed to initialize Gemini model: $e');
    }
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

  Future<String> getFullResponseStream(GenerativeModel model, List<Content> content) async {
    final buffer = StringBuffer();
    final responseStream = model.generateContentStream(content);

    await for (final chunk in responseStream) {
      // Append the text from each chunk to the buffer
      if (chunk.text != null) {
        buffer.write(chunk.text);
      }
    }
    // The buffer now contains the complete response
    return buffer.toString();
  }
}
