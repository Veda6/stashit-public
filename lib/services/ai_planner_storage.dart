// lib/services/ai_planner_storage.dart

import 'package:shared_preferences/shared_preferences.dart';

/// Storage keys for AI Planner persistence
const String _kMessagesKey = 'ai_planner_messages';
const String _kConversationIdKey = 'ai_planner_conversation_id';
const String _kChatSessionIdKey = 'ai_planner_chat_session_id';

/// Helper class to manage AI Planner chat storage
/// This is used to clear chat on logout
class AIPlannerStorage {
  /// Clear all AI Planner chat data
  /// Call this on logout to ensure chat is cleared
  static Future<void> clearAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kMessagesKey);
      await prefs.remove(_kConversationIdKey);
      await prefs.remove(_kChatSessionIdKey);
    } catch (e) {
      print('Error clearing AI Planner storage: $e');
    }
  }
}
