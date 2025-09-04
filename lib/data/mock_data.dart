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

List<Map<String, dynamic>> getEventVlogExpectedOutput() => [
      {
        "title": "Tech Conference 2024",
        "description":
            "Join the biggest Flutter community event of the year. Learn from Google engineers and community experts.",
        "imageUrl":
            "https://images.pexels.com/photos/1181406/pexels-photo-1181406.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
        "videoUrl": "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
        "categories": ["Events", "Education", "Technology"],
        "tags": ["tech", "conference", "flutter", "development", "2024"],
        "mapUrl":
            "https://maps.google.com/?q=Google%20Campus%20Mountain%20View",
        "metadata": {
          "eventDate": DateTime(2024, 10, 15),
          "timings": "9:00 AM - 5:00 PM",
          "venue": "Google Campus, Mountain View",
          "price": "\$299",
          "attendees": "2000+",
          "registrationLink": "https://example.com/register",
          "Petfriendly": "true",
          "speakers": [
            "John Doe - Google Engineer",
            "Jane Smith - Flutter Community Lead"
          ],
          "schedule": [
            {"time": "9:00 AM", "activity": "Opening Keynote"},
            {"time": "10:00 AM", "activity": "Flutter Basics Workshop"},
            {"time": "11:30 AM", "activity": "Networking Break"},
            {"time": "12:00 PM", "activity": "Advanced State Management"},
            {"time": "1:00 PM", "activity": "Lunch Break"},
            {"time": "2:00 PM", "activity": "Building for Web with Flutter"},
            {"time": "3:30 PM", "activity": "Closing Remarks"}
          ],
          "parkingInfo":
              "Parking available at Google Campus parking lot. \$10 flat rate.",
          "publicTransport":
              "Accessible via Caltrain (Mountain View Station) and VTA buses.",
          "accommodation":
              "Partner hotels offering discounts for attendees. See website for details."
        },
        "highlights": [
          "Keynote by Google engineers",
          "Hands-on Flutter workshops",
          "Networking with industry professionals",
          "Exclusive swag for attendees"
        ],
        "tips": [
          "Register early to secure"
              " your spot as seats are limited"
              "Bring a laptop for workshops",
          "Network during breaks to make connections",
          "Check the schedule in advance to plan your day"
        ],
        "offersAndDiscounts": [
          "Early bird registration discount of 20% until August 31",
          "Group discounts available for teams of 5 or more",
          "Student discounts with valid ID"
        ],
        "packingList": [
          "Laptop and charger",
          "Notebook and pen",
          "Business cards for networking",
          "Comfortable clothing and shoes",
          "Reusable water bottle"
        ],
        "freebies": [
          "Exclusive conference swag bag",
          "Access to recorded sessions post-event",
          "Discount codes for Flutter courses"
        ],
        "foodArangements": [
          "Lunch provided with vegetarian and vegan options",
          "Coffee and snacks available throughout the day",
          "Nearby restaurants for dinner plans"
        ],
        "toilets": [
          "Restrooms available on each floor of the venue",
          "Accessible restrooms for individuals with disabilities"
        ],
        "PlayArea": [
          "Designated play area for children with supervision",
          "Family-friendly activities during breaks"
        ],
        "DressCode": [
          "Casual",
          "Smart casual",
          "Business casual",
        ],
      },
    ];

List<Map<String, dynamic>> getTravelVlogExpectedOutput() => [
      {
        "title": "Sydney Opera House",
        "description":
            "An iconic architectural masterpiece and a must-visit landmark in Sydney, Australia. Explore its unique design and vibrant cultural scene.",
        "imageUrl":
            "https://images.unsplash.com/photo-1506744038136a-61c3a476d9a5?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
        "videoUrl": "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
        "categories": ["Travel", "Culture"],
        "tags": [
          "sydney",
          "opera house",
          "landmark",
          "architecture",
          "australia"
        ],
        "mapUrl": "https://maps.google.com/?q=Sydney%20Opera%20House",
        "metadata": {
          "address": "Bennelong Point, Sydney NSW 2000, Australia",
          "phone": "+61 2 9250 7111",
          "website": "https://www.sydneyoperahouse.com",
          "hours": "9am - 5pm daily",
          "rating": 4.7,
          "priceRange": "\$\$",
          "tourOptions": true,
          "accessibility": true,
          "parking": true,
          "publicTransport": true,
          "familyFriendly": true,
          "wheelchairAccessible": true,
          "guidedTours": true,
          "eventSchedule": true,
          "cafeOnSite": true,
          "giftShop": true,
          "photoOpportunities": true,
          "historicalSignificance": true,
          "architecturalStyle": "Expressionist",
          "petFriendly": false,
          "kidsActivities": true
        },
        "kidsAttractions": [
          "Interactive exhibits",
          "Family-friendly tours",
          "Outdoor play areas"
        ],
        "Activities": {
          "guidedTours": true,
          "livePerformances": true,
          "exhibitions": true,
          "workshops": true,
          "dining": true,
          "shopping": true,
          "photography": true,
          "specialEvents": true,
          "familyActivities": true,
          "culturalExperiences": true,
        },
        "highlights": [
          "Stunning harbor views",
          "World-class performances",
          "Guided tours available",
          "Iconic architecture"
        ],
        "tips": [
          "Book tickets in advance for popular shows",
          "Visit during sunset for beautiful photos",
          "Explore the nearby Royal Botanic Garden",
          "Check the schedule for free events",
          "Wear comfortable shoes for walking"
        ],
        "bestTimeToVisit":
            "September to November and March to May for mild weather and fewer crowds",
        "localCuisine": [
          "Try local seafood dishes at nearby restaurants",
          "Experience a traditional Aussie BBQ",
          "Visit the Opera Bar for drinks with a view"
        ],
        "events": [
          "Sydney Festival in January",
          "Vivid Sydney light festival in May-June",
          "New Year's Eve fireworks display"
        ],
        "transportation": [
          "Accessible via train, bus, and ferry",
          "Parking available at nearby facilities",
          "Consider walking or cycling to explore the area"
        ],
        "localAttractions": [
          {
            "name": "Sydney Harbour",
            "mapUrl": "https://maps.google.com/?q=Sydney%20Harbour"
          },
          {
            "name": "Royal Botanic Garden",
            "mapUrl":
                "https://maps.google.com/?q=Royal%20Botanic%20Garden%20Sydney"
          },
          {
            "name": "The Rocks Historic Area",
            "mapUrl": "https://maps.google.com/?q=The%20Rocks%20Sydney"
          }
        ],
        "packingList": [
          "Comfortable walking shoes",
          "Sunscreen and hat",
          "Lightweight clothing for summer",
          "Rain jacket for unpredictable weather",
          "Camera for capturing memories"
        ],
        "localEvents": [
          "Sydney Mardi Gras in February-March",
          "Sydney Film Festival in June",
          "Sculpture by the Sea exhibition in October-November"
        ],
        "offersAndDiscounts": [
          "Check the Opera House website for special offers",
          "Look for combo tickets with other local attractions",
          "Student and senior discounts available"
        ],
      }
    ];

List<Map<String, dynamic>> getFoodVlogExepctedOutput() => [
      {
        "title": "Kirribilli Cafe, Kirribilli",
        "description":
            "A charming cafe with stunning views of the Sydney Opera House and Harbour Bridge. Perfect for breakfast or brunch.",
        "imageUrl":
            "https://images.unsplash.com/photo-1506744038136a-61c3a476d9a5?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
        "videoUrl": "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
        "categories": ["Food", "Travel"],
        "tags": ["cafe", "breakfast", "brunch", "views", "sydney"],
        "mapUrl": "https://maps.google.com/?q=Kirribilli%20Cafe",
        "metadata": {
          "address": "1 Harbour St, Kirribilli NSW 2061, Australia",
          "phone": "+61 2 9955 1234",
          "website": "https://www.kirribillicafe.com.au",
          "hours": "7am - 3pm daily",
          "rating": 4.5,
          "priceRange": "\$\$",
          "cuisine": "Australian",
          "veganOptions": true,
          "glutenFreeOptions": false,
          "petFriendly": true,
          "outdoorSeating": true,
          "reservations": false,
          "familyFriendly": true,
          "wheelchairAccessible": true,
        },
        "typeOfFood": {
          "breakfast": true,
          "lunch": true,
          "dinner": false,
          "dessert": false,
          "drinks": true
        },
        "offers": {
          "happyHour": false,
          "lunchSpecials": true,
          "weekendBrunch": true,
          "liveMusic": false
        },
        "ambience": {
          "casual": true,
          "romantic": false,
          "familyFriendly": true,
          "quiet": false,
          "trendy": true
        },
        "tasteReviews": [
          "Amazing avocado smash and flat white",
          "Best eggs benedict in Sydney",
          "Fresh, flavorful ingredients",
          "Generous portions and great value"
        ],
        "highlights": [
          "Stunning harbour views",
          "Fresh, locally sourced ingredients",
          "Friendly, attentive service",
          "Cozy indoor and outdoor seating"
        ],
        "tips": [
          "Arrive early on weekends to avoid wait times",
          "Try the avocado smash or eggs benedict",
          "Ask for a table by the window for the best views",
          "Check their website for seasonal specials"
        ],
        "culturalNotes": [
          "Tipping is not customary in Australia, but appreciated for exceptional service",
          "Casual dress code, but smart casual is recommended",
          "Reservations are not accepted, so plan accordingly",
          "Public transport options available nearby"
        ]
      },
    ];

List<Map<String, dynamic>> getRecipeVideoExpectedOutput() => [
      {
        "title": "Classic Spaghetti Carbonara",
        "description":
            "Learn how to make authentic Italian spaghetti carbonara with this easy-to-follow recipe. Perfect for a quick and delicious meal.",
        "imageUrl":
            "https://images.unsplash.com/photo-1603133872871-3a1f4b8f5f3e?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
        "videoUrl": "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
        "categories": ["Food", "Recipes"],
        "tags": ["spaghetti", "carbonara", "italian", "pasta", "recipe"],
        "metadata": {
          "prepTime": "10 mins",
          "cookTime": "20 mins",
          "totalTime": "30 mins",
          "servings": 4,
          "difficulty": "Easy",
          "cuisine": "Italian",
          "course": "Main Course",
          "dietaryInfo": ["Gluten"],
          "ingredients": [
            "200g spaghetti",
            "100g pancetta",
            "2 large eggs",
            "50g pecorino cheese, grated",
            "50g parmesan cheese, grated",
            "2 cloves garlic, peeled and crushed",
            "Salt and black pepper to taste",
            "Fresh parsley, chopped (optional)"
          ],
          "instructions": [
            "Cook the spaghetti in a large pot of boiling salted water until al dente.",
            "Meanwhile, fry the pancetta with the garlic until crispy. Remove garlic and discard.",
            "In a bowl, beat the eggs and mix in the cheeses. Season with a little black pepper.",
            "Drain the pasta and return to the pot. Quickly mix in the pancetta and egg mixture.",
            "Toss everything together until creamy. Serve immediately with extra cheese and parsley."
          ],
          "nutrition": {
            "calories": "400",
            "protein": "20g",
            "carbohydrates": "50g",
            "fat": "15g"
          },
          "highlights": [
            "Authentic Italian recipe",
            "Quick and easy to prepare",
            "Creamy and flavorful sauce"
          ],
          "tips": [
            "Use fresh eggs for the best flavor",
            "Pecorino cheese adds a sharp, tangy flavor",
          ],
          "variations": [
            "Add peas or mushrooms for extra texture",
            "Use guanciale instead of pancetta for a traditional touch"
          ],
          "servingSuggestions": [
            "Serve with a simple green salad",
            "Pair with a glass of white wine"
          ]
        }
      }
    ];

List<Map<String, dynamic>> getCommonVlogExpectedOutput() => [
      {
        "title": "Exploring the City",
        "description":
            "Join me as I explore the vibrant city life, from bustling markets to serene parks. Discover hidden gems and local favorites.",
        "imageUrl":
            "https://images.unsplash.com/photo-1506744038136a-61c3a476d9a5?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
        "videoUrl": "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
        "categories": ["Travel", "Lifestyle"],
        "tags": ["city", "exploration", "travel", "adventure", "vlog"],
        "metadata": {
          "location": "New York City",
          "date": DateTime(2024, 5, 20),
          "duration": "15 mins",
          "equipment": ["Camera", "Tripod", "Microphone"],
          "highlights": [
            "Visiting Central Park",
            "Exploring local markets",
            "Trying street food"
          ],
          "tips": [
            "Wear comfortable shoes for walking",
            "Bring a map or use a navigation app",
            "Stay hydrated and take breaks"
          ],
          "bestTimeToVisit":
              "Spring and Fall for pleasant weather and fewer crowds",
          "localCuisine": [
            "Try iconic dishes like New York-style pizza and bagels",
            "Explore diverse food options in different neighborhoods"
          ],
          "transportation": [
            "Use the subway for quick and affordable travel",
            "Consider walking to explore hidden gems"
          ],
          "localAttractions": [
            {
              "name": "Statue of Liberty",
              "mapUrl": "https://maps.google.com/?q=Statue%20of%20Liberty"
            },
            {
              "name": "Times Square",
              "mapUrl": "https://maps.google.com/?q=Times%20Square"
            },
            {
              "name": "Brooklyn Bridge",
              "mapUrl": "https://maps.google.com/?q=Brooklyn%20Bridge"
            }
          ],
          "packingList": [
            "Comfortable walking shoes",
            "Camera for capturing memories",
            "Sunscreen and hat",
            "Reusable water bottle"
          ]
        }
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
  "Comedy",
  "Health",
  "Technology",
  "Lifestyle",
  "Finance",
  "Art",
  "Science",
  "Sports",
  "Music",
  "History",
  "Nature",
  "Culture",
  "Business",
  "Photography",
  "DIY",
  "Gaming",
  "Movies",
  "Books",
  "Fashion",
  "Fitness",
  "Wellness",
  "Environment",
  "Politics",
  "Relationships",
  "Parenting",
  "Career",
  "Productivity",
  "Self-Improvement",
  "Travel Tips",
  "Foodie",
  "Recipes",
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
  "Food",
  "Recipes",
  "Travel",
  "Events",
  "Education",
  "Comedy",
  "Health",
  "Technology",
  "Lifestyle",
  "Finance",
  "Art",
  "Science",
  "Sports",
  "Music",
  "History",
  "Nature",
  "Culture",
  "Business",
  "Photography",
  "DIY",
  "Gaming",
  "Movies",
  "Books",
  "Fashion",
  "Fitness",
  "Wellness",
  "Environment",
  "Politics",
  "Relationships",
  "Parenting",
  "Career",
  "Productivity",
  "Self-Improvement",
  "Travel Tips",
  "Foodie",
  "Miscellaneous"
];

const Map<String, int> categoryCounts = {
  'All': 24,
  'Travel': 8,
  'Food': 6,
  'Events': 4,
  'Education': 3,
  'Miscellaneous': 3,
  'Health': 2,
  'Technology': 2,
  'Lifestyle': 1,
  'Finance': 1,
  'Art': 1,
  'Science': 1,
  'Sports': 1,
  'Music': 1,
  'History': 1,
  'Nature': 1,
  'Culture': 1,
  'Business': 1,
  'Photography': 1,
  'DIY': 1,
  'Gaming': 1,
  'Movies': 1,
  'Books': 1,
  'Fashion': 1,
  'Fitness': 1,
  'Wellness': 1,
  'Environment': 1,
  'Politics': 1,
  'Relationships': 1,
  'Parenting': 1,
  'Career': 1,
  'Productivity': 1,
  'Self-Improvement': 1,
  'Travel Tips': 1,
  'Foodie': 1,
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
