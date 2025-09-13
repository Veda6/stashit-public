import 'dart:convert';
import 'package:smartsave/models/media_content.dart';
import 'package:smartsave/models/notification_preferences.dart';
import 'package:smartsave/models/content-processing-request.dart';
import 'package:smartsave/models/url_accessibility_response.dart';
import 'package:smartsave/services/http_client.dart';

import '../models/gcp-signed-url-response.dart';

class ApiService {
  final ApiClient _apiClient = ApiClient();

  // =======================================================================
  // GeminiController Methods
  // =======================================================================

  Future<GcpSignedUrlResponse> generateUploadUrl(String fileName, String mimeType) async {
    final response = await _apiClient.post(
      '/gemini/generate-upload-url',
      body: {"fileName": fileName, "contentType": mimeType},
      isAuthenticated: true,
    );

    if (response.statusCode == 200) {
      return GcpSignedUrlResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to check URL: ${response.body}');
    }
  }

  // =======================================================================
  // MediaContentController Methods
  // =======================================================================

  Future<UrlAccessibilityResponse> checkUrlAccessibility(String url) async {
    final response = await _apiClient.postWithParams(
      '/content/check-url',
      params: {'url': url},
      isAuthenticated: true,
    );

    if (response.statusCode == 200) {
      return UrlAccessibilityResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to check URL: ${response.body}');
    }
  }

  Future<List<MediaContent>> createMediaContent(ContentProcessingRequest contentProcessRequest) async {
    final response = await _apiClient.post(
      '/content/process',
      body: jsonEncode(contentProcessRequest),
      isAuthenticated: true,
    );

    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(response.body);
      return list.map((item) => MediaContent.fromJson(item as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Failed to create media content: ${response.body}');
    }
  }

  Future<MediaContent> getMediaContentById(String id) async {
    final response = await _apiClient.get('/content/$id', isAuthenticated: true);
    if (response.statusCode == 200) {
      return MediaContent.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to get media content: ${response.body}');
    }
  }

  Future<List<MediaContent>> listMediaByCategory(String category, {int page = 0, int size = 10}) async {
    final response = await _apiClient.get('/content/category/$category?page=$page&size=$size', isAuthenticated: true);
    if (response.statusCode == 200) {
      Iterable list = jsonDecode(response.body);
      return List<MediaContent>.from(list.map((model) => MediaContent.fromJson(model)));
    } else {
      throw Exception('Failed to list media by category: ${response.body}');
    }
  }

  Future<MediaContent> updateMediaContent(String id, Map<String, dynamic> mediaContentRequest) async {
    final response = await _apiClient.put(
      '/content/$id',
      body: mediaContentRequest,
      isAuthenticated: true,
    );
    if (response.statusCode == 200) {
      return MediaContent.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update media content: ${response.body}');
    }
  }

  Future<void> deleteMediaContent(String id) async {
    final response = await _apiClient.delete('/content/$id', isAuthenticated: true);
    if (response.statusCode != 204) {
      throw Exception('Failed to delete media content: ${response.body}');
    }
  }

  // =======================================================================
  // SearchController Methods
  // =======================================================================

  Future<List<MediaContent>> search(String query) async {
    final response = await _apiClient.post(
      '/search',
      body: {'query': query},
      isAuthenticated: true,
    );
    if (response.statusCode == 200) {
      Iterable list = jsonDecode(response.body);
      return List<MediaContent>.from(list.map((model) => MediaContent.fromJson(model)));
    } else {
      throw Exception('Search failed: ${response.body}');
    }
  }

  // =======================================================================
  // UserController Methods
  // =======================================================================

  Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await _apiClient.get('/users/me', isAuthenticated: true);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get current user: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> updateUser(Map<String, dynamic> updateUserRequest) async {
    final response = await _apiClient.put(
      '/users/me',
      body: updateUserRequest,
      isAuthenticated: true,
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to update user: ${response.body}');
    }
  }

  Future<void> addDeviceToken(String token) async {
    final response = await _apiClient.post(
      '/users/device-token',
      body: {'token': token},
      isAuthenticated: true,
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to add device token: ${response.body}');
    }
  }

  Future<NotificationPreferences> getNotificationPreferences() async {
    final response = await _apiClient.get('/users/notification-preferences', isAuthenticated: true);
    if (response.statusCode == 200) {
      return NotificationPreferences.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to get notification preferences: ${response.body}');
    }
  }

  Future<void> updateNotificationPreferences(NotificationPreferences preferences) async {
    final response = await _apiClient.put(
      '/users/notification-preferences',
      body: preferences.toJson(),
      isAuthenticated: true,
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update notification preferences: ${response.body}');
    }
  }

  // =======================================================================
  // MetadataController Methods
  // =======================================================================

  Future<Map<String, dynamic>> getMetadata(String url) async {
    final response = await _apiClient.post(
      '/metadata',
      body: {'url': url},
      isAuthenticated: true,
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch metadata: ${response.body}');
    }
  }
}
