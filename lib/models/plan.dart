// lib/models/plan.dart

import 'plan_block.dart';
import 'block_item.dart';
import 'media_content.dart';

/// Main Plan model - contains sequence of blocks referencing MediaContent
class Plan {
  final String id;
  final String title;
  final String planType; // 'weekend', 'daytrip', 'dinner', 'workout', etc.
  final String? description;
  final String? startDate;
  final String? endDate;
  final PlanContext? context;
  final Map<String, dynamic> properties; // Plan-level properties
  final List<BlockItem> items; // Top-level items (e.g., packing list)
  final List<PlanBlock> blocks; // Sequence of activities/instructions
  final String? status; // 'draft', 'saved', 'completed'
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Plan({
    required this.id,
    required this.title,
    required this.planType,
    this.description,
    this.startDate,
    this.endDate,
    this.context,
    this.properties = const {},
    this.items = const [],
    this.blocks = const [],
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory Plan.fromJson(Map<String, dynamic> json) {
    // Parse blocks safely - skip any that fail to parse
    final rawBlocks = json['blocks'] as List<dynamic>? ?? [];
    final blocks = <PlanBlock>[];
    for (final b in rawBlocks) {
      try {
        final blockMap = b is Map<String, dynamic> ? b : Map<String, dynamic>.from(b as Map);
        blocks.add(PlanBlock.fromJson(blockMap));
      } catch (e) {
        print('Warning: Skipping unparseable block: $e');
      }
    }

    // Parse items safely
    final rawItems = json['items'] as List<dynamic>? ?? [];
    final items = <BlockItem>[];
    for (final i in rawItems) {
      try {
        final itemMap = i is Map<String, dynamic> ? i : Map<String, dynamic>.from(i as Map);
        items.add(BlockItem.fromJson(itemMap));
      } catch (e) {
        print('Warning: Skipping unparseable item: $e');
      }
    }

    // Parse context safely
    PlanContext? context;
    if (json['context'] != null) {
      try {
        final ctxMap = json['context'] is Map<String, dynamic> ? json['context'] as Map<String, dynamic> : Map<String, dynamic>.from(json['context'] as Map);
        context = PlanContext.fromJson(ctxMap);
      } catch (e) {
        print('Warning: Failed to parse plan context: $e');
      }
    }

    return Plan(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      planType: json['planType']?.toString() ?? 'generic',
      description: json['description']?.toString(),
      startDate: json['startDate']?.toString(),
      endDate: json['endDate']?.toString(),
      context: context,
      properties: Map<String, dynamic>.from(json['properties'] ?? {}),
      items: items,
      blocks: blocks,
      status: json['status']?.toString(),
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'planType': planType,
        'description': description,
        'startDate': startDate,
        'endDate': endDate,
        'context': context?.toJson(),
        'properties': properties,
        'items': items.map((e) => e.toJson()).toList(),
        'blocks': blocks.map((e) => e.toJson()).toList(),
        'status': status,
        'createdAt': createdAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };

  /// Get all activity blocks (those with MediaContent)
  List<PlanBlock> get activityBlocks => blocks.where((b) => b.blockType == PlanBlockType.activity).toList();

  /// Get all MediaContent items from this plan
  List<MediaContent> get mediaContents => activityBlocks.where((b) => b.mediaContent != null).map((b) => b.mediaContent!).toList();

  /// Get blocks for a specific date
  List<PlanBlock> getBlocksForDate(String date) {
    return blocks.where((b) => b.timeSlot?.date == date).toList()..sort((a, b) => a.sequence.compareTo(b.sequence));
  }

  /// Get all unique dates from blocks
  List<String> get uniqueDates {
    return blocks.where((b) => b.timeSlot?.date != null).map((b) => b.timeSlot!.date!).toSet().toList()..sort();
  }

  /// Get number of days in the plan
  int get numberOfDays {
    final dates = uniqueDates;
    return dates.isEmpty ? 1 : dates.length;
  }

  /// Get total estimated cost
  String? get totalEstimatedCost => context?.budget?.formatted;

  /// Get a property value with default
  T getProperty<T>(String key, T defaultValue) {
    final value = properties[key];
    if (value == null) return defaultValue;
    if (value is T) return value;
    return defaultValue;
  }

  Plan copyWith({
    String? id,
    String? title,
    String? planType,
    String? description,
    String? startDate,
    String? endDate,
    PlanContext? context,
    Map<String, dynamic>? properties,
    List<BlockItem>? items,
    List<PlanBlock>? blocks,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Plan(
      id: id ?? this.id,
      title: title ?? this.title,
      planType: planType ?? this.planType,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      context: context ?? this.context,
      properties: properties ?? this.properties,
      items: items ?? this.items,
      blocks: blocks ?? this.blocks,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Context information for a plan (location, weather, budget)
class PlanContext {
  final PlanLocation? location;
  final WeatherInfo? weather;
  final BudgetInfo? budget;

  const PlanContext({
    this.location,
    this.weather,
    this.budget,
  });

  factory PlanContext.fromJson(Map<String, dynamic> json) {
    PlanLocation? location;
    if (json['location'] != null) {
      try {
        final locMap = json['location'] is Map<String, dynamic> ? json['location'] as Map<String, dynamic> : Map<String, dynamic>.from(json['location'] as Map);
        location = PlanLocation.fromJson(locMap);
      } catch (_) {}
    }

    WeatherInfo? weather;
    if (json['weather'] != null) {
      try {
        final wMap = json['weather'] is Map<String, dynamic> ? json['weather'] as Map<String, dynamic> : Map<String, dynamic>.from(json['weather'] as Map);
        weather = WeatherInfo.fromJson(wMap);
      } catch (_) {}
    }

    BudgetInfo? budget;
    if (json['budget'] != null) {
      try {
        final bMap = json['budget'] is Map<String, dynamic> ? json['budget'] as Map<String, dynamic> : Map<String, dynamic>.from(json['budget'] as Map);
        budget = BudgetInfo.fromJson(bMap);
      } catch (_) {}
    }

    return PlanContext(
      location: location,
      weather: weather,
      budget: budget,
    );
  }

  Map<String, dynamic> toJson() => {
        'location': location?.toJson(),
        'weather': weather?.toJson(),
        'budget': budget?.toJson(),
      };
}

/// Simple location for plan context (not the full BlockLocation)
class PlanLocation {
  final String? name;
  final double? latitude;
  final double? longitude;

  const PlanLocation({
    this.name,
    this.latitude,
    this.longitude,
  });

  factory PlanLocation.fromJson(Map<String, dynamic> json) => PlanLocation(
        name: json['name']?.toString(),
        latitude: json['latitude'] is num ? (json['latitude'] as num).toDouble() : null,
        longitude: json['longitude'] is num ? (json['longitude'] as num).toDouble() : null,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'latitude': latitude,
        'longitude': longitude,
      };
}

/// Weather information
class WeatherInfo {
  final String? summary;
  final String? condition;
  final double? temperature;
  final double? high;
  final double? low;
  final int? precipitation;
  final String? icon;

  const WeatherInfo({
    this.summary,
    this.condition,
    this.temperature,
    this.high,
    this.low,
    this.precipitation,
    this.icon,
  });

  factory WeatherInfo.fromJson(Map<String, dynamic> json) => WeatherInfo(
        summary: json['summary']?.toString(),
        condition: json['condition']?.toString(),
        temperature: json['temperature'] is num ? (json['temperature'] as num).toDouble() : null,
        high: json['high'] is num ? (json['high'] as num).toDouble() : (json['highTemp'] is num ? (json['highTemp'] as num).toDouble() : null),
        low: json['low'] is num ? (json['low'] as num).toDouble() : (json['lowTemp'] is num ? (json['lowTemp'] as num).toDouble() : null),
        precipitation: json['precipitation'] is num ? (json['precipitation'] as num).toInt() : null,
        icon: json['icon']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'summary': summary,
        'condition': condition,
        'temperature': temperature,
        'high': high,
        'low': low,
        'precipitation': precipitation,
        'icon': icon,
      };

  String get displayText {
    if (summary != null) return summary!;
    final parts = <String>[];
    if (condition != null) parts.add(condition!);
    if (high != null && low != null) {
      parts.add('${high!.round()}°/${low!.round()}°');
    } else if (temperature != null) {
      parts.add('${temperature!.round()}°');
    }
    return parts.join(' • ');
  }
}

/// Budget information
class BudgetInfo {
  final double? min;
  final double? max;
  final String? currency;
  final String? label;

  const BudgetInfo({
    this.min,
    this.max,
    this.currency,
    this.label,
  });

  factory BudgetInfo.fromJson(Map<String, dynamic> json) => BudgetInfo(
        min: json['min'] is num ? (json['min'] as num).toDouble() : null,
        max: json['max'] is num ? (json['max'] as num).toDouble() : null,
        currency: json['currency']?.toString(),
        label: json['label']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'min': min,
        'max': max,
        'currency': currency,
        'label': label,
      };

  String get formatted {
    if (label != null) return label!;
    if (min == null && max == null) return '';
    final symbol = _getCurrencySymbol(currency ?? 'USD');
    if (min != null && max != null) {
      return '$symbol${min!.toInt()}-$symbol${max!.toInt()}';
    }
    return '$symbol${(max ?? min)!.toInt()}';
  }

  String _getCurrencySymbol(String currency) {
    switch (currency.toUpperCase()) {
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      case 'JPY':
        return '¥';
      default:
        return '\$';
    }
  }
}
