import 'package:flutter/material.dart';

/// A map associating metadata keys with specific Material Icons.
const Map<String, String> _metadataIconNames = {
  // General
  'address': 'location_on',
  'phone': 'phone',
  'website': 'language',
  'hours': 'access_time',
  'timings': 'access_time',
  'schedule': 'access_time',
  'email': 'email',
  'playArea': 'sports_soccer',
  'venue': 'place',
  'rating': 'star_border',
  'priceRange': 'attach_money',
  'price': 'attach_money',
  'createdBy': 'person_outline',
  'createdAt': 'calendar_today',
  'eventDate': 'calendar_today',

  // Restaurant / Place
  'cuisine': 'restaurant_menu',
  'veganOptions': 'eco',
  'glutenFreeOptions': 'health_and_safety',
  'petFriendly': 'pets',
  'outdoorSeating': 'deck',
  'reservations': 'event_seat',
  'familyFriendly': 'family_restroom',
  'wheelchairAccessible': 'accessible',
  'parking': 'local_parking',
  'publicTransport': 'directions_bus',
  'ambience': 'nightlife',
  'tasteReviews': 'rate_review',

  // Attraction / Event
  'tourOptions': 'tour',
  'accessibility': 'info',
  'guidedTours': 'tour',
  'eventSchedule': 'event',
  'cafeOnSite': 'local_cafe',
  'giftShop': 'store',
  'photoOpportunities': 'camera_alt',
  'historicalSignificance': 'account_balance',
  'architecturalStyle': 'architecture',
  'kidsActivities': 'child_friendly',
  'kidsAttractions': 'attractions',
  'activities': 'local_activity',
  'activities.guidedTours': 'tour',
  'activities.livePerformances': 'theater_comedy',
  'activities.exhibitions': 'museum',
  'activities.workshops': 'construction',
  'activities.dining': 'fastfood',
  'activities.shopping': 'shopping_bag',
  'activities.photography': 'photo_camera',
  'activities.specialEvents': 'celebration',
  'activities.familyActivities': 'family_restroom',
  'activities.culturalExperiences': 'public',
  'highlights': 'highlight',
  'tips': 'lightbulb_outline',
  'bestTimeToVisit': 'wb_sunny',
  'localCuisine': 'local_dining',
  'events': 'event',
  'transportation': 'commute',
  'localAttractions': 'location_city',
  'packingList': 'backpack',
  'localEvents': 'event_note',
  'offersAndDiscounts': 'percent',
  'offers': 'local_offer',
  'typeOfFood': 'set_meal',
  'culturalNotes': 'menu_book',

  // Recipe
  'course': 'dinner_dining',
  'servings': 'people_outline',
  'prepTime': 'timer',
  'cookTime': 'soup_kitchen',
  'totalTime': 'timelapse',
  'difficulty': 'assessment',
  'dietary': 'food_bank',
  'caloriesPerServing': 'local_fire_department',
  'author': 'person_outline',
  'sourceUrl': 'link',
  'ingredients': 'list_alt',
  'ingredients.item': 'label_outline',
  'ingredients.quantity': 'format_list_numbered',
  'ingredients.notes': 'notes',
  'instructions': 'format_list_numbered',
  'instructions.step': 'looks_one',
  'instructions.time': 'timer',
  'equipment': 'build',
  'nutrition': 'monitor_heart',
  'nutrition.calories': 'local_fire_department',
  'nutrition.protein': 'fitness_center',
  'nutrition.carbohydrates': 'bakery_dining',
  'nutrition.fat': 'water_drop',
  'nutrition.fiber': 'grass',
  'nutrition.sugar': 'cookie',
  'nutrition.sodium': 'grain',
  'variations': 'difference',
  'pairings': 'wine_bar',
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

String getCategoryAssetImage(String category) {
  switch (category) {
    case 'travel':
      return 'assets/categories/Travel.png';
    case 'food':
      return 'assets/categories/Food.png';
    case 'events':
      return 'assets/categories/Events.png';
    case 'recipes':
      return 'assets/categories/Recipes.png';
    case 'recipe':
      return 'assets/categories/Recipes.png';
    case 'technology':
      return 'assets/categories/Technology.png';
    case 'education':
      return 'assets/categories/Education.png';
    case 'health':
      return 'assets/categories/Health.png';
    case 'finance':
      return 'assets/categories/Finance.png';
    case 'entertainment':
      return 'assets/categories/Entertainment.png';
    case 'lifestyle':
      return 'assets/categories/Lifestyle.png';
    case 'sports':
      return 'assets/categories/Sports.png';
    case 'news':
      return 'assets/categories/News.png';
    case 'fashion':
      return 'assets/categories/Fashion.png';
    case 'science':
      return 'assets/categories/Science.png';
    case 'art':
      return 'assets/categories/Art.png';
    case 'music':
      return 'assets/categories/Music.png';
    case 'books':
      return 'assets/categories/Books.png';
    case 'history':
      return 'assets/categories/History.png';
    case 'nature':
      return 'assets/categories/Nature.png';
    case 'photography':
      return 'assets/categories/Photography.png';
    default:
      return 'assets/categories/category_misc.png';
  }
}
