// lib/models/plan_block.dart

import 'time_slot.dart';
import 'content_source.dart';
import 'media_content.dart';

/// Block types for plan sequences
enum PlanBlockType {
  instruction, // Text-only instruction (e.g., "Start journey at 7AM")
  activity, // References a MediaContent item
  transition, // Travel between activities (e.g., "Drive 30 min to next stop")
  note, // Additional notes or tips
}

/// Lightweight plan block that references MediaContent for activities
/// Only contains plan-specific data, not duplicated content fields
class PlanBlock {
  final String id;
  final PlanBlockType blockType;
  final int sequence; // Order in the plan

  // For instruction/transition/note blocks
  final String? instruction; // Text instruction
  final String? icon; // Emoji or icon for display

  // For activity blocks - references MediaContent
  final String? mediaContentId; // ID reference to MediaContent
  final MediaContent? mediaContent; // Populated MediaContent (from backend or local)

  // Plan-specific timing (when to do this activity)
  final TimeSlot? timeSlot;

  // Plan-specific properties (not duplicating MediaContent)
  final Map<String, dynamic> planProperties; // e.g., reservationTime, specialInstructions

  // Travel info from previous block
  final String? travelTime; // "30 min drive"
  final String? travelMode; // "car", "walk", "transit"
  final double? distanceKm;

  // Source tracking
  final ContentSource? source;

  const PlanBlock({
    required this.id,
    required this.blockType,
    required this.sequence,
    this.instruction,
    this.icon,
    this.mediaContentId,
    this.mediaContent,
    this.timeSlot,
    this.planProperties = const {},
    this.travelTime,
    this.travelMode,
    this.distanceKm,
    this.source,
  });

  /// Check if this block references a MediaContent
  bool get hasMediaContent => mediaContentId != null || mediaContent != null;

  /// Get the content ID (from either reference or populated content)
  String? get contentId => mediaContentId ?? mediaContent?.id;

  /// Get display title - from MediaContent if available, otherwise instruction
  String get displayTitle {
    if (mediaContent != null) return mediaContent!.title ?? '';
    return instruction ?? '';
  }

  /// Get display description
  String? get displayDescription {
    if (mediaContent != null) return mediaContent!.description;
    return null;
  }

  /// Get display image
  String? get displayImageUrl => mediaContent?.imageUrl;

  /// Get location from MediaContent
  GeoJsonPoint? get location => mediaContent?.location;

  /// Get a plan-specific property
  T getPlanProperty<T>(String key, T defaultValue) {
    final value = planProperties[key];
    if (value == null) return defaultValue;
    if (value is T) return value;
    return defaultValue;
  }

  factory PlanBlock.fromJson(Map<String, dynamic> json) {
    MediaContent? mediaContent;
    if (json['mediaContent'] != null) {
      try {
        final mcJson = json['mediaContent'];
        if (mcJson is Map<String, dynamic>) {
          mediaContent = MediaContent.fromJson(mcJson);
        } else if (mcJson is Map) {
          mediaContent = MediaContent.fromJson(Map<String, dynamic>.from(mcJson));
        }
      } catch (e) {
        print('Error parsing mediaContent in block ${json['id']}: $e');
      }
    }

    return PlanBlock(
      id: json['id']?.toString() ?? '',
      blockType: _parseBlockType(json['blockType']),
      sequence: json['sequence'] is num ? (json['sequence'] as num).toInt() : 0,
      instruction: json['instruction']?.toString(),
      icon: json['icon']?.toString(),
      mediaContentId: json['mediaContentId']?.toString(),
      mediaContent: mediaContent,
      timeSlot: json['timeSlot'] != null
          ? TimeSlot.fromJson(json['timeSlot'] is Map<String, dynamic> ? json['timeSlot'] : Map<String, dynamic>.from(json['timeSlot'] as Map))
          : null,
      planProperties: Map<String, dynamic>.from(json['planProperties'] ?? {}),
      travelTime: json['travelTime']?.toString(),
      travelMode: json['travelMode']?.toString(),
      distanceKm: json['distanceKm'] is num ? (json['distanceKm'] as num).toDouble() : null,
      source: json['source'] != null
          ? ContentSource.fromJson(json['source'] is Map<String, dynamic> ? json['source'] : Map<String, dynamic>.from(json['source'] as Map))
          : null,
    );
  }

  static PlanBlockType _parseBlockType(String? type) {
    switch (type?.toLowerCase()) {
      case 'instruction':
        return PlanBlockType.instruction;
      case 'activity':
        return PlanBlockType.activity;
      case 'transition':
        return PlanBlockType.transition;
      case 'note':
        return PlanBlockType.note;
      default:
        return PlanBlockType.instruction;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'blockType': blockType.name,
        'sequence': sequence,
        'instruction': instruction,
        'icon': icon,
        'mediaContentId': mediaContentId,
        'mediaContent': mediaContent?.toJson(),
        'timeSlot': timeSlot?.toJson(),
        'planProperties': planProperties,
        'travelTime': travelTime,
        'travelMode': travelMode,
        'distanceKm': distanceKm,
        'source': source?.toJson(),
      };

  PlanBlock copyWith({
    String? id,
    PlanBlockType? blockType,
    int? sequence,
    String? instruction,
    String? icon,
    String? mediaContentId,
    MediaContent? mediaContent,
    TimeSlot? timeSlot,
    Map<String, dynamic>? planProperties,
    String? travelTime,
    String? travelMode,
    double? distanceKm,
    ContentSource? source,
  }) {
    return PlanBlock(
      id: id ?? this.id,
      blockType: blockType ?? this.blockType,
      sequence: sequence ?? this.sequence,
      instruction: instruction ?? this.instruction,
      icon: icon ?? this.icon,
      mediaContentId: mediaContentId ?? this.mediaContentId,
      mediaContent: mediaContent ?? this.mediaContent,
      timeSlot: timeSlot ?? this.timeSlot,
      planProperties: planProperties ?? this.planProperties,
      travelTime: travelTime ?? this.travelTime,
      travelMode: travelMode ?? this.travelMode,
      distanceKm: distanceKm ?? this.distanceKm,
      source: source ?? this.source,
    );
  }

  /// Create an instruction block
  factory PlanBlock.instruction({
    required String id,
    required int sequence,
    required String instruction,
    String? icon,
    TimeSlot? timeSlot,
  }) {
    return PlanBlock(
      id: id,
      blockType: PlanBlockType.instruction,
      sequence: sequence,
      instruction: instruction,
      icon: icon,
      timeSlot: timeSlot,
    );
  }

  /// Create an activity block from MediaContent
  factory PlanBlock.activity({
    required String id,
    required int sequence,
    required MediaContent mediaContent,
    TimeSlot? timeSlot,
    Map<String, dynamic>? planProperties,
    String? travelTime,
    String? travelMode,
  }) {
    return PlanBlock(
      id: id,
      blockType: PlanBlockType.activity,
      sequence: sequence,
      mediaContentId: mediaContent.id,
      mediaContent: mediaContent,
      timeSlot: timeSlot,
      planProperties: planProperties ?? {},
      travelTime: travelTime,
      travelMode: travelMode,
      source: ContentSource(
        isFromSavedContent: true,
        savedContentId: mediaContent.id,
      ),
    );
  }

  /// Create a transition block (travel between activities)
  factory PlanBlock.transition({
    required String id,
    required int sequence,
    required String travelTime,
    String? travelMode,
    double? distanceKm,
    String? instruction,
  }) {
    return PlanBlock(
      id: id,
      blockType: PlanBlockType.transition,
      sequence: sequence,
      instruction: instruction ?? 'Travel to next destination',
      icon: _getTravelIcon(travelMode),
      travelTime: travelTime,
      travelMode: travelMode,
      distanceKm: distanceKm,
    );
  }

  static String _getTravelIcon(String? mode) {
    switch (mode?.toLowerCase()) {
      case 'car':
      case 'drive':
        return '🚗';
      case 'walk':
      case 'walking':
        return '🚶';
      case 'transit':
      case 'bus':
      case 'train':
        return '🚌';
      case 'bike':
      case 'bicycle':
        return '🚴';
      case 'flight':
      case 'plane':
        return '✈️';
      default:
        return '➡️';
    }
  }
}
