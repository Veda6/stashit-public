// lib/presentation/ai_planner/models/chat_message.dart

enum MessageType { user, assistant, system, plan }

enum MessageStatus { sending, sent, error }

enum PlanType { travel, dinner, event, recipe, dayTrip, weekend, custom }

class ChatMessage {
  final String id;
  final String content;
  final MessageType type;
  final MessageStatus status;
  final DateTime timestamp;
  final TripPlan? plan; // Optional plan attached to message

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
    TripPlan? plan,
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
}

/// Base plan class that supports multiple plan types
class TripPlan {
  final String id;
  final String title;
  final String description;
  final PlanType planType;
  final List<PlanDay> days;
  final String? weatherSummary;
  final double? totalDistance;
  final String? estimatedBudget;
  final String? startDate;
  final String? endDate;
  final RouteOverview? routeOverview;
  final Map<String, dynamic>? metadata; // Flexible metadata for type-specific data

  TripPlan({
    required this.id,
    required this.title,
    required this.description,
    this.planType = PlanType.custom,
    required this.days,
    this.weatherSummary,
    this.totalDistance,
    this.estimatedBudget,
    this.startDate,
    this.endDate,
    this.routeOverview,
    this.metadata,
  });

  factory TripPlan.fromJson(Map<String, dynamic> json) {
    return TripPlan(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      planType: _parsePlanType(json['planType']),
      days: (json['days'] as List<dynamic>?)?.map((d) => PlanDay.fromJson(d)).toList() ?? [],
      weatherSummary: json['weatherSummary'],
      totalDistance: json['totalDistance']?.toDouble(),
      estimatedBudget: json['estimatedBudget'],
      startDate: json['startDate'],
      endDate: json['endDate'],
      routeOverview: json['routeOverview'] != null ? RouteOverview.fromJson(json['routeOverview']) : null,
      metadata: json['metadata'],
    );
  }

  static PlanType _parsePlanType(String? type) {
    switch (type?.toLowerCase()) {
      case 'travel':
        return PlanType.travel;
      case 'dinner':
        return PlanType.dinner;
      case 'event':
        return PlanType.event;
      case 'recipe':
        return PlanType.recipe;
      case 'daytrip':
      case 'day_trip':
        return PlanType.dayTrip;
      case 'weekend':
        return PlanType.weekend;
      default:
        return PlanType.custom;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'planType': planType.name,
        'days': days.map((d) => d.toJson()).toList(),
        'weatherSummary': weatherSummary,
        'totalDistance': totalDistance,
        'estimatedBudget': estimatedBudget,
        'startDate': startDate,
        'endDate': endDate,
        'routeOverview': routeOverview?.toJson(),
        'metadata': metadata,
      };

  // Type-specific getters for convenience
  TravelPlanDetails? get travelDetails => planType == PlanType.travel && metadata != null ? TravelPlanDetails.fromJson(metadata!) : null;

  DinnerPlanDetails? get dinnerDetails => planType == PlanType.dinner && metadata != null ? DinnerPlanDetails.fromJson(metadata!) : null;

  EventPlanDetails? get eventDetails => planType == PlanType.event && metadata != null ? EventPlanDetails.fromJson(metadata!) : null;

  RecipePlanDetails? get recipeDetails => planType == PlanType.recipe && metadata != null ? RecipePlanDetails.fromJson(metadata!) : null;
}

/// Route overview for map visualization
class RouteOverview {
  final double totalDistance;
  final String totalDrivingTime;
  final List<RouteWaypoint> waypoints;

  RouteOverview({
    required this.totalDistance,
    required this.totalDrivingTime,
    required this.waypoints,
  });

  factory RouteOverview.fromJson(Map<String, dynamic> json) {
    return RouteOverview(
      totalDistance: (json['totalDistance'] ?? 0).toDouble(),
      totalDrivingTime: json['totalDrivingTime'] ?? '',
      waypoints: (json['waypoints'] as List<dynamic>?)?.map((w) => RouteWaypoint.fromJson(w)).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() => {
        'totalDistance': totalDistance,
        'totalDrivingTime': totalDrivingTime,
        'waypoints': waypoints.map((w) => w.toJson()).toList(),
      };
}

class RouteWaypoint {
  final double lat;
  final double lng;
  final String label;

  RouteWaypoint({required this.lat, required this.lng, required this.label});

  factory RouteWaypoint.fromJson(Map<String, dynamic> json) {
    return RouteWaypoint(
      lat: (json['lat'] ?? 0).toDouble(),
      lng: (json['lng'] ?? 0).toDouble(),
      label: json['label'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'lat': lat, 'lng': lng, 'label': label};
}

// ============================================================================
// Type-Specific Plan Details
// ============================================================================

/// Travel-specific details
class TravelPlanDetails {
  final String? destination;
  final String? accommodation;
  final String? transportation;
  final List<String>? packingList;
  final String? visaRequirements;
  final String? bestTimeToVisit;
  final List<String>? localTips;

  TravelPlanDetails({
    this.destination,
    this.accommodation,
    this.transportation,
    this.packingList,
    this.visaRequirements,
    this.bestTimeToVisit,
    this.localTips,
  });

  factory TravelPlanDetails.fromJson(Map<String, dynamic> json) {
    return TravelPlanDetails(
      destination: json['destination'],
      accommodation: json['accommodation'],
      transportation: json['transportation'],
      packingList: (json['packingList'] as List<dynamic>?)?.cast<String>(),
      visaRequirements: json['visaRequirements'],
      bestTimeToVisit: json['bestTimeToVisit'],
      localTips: (json['localTips'] as List<dynamic>?)?.cast<String>(),
    );
  }
}

/// Dinner-specific details
class DinnerPlanDetails {
  final String? cuisineType;
  final String? dressCode;
  final String? reservationTime;
  final String? restaurantName;
  final String? restaurantAddress;
  final String? phoneNumber;
  final String? priceRange;
  final double? rating;
  final String? specialNotes;
  final List<String>? recommendedDishes;
  final String? parkingInfo;
  final String? preActivitySuggestion;
  final String? postActivitySuggestion;

  DinnerPlanDetails({
    this.cuisineType,
    this.dressCode,
    this.reservationTime,
    this.restaurantName,
    this.restaurantAddress,
    this.phoneNumber,
    this.priceRange,
    this.rating,
    this.specialNotes,
    this.recommendedDishes,
    this.parkingInfo,
    this.preActivitySuggestion,
    this.postActivitySuggestion,
  });

  factory DinnerPlanDetails.fromJson(Map<String, dynamic> json) {
    return DinnerPlanDetails(
      cuisineType: json['cuisineType'],
      dressCode: json['dressCode'],
      reservationTime: json['reservationTime'],
      restaurantName: json['restaurantName'],
      restaurantAddress: json['restaurantAddress'],
      phoneNumber: json['phoneNumber'],
      priceRange: json['priceRange'],
      rating: json['rating']?.toDouble(),
      specialNotes: json['specialNotes'],
      recommendedDishes: (json['recommendedDishes'] as List<dynamic>?)?.cast<String>(),
      parkingInfo: json['parkingInfo'],
      preActivitySuggestion: json['preActivitySuggestion'],
      postActivitySuggestion: json['postActivitySuggestion'],
    );
  }
}

/// Event-specific details
class EventPlanDetails {
  final String? eventName;
  final String? eventType;
  final String? venue;
  final String? venueAddress;
  final String? eventDate;
  final String? eventTime;
  final String? ticketPrice;
  final String? ticketUrl;
  final String? seatSection;
  final String? doorOpenTime;
  final List<String>? whatToBring;
  final List<String>? restrictions;
  final String? parkingInfo;
  final String? nearbyDining;
  final String? afterPartyOptions;

  EventPlanDetails({
    this.eventName,
    this.eventType,
    this.venue,
    this.venueAddress,
    this.eventDate,
    this.eventTime,
    this.ticketPrice,
    this.ticketUrl,
    this.seatSection,
    this.doorOpenTime,
    this.whatToBring,
    this.restrictions,
    this.parkingInfo,
    this.nearbyDining,
    this.afterPartyOptions,
  });

  factory EventPlanDetails.fromJson(Map<String, dynamic> json) {
    return EventPlanDetails(
      eventName: json['eventName'],
      eventType: json['eventType'],
      venue: json['venue'],
      venueAddress: json['venueAddress'],
      eventDate: json['eventDate'],
      eventTime: json['eventTime'],
      ticketPrice: json['ticketPrice'],
      ticketUrl: json['ticketUrl'],
      seatSection: json['seatSection'],
      doorOpenTime: json['doorOpenTime'],
      whatToBring: (json['whatToBring'] as List<dynamic>?)?.cast<String>(),
      restrictions: (json['restrictions'] as List<dynamic>?)?.cast<String>(),
      parkingInfo: json['parkingInfo'],
      nearbyDining: json['nearbyDining'],
      afterPartyOptions: json['afterPartyOptions'],
    );
  }
}

/// Recipe-specific details
class RecipePlanDetails {
  final String? recipeName;
  final String? cuisineType;
  final String? difficulty;
  final String? prepTime;
  final String? cookTime;
  final String? totalTime;
  final int? servings;
  final List<RecipeIngredient>? ingredients;
  final List<String>? instructions;
  final List<String>? tips;
  final String? nutritionInfo;
  final List<String>? dietaryTags;
  final String? sourceUrl;
  final String? imageUrl;

  RecipePlanDetails({
    this.recipeName,
    this.cuisineType,
    this.difficulty,
    this.prepTime,
    this.cookTime,
    this.totalTime,
    this.servings,
    this.ingredients,
    this.instructions,
    this.tips,
    this.nutritionInfo,
    this.dietaryTags,
    this.sourceUrl,
    this.imageUrl,
  });

  factory RecipePlanDetails.fromJson(Map<String, dynamic> json) {
    return RecipePlanDetails(
      recipeName: json['recipeName'],
      cuisineType: json['cuisineType'],
      difficulty: json['difficulty'],
      prepTime: json['prepTime'],
      cookTime: json['cookTime'],
      totalTime: json['totalTime'],
      servings: json['servings'],
      ingredients: (json['ingredients'] as List<dynamic>?)?.map((i) => RecipeIngredient.fromJson(i)).toList(),
      instructions: (json['instructions'] as List<dynamic>?)?.cast<String>(),
      tips: (json['tips'] as List<dynamic>?)?.cast<String>(),
      nutritionInfo: json['nutritionInfo'],
      dietaryTags: (json['dietaryTags'] as List<dynamic>?)?.cast<String>(),
      sourceUrl: json['sourceUrl'],
      imageUrl: json['imageUrl'],
    );
  }
}

class RecipeIngredient {
  final String name;
  final String quantity;
  final String? unit;
  final String? notes;

  RecipeIngredient({
    required this.name,
    required this.quantity,
    this.unit,
    this.notes,
  });

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    return RecipeIngredient(
      name: json['name'] ?? '',
      quantity: json['quantity'] ?? '',
      unit: json['unit'],
      notes: json['notes'],
    );
  }
}

// ============================================================================
// Day and Activity Models
// ============================================================================

class PlanDay {
  final String dayLabel;
  final String? date;
  final WeatherForecast? weatherForecast;
  final List<PlanActivity> activities;

  PlanDay({
    required this.dayLabel,
    this.date,
    this.weatherForecast,
    required this.activities,
  });

  factory PlanDay.fromJson(Map<String, dynamic> json) {
    return PlanDay(
      dayLabel: json['dayLabel'] ?? '',
      date: json['date'],
      weatherForecast: json['weatherForecast'] != null ? WeatherForecast.fromJson(json['weatherForecast']) : null,
      activities: (json['activities'] as List<dynamic>?)?.map((a) => PlanActivity.fromJson(a)).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() => {
        'dayLabel': dayLabel,
        'date': date,
        'weatherForecast': weatherForecast?.toJson(),
        'activities': activities.map((a) => a.toJson()).toList(),
      };
}

class WeatherForecast {
  final String condition;
  final int highTemp;
  final int lowTemp;
  final int precipitation;
  final String? icon;

  WeatherForecast({
    required this.condition,
    required this.highTemp,
    required this.lowTemp,
    required this.precipitation,
    this.icon,
  });

  factory WeatherForecast.fromJson(Map<String, dynamic> json) {
    return WeatherForecast(
      condition: json['condition'] ?? '',
      highTemp: json['highTemp'] ?? 0,
      lowTemp: json['lowTemp'] ?? 0,
      precipitation: json['precipitation'] ?? 0,
      icon: json['icon'],
    );
  }

  Map<String, dynamic> toJson() => {
        'condition': condition,
        'highTemp': highTemp,
        'lowTemp': lowTemp,
        'precipitation': precipitation,
        'icon': icon,
      };
}

class PlanActivity {
  final String id;
  final String time;
  final String timeOfDay;
  final String title;
  final String? description;
  final String? imageUrl;
  final String? category;
  final double? latitude;
  final double? longitude;
  final String? address;
  final bool isFromSavedContent;
  final String? savedContentId;
  final String? weather;
  final String? duration;
  final OperatingHours? operatingHours;
  final String? estimatedCost;
  final String? travelTimeFromPrevious;
  final double? distanceFromPrevious;

  PlanActivity({
    required this.id,
    required this.time,
    required this.timeOfDay,
    required this.title,
    this.description,
    this.imageUrl,
    this.category,
    this.latitude,
    this.longitude,
    this.address,
    this.isFromSavedContent = false,
    this.savedContentId,
    this.weather,
    this.duration,
    this.operatingHours,
    this.estimatedCost,
    this.travelTimeFromPrevious,
    this.distanceFromPrevious,
  });

  factory PlanActivity.fromJson(Map<String, dynamic> json) {
    return PlanActivity(
      id: json['id'] ?? '',
      time: json['time'] ?? '',
      timeOfDay: json['timeOfDay'] ?? 'morning',
      title: json['title'] ?? '',
      description: json['description'],
      imageUrl: json['imageUrl'],
      category: json['category'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      address: json['address'],
      isFromSavedContent: json['isFromSavedContent'] ?? false,
      savedContentId: json['savedContentId'],
      weather: json['weather'],
      duration: json['duration'],
      operatingHours: json['operatingHours'] != null ? OperatingHours.fromJson(json['operatingHours']) : null,
      estimatedCost: json['estimatedCost'],
      travelTimeFromPrevious: json['travelTimeFromPrevious'],
      distanceFromPrevious: json['distanceFromPrevious']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'time': time,
        'timeOfDay': timeOfDay,
        'title': title,
        'description': description,
        'imageUrl': imageUrl,
        'category': category,
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
        'isFromSavedContent': isFromSavedContent,
        'savedContentId': savedContentId,
        'weather': weather,
        'duration': duration,
        'operatingHours': operatingHours?.toJson(),
        'estimatedCost': estimatedCost,
        'travelTimeFromPrevious': travelTimeFromPrevious,
        'distanceFromPrevious': distanceFromPrevious,
      };
}

class OperatingHours {
  final String? open;
  final String? close;
  final bool isOpenDuringVisit;

  OperatingHours({
    this.open,
    this.close,
    required this.isOpenDuringVisit,
  });

  factory OperatingHours.fromJson(Map<String, dynamic> json) {
    return OperatingHours(
      open: json['open'],
      close: json['close'],
      isOpenDuringVisit: json['isOpenDuringVisit'] ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'open': open,
        'close': close,
        'isOpenDuringVisit': isOpenDuringVisit,
      };
}

// ============================================================================
// Quick Actions
// ============================================================================

class QuickAction {
  final String id;
  final String label;
  final String icon;
  final String prompt;
  final Map<String, dynamic>? defaultPreferences;

  const QuickAction({
    required this.id,
    required this.label,
    required this.icon,
    required this.prompt,
    this.defaultPreferences,
  });
}

// Predefined quick actions with default preferences
const List<QuickAction> defaultQuickActions = [
  QuickAction(
    id: 'plan_weekend',
    label: 'Plan my weekend',
    icon: '🗓️',
    prompt: 'Plan me a weekend',
    defaultPreferences: {'planType': 'weekend', 'numberOfDays': 2},
  ),
  QuickAction(
    id: 'dinner_night',
    label: 'Dinner night',
    icon: '🍽️',
    prompt: 'Plan me a dinner night',
    defaultPreferences: {'planType': 'dinner'},
  ),
  QuickAction(
    id: 'day_trip',
    label: 'Day trip',
    icon: '☀️',
    prompt: 'Plan me a day trip',
    defaultPreferences: {'planType': 'dayTrip', 'numberOfDays': 1},
  ),
  QuickAction(
    id: 'date_night',
    label: 'Date night',
    icon: '💑',
    prompt: 'Plan me a romantic date night',
    defaultPreferences: {'planType': 'dinner', 'occasion': 'date'},
  ),
  QuickAction(
    id: 'family_outing',
    label: 'Family outing',
    icon: '👨‍👩‍👧‍👦',
    prompt: 'Plan a family-friendly outing',
    defaultPreferences: {'planType': 'dayTrip', 'kidFriendly': true},
  ),
  QuickAction(
    id: 'surprise_me',
    label: 'Surprise me',
    icon: '✨',
    prompt: 'Surprise me with something fun based on my saved places',
    defaultPreferences: {'planType': 'custom'},
  ),
];
