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

  Future<MediaContent> getMediaContentById(String id) async {
    final response = await _apiClient.get('/content/$id', isAuthenticated: true);
    if (response.statusCode == 200) {
      return MediaContent.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to get media content: ${response.body}');
    }
  }

  /// Reprocess existing content with AI. Returns 202 Accepted (async).
  Future<void> reprocessContent(String contentId, String processingLevel) async {
    final response = await _apiClient.post(
      '/content/$contentId/reprocess',
      body: jsonEncode({'processingLevel': processingLevel}),
      isAuthenticated: true,
    );
    if (response.statusCode == 202) {
      return;
    } else {
      throw Exception('Failed to reprocess content: ${response.body}');
    }
  }

  /// Save an AI-suggested MediaContent directly via /content/create
  Future<MediaContent> saveMediaContentDirect(MediaContent content) async {
    final body = content.toJson();
    // Remove fields that shouldn't be sent for creation
    body.remove('id');
    body.remove('createdBy');
    body.remove('createdAt');

    final response = await _apiClient.post(
      '/content/create',
      body: body,
      isAuthenticated: true,
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return MediaContent.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to save media content: ${response.body}');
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

  /// Fetch all MediaContent items extracted from the same source video.
  Future<List<MediaContent>> getSiblingContent(String id) async {
    try {
      final response = await _apiClient.get('/content/$id/siblings', isAuthenticated: true);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
        return data.map((e) => MediaContent.fromJson(e as Map<String, dynamic>)).toList();
      }
    } catch (_) {}
    return [];
  }

  /// Fetch deduplicated video reels from the backend.
  /// The backend handles video platform detection and YouTube deduplication.
  Future<List<MediaContent>> getVideoReels({int page = 0, int size = 20}) async {
    final response = await _apiClient.get('/content/reels?page=$page&size=$size', isAuthenticated: true);
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
      return data.map((e) => MediaContent.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Failed to load video reels: ${response.body}');
    }
  }

  /// Extract a direct CDN stream URL for non-YouTube content.
  /// The backend uses yt-dlp to resolve the sourceUrl to a direct playable video URL.
  /// The video streams directly from the platform's CDN — zero bandwidth cost on backend.
  /// Returns null if extraction fails (e.g. YouTube content, unavailable video).
  Future<Map<String, dynamic>?> getStreamUrl(String contentId, {bool refresh = false}) async {
    try {
      final queryParam = refresh ? '?refresh=true' : '';
      final response = await _apiClient.get('/content/$contentId/stream-url$queryParam', isAuthenticated: true);
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {
      // Stream URL extraction failed — caller should fall back
    }
    return null;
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

  // =======================================================================
  // AI Planner Methods
  // =======================================================================

  /// Send a chat message to the AI planner and get a response
  /// The backend handles Gemini integration and uses saved content as context
  /// [preferences] is a flexible key-value map that can include:
  ///   - latitude, longitude (user location)
  ///   - budget, travelRadius, partySize
  ///   - startDate, endDate, numberOfDays
  ///   - cuisineType, dressCode (for dinner)
  ///   - eventType, indoor/outdoor preference
  ///   - Any other category-specific parameters
  Future<Map<String, dynamic>> sendPlannerMessage({
    required String message,
    required String conversationId,
    String? chatSessionId,
    Map<String, dynamic>? preferences,
  }) async {
    final response = await _apiClient.post(
      '/v1/planner/chat',
      body: {
        'message': message,
        'conversationId': conversationId,
        if (chatSessionId != null) 'chatSessionId': chatSessionId,
        if (preferences != null) 'preferences': preferences,
      },
      isAuthenticated: true,
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get AI response: ${response.body}');
    }
  }

  /// Get conversation history for the AI planner
  Future<List<Map<String, dynamic>>> getPlannerHistory(String conversationId) async {
    final response = await _apiClient.get(
      '/v1/planner/history/$conversationId',
      isAuthenticated: true,
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to get conversation history: ${response.body}');
    }
  }

  /// Save a generated plan
  Future<void> savePlan(Map<String, dynamic> plan) async {
    final response = await _apiClient.post(
      '/v1/planner/plans',
      body: plan,
      isAuthenticated: true,
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to save plan: ${response.body}');
    }
  }

  /// Get saved plans
  Future<List<Map<String, dynamic>>> getSavedPlans({int page = 0, int size = 20}) async {
    final response = await _apiClient.get(
      '/v1/planner/plans?page=$page&limit=$size',
      isAuthenticated: true,
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to get saved plans: ${response.body}');
    }
  }

  /// Start a new conversation
  Future<String> startNewConversation() async {
    final response = await _apiClient.post(
      '/v1/planner/conversations/new',
      isAuthenticated: true,
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['id'] as String;
    } else {
      throw Exception('Failed to start new conversation: ${response.body}');
    }
  }

  /// Get weather forecast for a location
  Future<List<Map<String, dynamic>>> getWeatherForecast(
    double latitude,
    double longitude,
    int days,
  ) async {
    final response = await _apiClient.get(
      '/v1/weather/forecast?lat=$latitude&lng=$longitude&days=$days',
      isAuthenticated: true,
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to get weather forecast: ${response.body}');
    }
  }
}
