// lib/gemini_input_handler.dart
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:mime/mime.dart';
import 'package:smartsave/services/gemini/temp_file_manager.dart';

import '../api_service.dart';
import 'gemini_constants.dart';

class GeminiInputHandler {
  final Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  GeminiInputHandler() : _dio = Dio();

  Future<String?> _getGeminiApiKey() async {
    final envKey = dotenv.env['GEMINI_API_KEY'];
    if (envKey != null && envKey.isNotEmpty) return envKey;
    return _storage.read(key: 'GEMINI_API_KEY');
  }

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

  Future<String?> handleAndSendToGemini(String? url, File? file) async {
    final apiService = ApiService();
    if ((url == null || url.isEmpty) && file == null) {
      throw Exception('No input provided.');
    }
    String? geminiContent;
    if (url != null) {
      final accessibility = await apiService.checkUrlAccessibility(url);
      if (accessibility.isPublic != true) {
        throw Exception('Input is private or inaccessible.');
      }
      if (accessibility.platform.toLowerCase() == 'youtube') {
        geminiContent = await sendToGemini(url, null);
      } else {
        final downloadUrl = accessibility.downloadUrl;
        if (downloadUrl == null || downloadUrl.isEmpty) {
          throw Exception('Download URL is missing.');
        }
        final tempPath = await copyToTempFile(downloadUrl: downloadUrl, prefix: 'temp');
        geminiContent = await sendToGemini(null, tempPath);
        await TempFileManager.deleteFile(await File(tempPath));
      }
    } else if (file != null) {
      final tempPath = await copyToTempFile(file: file, prefix: 'temp');
      geminiContent = await sendToGemini(null, tempPath);
    }
    if (geminiContent == null) {
      throw Exception('Gemini content is null.');
    }
    geminiContent = cleanGeminiContent(geminiContent);
    print(geminiContent);
    final backendResponse = await apiService.createMediaContent(geminiContent);
    print(backendResponse);
    return geminiContent;
  }

  String cleanGeminiContent(String content) {
    content = content.trim();
    if (content.startsWith('```json')) {
      content = content.substring(7).trim(); // Remove leading ```json
    }
    if (content.endsWith('```')) {
      content = content.substring(0, content.length - 3).trim(); // Remove trailing ```
    }
    return content;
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

  Future<String?> sendToGemini(String? url, String? filePath) async {
    final apiKey = await _getGeminiApiKey();
    if (apiKey == null) {
      throw Exception('Gemini API key is missing.');
    }
    final content = <Content>[];
    String modelName = (dotenv.env['DEFAULT_GEMINI_MODEL']?.isNotEmpty ?? false) ? dotenv.env['DEFAULT_GEMINI_MODEL']! : 'models/gemini-1.5-pro';

    if (url != null) {
      content.add(Content.text("input url:" + url));
      content.add(Content.text(masterSchemaPrompt));
    }
    if (filePath != null) {
      final fileBytes = await File(filePath).readAsBytes();
      final mimeType = lookupMimeType(filePath, headerBytes: fileBytes);
      if (mimeType == null || !supportedMimeTypes.contains(mimeType)) {
        throw Exception('Failed to determine MIME type.');
      }
      final filePart = DataPart(mimeType, fileBytes);
      content.add(Content.multi([TextPart(masterSchemaPrompt), filePart]));
    }

    final model = GenerativeModel(model: modelName, apiKey: apiKey);
    try {
      final response = await getFullResponseStream(model, content);
      return response;
    } catch (e) {
      throw Exception('Failed to initialize Gemini model: $e');
    }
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
