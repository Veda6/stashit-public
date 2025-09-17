import 'package:flutter/material.dart';

/// A map associating metadata keys with specific Material Icons.
const Map<String, String> _metadataIconNames = {
  // General
  'address': 'location_on_outlined',
  'phone': 'phone_outlined',
  'website': 'language',
  'hours': 'access_time',
  'rating': 'star_border',
  'priceRange': 'attach_money',
  'createdBy': 'person_outline',
  'createdAt': 'calendar_today_outlined',
  'eventDate': 'calendar_today_outlined',

  // Restaurant / Place
  'cuisine': 'restaurant_menu',
  'veganOptions': 'eco_outlined',
  'glutenFreeOptions': 'health_and_safety_outlined',
  'petFriendly': 'pets_outlined',
  'outdoorSeating': 'deck_outlined',
  'reservations': 'event_seat_outlined',
  'familyFriendly': 'family_restroom_outlined',
  'wheelchairAccessible': 'accessible',
  'parking': 'local_parking_outlined',
  'publicTransport': 'directions_bus_outlined',
  'ambience': 'nightlife',
  'tasteReviews': 'rate_review_outlined',

  // Attraction / Event
  'tourOptions': 'tour_outlined',
  'accessibility': 'info_outline',
  'guidedTours': 'tour',
  'eventSchedule': 'event',
  'cafeOnSite': 'local_cafe_outlined',
  'giftShop': 'store_outlined',
  'photoOpportunities': 'camera_alt_outlined',
  'historicalSignificance': 'account_balance',
  'architecturalStyle': 'architecture',
  'kidsActivities': 'child_friendly_outlined',
  'kidsAttractions': 'attractions',
  'activities': 'local_activity_outlined',
  'activities.guidedTours': 'tour',
  'activities.livePerformances': 'theater_comedy',
  'activities.exhibitions': 'museum_outlined',
  'activities.workshops': 'construction_outlined',
  'activities.dining': 'fastfood_outlined',
  'activities.shopping': 'shopping_bag_outlined',
  'activities.photography': 'photo_camera_outlined',
  'activities.specialEvents': 'celebration_outlined',
  'activities.familyActivities': 'family_restroom',
  'activities.culturalExperiences': 'public',
  'highlights': 'highlight_outlined',
  'tips': 'lightbulb_outline',
  'bestTimeToVisit': 'wb_sunny_outlined',
  'localCuisine': 'local_dining',
  'events': 'event',
  'transportation': 'commute',
  'localAttractions': 'location_city',
  'packingList': 'backpack_outlined',
  'localEvents': 'event_note',
  'offersAndDiscounts': 'percent_outlined',
  'offers': 'local_offer_outlined',
  'typeOfFood': 'set_meal',
  'culturalNotes': 'menu_book_outlined',

  // Recipe
  'course': 'dinner_dining_outlined',
  'servings': 'people_outline',
  'prepTime': 'timer_outlined',
  'cookTime': 'soup_kitchen_outlined',
  'totalTime': 'timelapse',
  'difficulty': 'assessment_outlined',
  'dietary': 'food_bank_outlined',
  'caloriesPerServing': 'local_fire_department_outlined',
  'author': 'person_outline',
  'sourceUrl': 'link',
  'ingredients': 'list_alt',
  'ingredients.item': 'label_outline',
  'ingredients.quantity': 'format_list_numbered',
  'ingredients.notes': 'notes',
  'instructions': 'format_list_numbered',
  'instructions.step': 'looks_one',
  'instructions.time': 'timer',
  'equipment': 'build_outlined',
  'nutrition': 'monitor_heart_outlined',
  'nutrition.calories': 'local_fire_department_outlined',
  'nutrition.protein': 'fitness_center',
  'nutrition.carbohydrates': 'bakery_dining_outlined',
  'nutrition.fat': 'water_drop_outlined',
  'nutrition.fiber': 'grass',
  'nutrition.sugar': 'cookie_outlined',
  'nutrition.sodium': 'grain',
  'variations': 'difference_outlined',
  'pairings': 'wine_bar_outlined',
};

/// The default icon to use when a key is not found in the map.
const IconData _defaultIcon = Icons.info_outline;

/// Gets an [IconData] for a given metadata key.
///
/// If the [key] is not found in the `_metadataIcons` map,
/// it returns a default icon.
String getIconForKey(String key) {
  return _metadataIconNames[key] ?? "info_outline";
}
