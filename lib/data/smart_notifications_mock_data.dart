// lib/data/smart_notifications_mock_data.dart
final List<Map<String, dynamic>> mockCategories = [
  {
    'name': 'Travel',
    'icon': 'flight',
    'description': 'Travel destinations, tips, and experiences',
  },
  {
    'name': 'Food',
    'icon': 'restaurant',
    'description': 'Restaurants, recipes, and food recommendations',
  },
  {
    'name': 'Events',
    'icon': 'event',
    'description': 'Concerts, festivals, and local events',
  },
  {
    'name': 'Education',
    'icon': 'school',
    'description': 'Learning resources and educational content',
  },
  {
    'name': 'Miscellaneous',
    'icon': 'category',
    'description': 'Other interesting content and discoveries',
  },
];

final List<String> mockFrequencies = [
  'Immediate',
  'Daily Digest',
  'Weekly Summary',
];

final List<Map<String, dynamic>> mockSampleNotifications = [
  {
    'type': 'Travel',
    'title': 'Nearby Travel Spot',
    'message':
        'You\'re near Central Park - check out your saved travel content!',
    'icon': 'location_on',
    'time': '2 min ago',
    'isLocationBased': true,
  },
  {
    'type': 'Food',
    'title': 'Restaurant Recommendation',
    'message': 'Joe\'s Pizza is 0.3 km away - you saved this place last week!',
    'icon': 'restaurant',
    'time': '5 min ago',
    'isLocationBased': true,
  },
  {
    'type': 'Events',
    'title': 'Event Reminder',
    'message': 'Jazz Festival starts in 1 hour at Lincoln Center',
    'icon': 'event',
    'time': '1 hour',
    'isLocationBased': false,
  },
  {
    'type': 'Education',
    'title': 'Morning Digest',
    'message': 'Your daily summary: 3 new articles and 2 courses to explore',
    'icon': 'school',
    'time': '8:00 AM',
    'isLocationBased': false,
  },
];

final List<String> mockReminderTimes = [
  '15 minutes before',
  '1 hour before',
  '1 day before',
  '1 week before',
];

final List<String> mockSoundOptions = [
  'Default',
  'Gentle Chime',
  'Soft Bell',
  'Nature Sound',
  'Silent',
];
