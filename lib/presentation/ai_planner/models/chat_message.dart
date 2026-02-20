// lib/presentation/ai_planner/models/chat_message.dart

import 'dart:convert';
import '../../../models/plan.dart';

enum MessageType { user, assistant, system, plan }

enum MessageStatus { sending, sent, error }

/// Chat message model for AI Planner conversations
class ChatMessage {
  final String id;
  final String content;
  final MessageType type;
  final MessageStatus status;
  final DateTime timestamp;
  final Plan? plan; // Optional plan attached to message (using new flexible schema)

  ChatMessage({
    required this.id,
    required this.content,
    required this.type,
    this.status = MessageStatus.sent,
    DateTime? timestamp,
    this.plan,
  }) : timestamp = timestamp ?? DateTime.now();

  ChatMessage copyWith({
    String? id,
    String? content,
    MessageType? type,
    MessageStatus? status,
    DateTime? timestamp,
    Plan? plan,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      content: content ?? this.content,
      type: type ?? this.type,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
      plan: plan ?? this.plan,
    );
  }

  /// Convert ChatMessage to JSON for persistence
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'type': type.name,
      'status': status.name,
      'timestamp': timestamp.toIso8601String(),
      'plan': plan?.toJson(),
    };
  }

  /// Create ChatMessage from JSON
  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    // Safely parse plan
    Plan? plan;
    if (json['plan'] != null) {
      try {
        final planJson = json['plan'];
        if (planJson is Map<String, dynamic>) {
          plan = Plan.fromJson(planJson);
        } else if (planJson is Map) {
          plan = Plan.fromJson(Map<String, dynamic>.from(planJson));
        }
      } catch (e) {
        print('Error deserializing plan in message ${json['id']}: $e');
      }
    }

    return ChatMessage(
      id: json['id']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      type: MessageType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => MessageType.assistant,
      ),
      status: MessageStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => MessageStatus.sent,
      ),
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ?? DateTime.now(),
      plan: plan,
    );
  }

  /// Serialize a list of messages to JSON string
  static String serializeMessages(List<ChatMessage> messages) {
    final list = messages.map((m) => m.toJson()).toList();
    return jsonEncode(list);
  }

  /// Deserialize a list of messages from JSON string
  static List<ChatMessage> deserializeMessages(String jsonString) {
    try {
      final List<dynamic> list = jsonDecode(jsonString);
      final messages = <ChatMessage>[];
      for (final json in list) {
        try {
          messages.add(ChatMessage.fromJson(json is Map<String, dynamic> ? json : Map<String, dynamic>.from(json as Map)));
        } catch (e) {
          print('Error deserializing individual message: $e');
          // Skip this message but continue with others
        }
      }
      return messages;
    } catch (e) {
      print('Error deserializing messages: $e');
      return [];
    }
  }
}

// ============================================================================
// Quick Actions for Chat
// ============================================================================

/// Quick action suggestion for chat
class ChatQuickAction {
  final String id;
  final String label;
  final String icon;
  final String prompt;
  final Map<String, dynamic>? defaultPreferences;

  const ChatQuickAction({
    required this.id,
    required this.label,
    required this.icon,
    required this.prompt,
    this.defaultPreferences,
  });
}

// Predefined quick actions with default preferences
const List<ChatQuickAction> defaultQuickActions = [
  ChatQuickAction(
    id: 'plan_weekend',
    label: 'Plan my weekend',
    icon: '🗓️',
    prompt:
        'Plan me a weekend trip. Use my saved places and create a complete 2-day itinerary with activities, food spots, and timings. Start Saturday morning and end Sunday evening. Include travel times between locations.',
    defaultPreferences: {'planType': 'weekend', 'numberOfDays': 2},
  ),
  ChatQuickAction(
    id: 'dinner_night',
    label: 'Dinner night',
    icon: '🍽️',
    prompt:
        'Plan me a dinner night for tonight. Pick the best restaurant from my saved places, suggest a time, and include any nearby activities or dessert spots for after dinner. Make it a complete evening plan from 6 PM onwards.',
    defaultPreferences: {'planType': 'dinner'},
  ),
  ChatQuickAction(
    id: 'day_trip',
    label: 'Day trip',
    icon: '☀️',
    prompt:
        'Plan me a day trip for tomorrow. Create a complete itinerary starting at 8 AM using my saved places. Include breakfast, lunch, activities, and travel times. Make it an exciting full day adventure ending by 8 PM.',
    defaultPreferences: {'planType': 'dayTrip', 'numberOfDays': 1},
  ),
  ChatQuickAction(
    id: 'date_night',
    label: 'Date night',
    icon: '💑',
    prompt:
        'Plan me a romantic date night. Pick a special restaurant from my saved places, suggest pre-dinner drinks and a post-dinner activity like a walk or dessert spot. Create a complete romantic evening from 6:30 PM onwards.',
    defaultPreferences: {'planType': 'dinner', 'occasion': 'date'},
  ),
  ChatQuickAction(
    id: 'family_outing',
    label: 'Family outing',
    icon: '👨‍👩‍👧‍👦',
    prompt:
        'Plan a family-friendly day outing. Use my saved kid-friendly places to create a fun day for the whole family. Include activities, meal breaks, and rest times. Start at 9 AM and plan for 6-7 hours of activities.',
    defaultPreferences: {'planType': 'dayTrip', 'kidFriendly': true},
  ),
  ChatQuickAction(
    id: 'workout_routine',
    label: 'Workout routine',
    icon: '🏋️',
    prompt:
        'Create me a workout routine for this week based on my fitness goals. Include exercises for different muscle groups, rest days, and timing. Make it a balanced 5-day plan.',
    defaultPreferences: {'planType': 'workout'},
  ),
  ChatQuickAction(
    id: 'recipe_plan',
    label: 'Recipe ideas',
    icon: '🍳',
    prompt:
        'Suggest me recipes for the week based on my saved recipe content. Create a meal plan with breakfast, lunch, and dinner ideas. Include prep times and ingredient lists.',
    defaultPreferences: {'planType': 'recipe'},
  ),
  ChatQuickAction(
    id: 'surprise_me',
    label: 'Surprise me',
    icon: '✨',
    prompt:
        'Surprise me with something fun based on my saved places! Create an unexpected adventure plan for today or tomorrow. Mix different types of activities - food, sightseeing, experiences. Make it spontaneous and exciting!',
    defaultPreferences: {'planType': 'custom'},
  ),
];
