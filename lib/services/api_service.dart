import 'dart:io';
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:saveitai/models/media_content.dart';
import 'package:saveitai/models/notification_preferences.dart';
import 'package:saveitai/models/content-processing-request.dart';
import 'package:saveitai/models/url_accessibility_response.dart';
import 'package:saveitai/services/http_client.dart';
import 'package:saveitai/models/update_user_request.dart';
import 'package:http/http.dart' as http;
import 'package:saveitai/models/user_profile.dart';

import '../models/profile_stats_response.dart';

import '../models/category_stats_response.dart';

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

  Future<bool> toggleFavorite(String contentId) async {
    final response = await _apiClient.post(
      '/content/$contentId/favorite/toggle',
      isAuthenticated: true,
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['isFavorite'] as bool;
    } else {
      throw Exception('Failed to toggle favorite: ${response.body}');
    }
  }

  Future<void> uploadProfilePicture(File imageFile) async {
    final uri = Uri.parse('${_apiClient.baseUrl}/api/user/profile-picture');
    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll(await _apiClient.getAuthHeaders()) // Ensure this method exists in ApiClient
      ..files.add(await http.MultipartFile.fromPath('profilePicture', imageFile.path));

    final response = await request.send();
    if (response.statusCode != 200) {
      final respStr = await response.stream.bytesToString();
      throw Exception('Failed to upload profile picture: $respStr');
    }
  }

  // =======================================================================
  // MediaContentController Methods
  // =======================================================================
// Add this inside the ApiService class

  Future<CategoryStatsResponse> getCategoryStats() async {
    final response = await _apiClient.get('/metadata/category-stats', isAuthenticated: true);
    if (response.statusCode == 200) {
      return CategoryStatsResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to fetch category stats: ${response.body}');
    }
  }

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

  Future<void> createMediaContent(ContentProcessRequest contentProcessRequest) async {
    final response = await _apiClient.post(
      '/content/process',
      body: jsonEncode(contentProcessRequest),
      isAuthenticated: true,
    );
    // The backend now returns 202 Accepted for asynchronous processing.
    if (response.statusCode == 202) {
      return; // Success, request accepted.
    } else {
      print('Failed to create media content: ${response.body}');
      throw Exception('Failed to create media content: ${response.body}');
    }
  }

  // Future<List<MediaContent>> createMediaContent(ContentProcessRequest contentProcessRequest) async {
  //   final response = await _apiClient.post(
  //     '/content/process',
  //     body: jsonEncode(contentProcessRequest),
  //     isAuthenticated: true,
  //   );
  //
  //   if (response.statusCode == 200) {
  //     final List<dynamic> list = jsonDecode(response.body);
  //     return list.map((item) => MediaContent.fromJson(item as Map<String, dynamic>)).toList();
  //   } else {
  //     print('Failed to create media content: ${response.body}');
  //     throw Exception('Failed to create media content: ${response.body}');
  //   }
  // }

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

  Future<List<MediaContent>> getFavorites(String category, {int page = 0, int size = 10}) async {
    final response = await _apiClient.get('/content/favorites/$category?page=$page&size=$size', isAuthenticated: true);
    if (response.statusCode == 200) {
      Iterable list = jsonDecode(response.body);
      return List<MediaContent>.from(list.map((model) => MediaContent.fromJson(model)));
    } else {
      throw Exception('Failed to list favorites: ${response.body}');
    }
  }

  // ==== change: fetch related content from backend ====
  Future<List<MediaContent>> getRelatedContent(String id, {int limit = 5}) async {
    final response = await _apiClient.get('/content/$id/related?limit=$limit', isAuthenticated: true);
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
      return data.map((e) => MediaContent.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Failed to load related content: ${response.body}');
    }
  }

  Future<void> sendLocationToServer(Position position) async {
    try {
      final response = await _apiClient.post(
        '/user/location',
        body: '{"latitude": ${position.latitude}, "longitude": ${position.longitude}}',
        isAuthenticated: true,
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to add device token: ${response.body}');
      }
    } catch (e) {
      print("Error sending location: $e");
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

  Future<List<MediaContent>> search({
    String? text,
    String? location,
    List<String>? categories,
    List<String>? tags,
    DateTime? startDate,
    DateTime? endDate,
    int page = 0,
    int size = 20,
  }) async {
    final body = <String, dynamic>{
      if (text != null) 'text': text,
      if (categories != null) 'categories': categories,
      if (tags != null) 'tags': tags,
      if (startDate != null) 'startDate': startDate.toUtc().toIso8601String(),
      if (endDate != null) 'endDate': endDate.toUtc().toIso8601String(),
      if (location != null) 'location': location,
      'page': page,
      'size': size,
    };

    final response = await _apiClient.post(
      '/search',
      body: body,
      isAuthenticated: true,
    );
    if (response.statusCode == 200) {
      Iterable list = jsonDecode(response.body);
      return List<MediaContent>.from(list.map((model) => MediaContent.fromJson(model)));
    } else {
      throw Exception('Search failed: ${response.body}');
    }
  }

  //get cities for search filter
  Future<List<String>> getCities() async {
    final response = await _apiClient.get('/content/cities', isAuthenticated: true);
    if (response.statusCode == 200) {
      Iterable list = jsonDecode(response.body);
      return List<String>.from(list.map((city) => city.toString()));
    } else {
      throw Exception('Failed to fetch cities: ${response.body}');
    }
  }

  // =======================================================================
  // UserController Methods
  // =======================================================================

  Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await _apiClient.get('/user/me', isAuthenticated: true);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get current user: ${response.body}');
    }
  }

  Future<UserProfile> updateUser(UpdateUserRequest request) async {
    final response = await _apiClient.put(
      '/user',
      body: request.toJson(),
      isAuthenticated: true,
    );
    if (response.statusCode == 200) {
      return UserProfile.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update user: ${response.body}');
    }
  }

  Future<void> addDeviceToken(String token) async {
    try {
      final response = await _apiClient.post(
        '/user/fcm-token',
        body: {'token': token},
        isAuthenticated: true,
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to add device token: ${response.body}');
      }
    } catch (e) {
      print("Error adding device token: $e");
    }
  }

  Future<NotificationPreferences> getNotificationPreferences() async {
    final response = await _apiClient.get('/user/notification-preferences', isAuthenticated: true);
    if (response.statusCode == 200) {
      return NotificationPreferences.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to get notification preferences: ${response.body}');
    }
  }

  Future<void> updateNotificationPreferences(NotificationPreferences preferences) async {
    final response = await _apiClient.put(
      '/user',
      body: {
        'notificationPreferences': preferences.toJson(),
      },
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

  Future<ProfileStatsResponse> getProfileStats() async {
    final response = await _apiClient.get('/user/profile/stats', isAuthenticated: true);
    if (response.statusCode == 200) {
      return ProfileStatsResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to fetch profile stats: ${response.body}');
    }
  }
}
