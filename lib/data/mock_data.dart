// lib/data/mock_data.dart
import 'package:flutter/material.dart';

const List<Map<String, dynamic>> onboardingData = [
  {
    "title": "Share Content from Any App",
    "description":
        "Instantly save and organize content from Instagram, TikTok, YouTube, and any other app using the share menu. Never lose interesting content again.",
    "imageUrl":
        "https://images.unsplash.com/photo-1611224923853-80b023f02d71?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8c29jaWFsJTIwbWVkaWF8ZW58MHx8MHx8fDA%3D",
  },
  {
    "title": "Smart Auto-Categorization",
    "description":
        "Our AI automatically sorts your content into Travel, Food, Events, Education, and more. Spend less time organizing, more time discovering.",
    "imageUrl":
        "https://images.pexels.com/photos/8386440/pexels-photo-8386440.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
  },
  {
    "title": "Context-Aware Notifications",
    "description":
        "Get reminded about saved restaurants when you're nearby, travel spots when planning trips, and events at the perfect time.",
    "imageUrl":
        "https://images.pixabay.com/photo/2020/06/24/19/12/cabbage-5337431_1280.jpg",
  },
];

const List<Map<String, dynamic>> permissionData = [
  {
    "title": "Smart Notifications",
    "description":
        "Get timely reminders about your saved content based on location and context",
    "iconName": "notifications",
    "key": "notification",
  },
  {
    "title": "Location Services",
    "description":
        "Receive location-based suggestions and geo-fenced reminders",
    "iconName": "location_on",
    "key": "location",
  },
  {
    "title": "Share Extension",
    "description":
        "Save content directly from any app using the system share menu",
    "iconName": "share",
    "key": "share",
  },
];

// Search & Filter content
List<Map<String, dynamic>> getAllContent() => [
      {
        "id": 1,
        "title": "Best Italian Restaurants in Rome",
        "description":
            "Discover authentic Italian cuisine in the heart of Rome. From traditional trattorias to modern bistros, explore the culinary gems that locals love.",
        "category": "Food",
        "image":
            "https://images.pexels.com/photos/1279330/pexels-photo-1279330.jpeg",
        "dateAdded": DateTime.now().subtract(Duration(days: 2)),
        "dateCreated": DateTime.now().subtract(Duration(days: 5)),
        "location": "Rome, Italy",
        "tags": ["Italian", "Restaurants", "Travel", "Food"],
        "url": "https://example.com/rome-restaurants"
      },
      {
        "id": 2,
        "title": "Weekend Music Festival in Central Park",
        "description":
            "Join us for an amazing weekend of live music featuring local and international artists. Food trucks, art installations, and family-friendly activities.",
        "category": "Events",
        "image":
            "https://images.pexels.com/photos/1105666/pexels-photo-1105666.jpeg",
        "dateAdded": DateTime.now().subtract(Duration(hours: 6)),
        "dateCreated": DateTime.now().add(Duration(days: 3)),
        "location": "New York, NY",
        "tags": ["Music", "Festival", "Weekend", "Family"],
        "url": "https://example.com/music-festival"
      },
      {
        "id": 3,
        "title": "Complete Flutter Development Course",
        "description":
            "Learn Flutter from scratch with this comprehensive course. Build real-world apps, understand state management, and master cross-platform development.",
        "category": "Education",
        "image":
            "https://images.pexels.com/photos/574071/pexels-photo-574071.jpeg",
        "dateAdded": DateTime.now().subtract(Duration(days: 1)),
        "dateCreated": DateTime.now().subtract(Duration(days: 10)),
        "location": null,
        "tags": ["Flutter", "Programming", "Mobile Development", "Learning"],
        "url": "https://example.com/flutter-course"
      },
      {
        "id": 4,
        "title": "Hidden Beaches of Bali",
        "description":
            "Escape the crowds and discover Bali's secret beaches. Crystal clear waters, pristine sand, and breathtaking sunsets await at these hidden gems.",
        "category": "Travel",
        "image":
            "https://images.pexels.com/photos/1450353/pexels-photo-1450353.jpeg",
        "dateAdded": DateTime.now().subtract(Duration(days: 7)),
        "dateCreated": DateTime.now().subtract(Duration(days: 15)),
        "location": "Bali, Indonesia",
        "tags": ["Beach", "Travel", "Bali", "Hidden Gems"],
        "url": "https://example.com/bali-beaches"
      },
      {
        "id": 5,
        "title": "Healthy Meal Prep Ideas for Busy Professionals",
        "description":
            "Save time and eat healthy with these meal prep strategies. Quick recipes, storage tips, and weekly planning guides for busy schedules.",
        "category": "Food",
        "image":
            "https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg",
        "dateAdded": DateTime.now().subtract(Duration(hours: 12)),
        "dateCreated": DateTime.now().subtract(Duration(days: 3)),
        "location": null,
        "tags": ["Healthy", "Meal Prep", "Recipes", "Professional"],
        "url": "https://example.com/meal-prep"
      },
      {
        "id": 6,
        "title": "Art Gallery Opening Downtown",
        "description":
            "Contemporary art exhibition featuring emerging local artists. Wine reception, artist talks, and exclusive previews of new collections.",
        "category": "Events",
        "image":
            "https://images.pexels.com/photos/1839919/pexels-photo-1839919.jpeg",
        "dateAdded": DateTime.now().subtract(Duration(days: 3)),
        "dateCreated": DateTime.now().add(Duration(days: 1)),
        "location": "San Francisco, CA",
        "tags": ["Art", "Gallery", "Culture", "Local"],
        "url": "https://example.com/art-gallery"
      }
    ];

// Share Extension mock shared content
const Map<String, dynamic> sharedContent = {
  "url": "https://www.timeout.com/tokyo/restaurants/best-ramen-shops-tokyo",
  "title": "The 15 best ramen shops in Tokyo you need to try",
  "thumbnail":
      "https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=400&h=300&fit=crop",
  "source": "timeout.com",
  "type": "article",
  "description":
      "From traditional tonkotsu to innovative fusion bowls, discover Tokyo's finest ramen destinations.",
};

const List<String> availableCategories = [
  "Food",
  "Travel",
  "Events",
  "Education",
  "Miscellaneous"
];

const List<String> recentTags = [
  "must-try",
  "tokyo",
  "foodie",
  "weekend-plans"
];

const List<String> suggestedTags = [
  "ramen",
  "japanese-cuisine",
  "restaurant-guide",
  "local-favorites"
];

// Categories for filter chips, etc.
const List<String> categories = [
  'All',
  'Travel',
  'Food',
  'Events',
  'Education',
  'Miscellaneous',
];

const Map<String, int> categoryCounts = {
  'All': 24,
  'Travel': 8,
  'Food': 6,
  'Events': 4,
  'Education': 3,
  'Miscellaneous': 3,
};

// Content list for HomeFeed, Search, etc.
List<Map<String, dynamic>> getContentList() {
  return [
    {
      "id": 1,
      "title": "Best Rooftop Restaurants in Tokyo",
      "description":
          "Discover amazing dining experiences with stunning city views. Perfect for romantic dinners and special occasions.",
      "category": "Food",
      "imageUrl":
          "https://images.pexels.com/photos/1581384/pexels-photo-1581384.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "saveDate": DateTime.now().subtract(const Duration(hours: 2)),
      "metadata": {
        "restaurant": "Sky Lounge Tokyo",
        "rating": 4.8,
        "priceRange": "\$\$\$",
        "cuisine": "Japanese Fusion"
      }
    },
    {
      "id": 2,
      "title": "Hidden Temples of Kyoto Walking Tour",
      "description":
          "Explore ancient temples away from tourist crowds. A spiritual journey through Japan's cultural heritage.",
      "category": "Travel",
      "imageUrl":
          "https://images.pexels.com/photos/161401/fushimi-inari-taisha-shrine-kyoto-japan-temple-161401.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "saveDate": DateTime.now().subtract(const Duration(hours: 5)),
      "metadata": {
        "location": "Kyoto, Japan",
        "weather": "22°C",
        "rating": 4.9,
        "duration": "4 hours"
      }
    },
    {
      "id": 3,
      "title": "Flutter Developer Conference 2024",
      "description":
          "Join the biggest Flutter community event of the year. Learn from Google engineers and community experts.",
      "category": "Events",
      "imageUrl":
          "https://images.pexels.com/photos/1181406/pexels-photo-1181406.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "saveDate": DateTime.now().subtract(const Duration(days: 1)),
      "metadata": {
        "eventDate": DateTime(2024, 10, 15),
        "venue": "Google Campus, Mountain View",
        "price": "\$299",
        "attendees": "2000+"
      }
    },
    {
      "id": 4,
      "title": "Machine Learning Fundamentals Course",
      "description":
          "Complete beginner-friendly course covering neural networks, deep learning, and practical applications.",
      "category": "Education",
      "imageUrl":
          "https://images.pexels.com/photos/8386440/pexels-photo-8386440.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "saveDate": DateTime.now().subtract(const Duration(days: 2)),
      "metadata": {
        "platform": "Coursera",
        "duration": "6 weeks",
        "level": "Beginner",
        "certificate": "Yes"
      }
    },
    {
      "id": 5,
      "title": "Authentic Ramen Recipe Collection",
      "description":
          "Master the art of making traditional Japanese ramen at home. Includes tonkotsu, miso, and shoyu varieties.",
      "category": "Food",
      "imageUrl":
          "https://images.pexels.com/photos/1907228/pexels-photo-1907228.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "saveDate": DateTime.now().subtract(const Duration(days: 3)),
      "metadata": {
        "restaurant": "Ramen Master Class",
        "rating": 4.7,
        "difficulty": "Intermediate",
        "cookTime": "3 hours"
      }
    },
    {
      "id": 6,
      "title": "Sustainable Travel Guide for Southeast Asia",
      "description":
          "Eco-friendly travel tips and destinations that support local communities while preserving natural beauty.",
      "category": "Travel",
      "imageUrl":
          "https://images.pexels.com/photos/1450353/pexels-photo-1450353.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "saveDate": DateTime.now().subtract(const Duration(days: 4)),
      "metadata": {
        "location": "Southeast Asia",
        "weather": "28°C",
        "rating": 4.6,
        "budget": "\$50/day"
      }
    },
  ];
}

// Categories for ContentCategories screen
List<Map<String, dynamic>> getCategoryList() {
  return [
    {
      "id": 1,
      "name": "Travel",
      "itemCount": 24,
      "color": const Color(0xFF3B82F6),
      "thumbnail":
          "https://images.unsplash.com/photo-1488646953014-85cb44e25828?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
      "recentItems": [
        "Paris City Guide",
        "Best Cafes in Tokyo",
        "Mountain Hiking Tips"
      ],
      "hasNotifications": true,
    },
    {
      "id": 2,
      "name": "Food",
      "itemCount": 18,
      "color": const Color(0xFF059669),
      "thumbnail":
          "https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "recentItems": [
        "Homemade Pizza Recipe",
        "Best Restaurants NYC",
        "Healthy Meal Prep"
      ],
      "hasNotifications": false,
    },
    {
      "id": 3,
      "name": "Events",
      "itemCount": 12,
      "color": const Color(0xFFD97706),
      "thumbnail":
          "https://images.pixabay.com/photo/2016/11/23/15/48/audience-1853662_1280.jpg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "recentItems": [
        "Tech Conference 2024",
        "Music Festival Tickets",
        "Art Gallery Opening"
      ],
      "hasNotifications": true,
    },
    {
      "id": 4,
      "name": "Education",
      "itemCount": 31,
      "color": const Color(0xFF8B5CF6),
      "thumbnail":
          "https://images.unsplash.com/photo-1481627834876-b7833e8f5570?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
      "recentItems": [
        "Flutter Tutorial",
        "Machine Learning Course",
        "Design Principles"
      ],
      "hasNotifications": false,
    },
    {
      "id": 5,
      "name": "Miscellaneous",
      "itemCount": 7,
      "color": const Color(0xFF64748B),
      "thumbnail":
          "https://images.pexels.com/photos/1181467/pexels-photo-1181467.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "recentItems": ["Funny Memes", "Life Hacks", "Random Articles"],
      "hasNotifications": false,
    },
  ];
}

// Custom tags for ContentCategories
List<Map<String, dynamic>> getCustomTags() {
  return [
    {
      "id": 1,
      "name": "Work",
      "itemCount": 15,
      "color": const Color(0xFF059669),
    },
    {
      "id": 2,
      "name": "Personal",
      "itemCount": 8,
      "color": const Color(0xFFEC4899),
    },
    {
      "id": 3,
      "name": "Inspiration",
      "itemCount": 22,
      "color": const Color(0xFF8B5CF6),
    },
    {
      "id": 4,
      "name": "Shopping",
      "itemCount": 5,
      "color": const Color(0xFFF97316),
    },
  ];
}

// Content detail mock data
Map<String, dynamic> getContentDetailData() {
  return {
    "id": 1,
    "title": "Hidden Gems of Santorini: Secret Beaches and Local Tavernas",
    "description":
        "Discover the untouched beauty of Santorini beyond the crowded tourist spots. From secluded beaches to authentic Greek tavernas, explore the island like a local.",
    "category": "Travel",
    "type": "image",
    "thumbnail":
        "https://images.pexels.com/photos/1285625/pexels-photo-1285625.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
    "saveDate": DateTime.now().subtract(const Duration(days: 3)),
    "tags": ["Greece", "Travel", "Beach", "Hidden Gems"],
    "notes":
        "Perfect for our summer vacation! Remember to check the weather before visiting the beaches.",
    "metadata": {
      "address": "Santorini, Cyclades, Greece",
      "weather": "Sunny, 28°C",
      "crowdLevel": "Low to Moderate",
      "rating": 4.8,
      "coordinates": {"lat": 36.3932, "lng": 25.4615}
    }
  };
}

// Related content for ContentDetailView
List<Map<String, dynamic>> getRelatedContent() {
  return [
    {
      "id": 2,
      "title": "Best Greek Islands for First-Time Visitors",
      "category": "Travel",
      "thumbnail":
          "https://images.pexels.com/photos/1010657/pexels-photo-1010657.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "saveDate": DateTime.now().subtract(const Duration(days: 7)),
    },
    {
      "id": 3,
      "title": "Traditional Greek Cuisine: Must-Try Dishes",
      "category": "Food",
      "thumbnail":
          "https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "saveDate": DateTime.now().subtract(const Duration(days: 5)),
    },
    {
      "id": 4,
      "title": "Mediterranean Photography Workshop",
      "category": "Events",
      "thumbnail":
          "https://images.pexels.com/photos/1264210/pexels-photo-1264210.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "saveDate": DateTime.now().subtract(const Duration(days: 2)),
    },
  ];
}
