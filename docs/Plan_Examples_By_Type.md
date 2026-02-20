# SaveItAI - Plan Examples by Type

This document provides example API responses for different plan types, showing how the simplified MediaContent-based approach works for various scenarios.

---

## 1. Day Trip Plan

**User Request:** "Plan a day trip to wine country"

```json
{
  "conversationId": "conv-001",
  "message": "Here's a perfect day trip to wine country using your saved spots!",
  "plan": {
    "id": "plan-daytrip-001",
    "title": "Wine Country Day Trip",
    "planType": "daytrip",
    "description": "A scenic drive through Napa Valley with wine tasting and great food",
    "startDate": "2026-02-21",
    "context": {
      "location": { "name": "Napa Valley, CA", "latitude": 38.2975, "longitude": -122.2869 },
      "weather": { "summary": "Sunny, 72°F", "condition": "sunny", "high": 72, "low": 55 },
      "budget": { "min": 150, "max": 250, "currency": "USD" }
    },
    "blocks": [
      {
        "id": "block-1",
        "blockType": "instruction",
        "sequence": 1,
        "instruction": "Start your wine country adventure from San Francisco",
        "icon": "🚗",
        "timeSlot": { "date": "2026-02-21", "startTime": "8:00 AM" }
      },
      {
        "id": "block-2",
        "blockType": "activity",
        "sequence": 2,
        "mediaContentId": "mc-wine-001",
        "mediaContent": {
          "id": "mc-wine-001",
          "title": "Domaine Carneros",
          "description": "Beautiful château with sparkling wines and vineyard views",
          "imageUrl": "https://example.com/domaine.jpg",
          "city": "Napa",
          "contentType": "TRAVEL",
          "categories": ["Travel", "Wine"],
          "location": { "type": "Point", "coordinates": [-122.3654, 38.2312] },
          "isFavorite": true,
          "metadata": { "priceRange": "$30-50", "reservationRequired": true }
        },
        "timeSlot": { "date": "2026-02-21", "startTime": "10:00 AM", "duration": "1.5 hrs" },
        "planProperties": { "reservationTime": "10:00 AM", "note": "Try the Brut Rosé" },
        "travelTime": "1 hr 15 min",
        "travelMode": "car",
        "distanceKm": 85.5
      },
      {
        "id": "block-3",
        "blockType": "activity",
        "sequence": 3,
        "mediaContentId": "mc-food-001",
        "mediaContent": {
          "id": "mc-food-001",
          "title": "Bistro Don Giovanni",
          "description": "Italian cuisine with wood-fired pizzas and vineyard views",
          "imageUrl": "https://example.com/bistro.jpg",
          "city": "Napa",
          "contentType": "FOOD",
          "categories": ["Food", "Italian"],
          "location": { "type": "Point", "coordinates": [-122.3198, 38.3012] },
          "isFavorite": true
        },
        "timeSlot": { "date": "2026-02-21", "startTime": "12:30 PM", "duration": "1.5 hrs" },
        "planProperties": { "reservationTime": "12:30 PM" },
        "travelTime": "20 min",
        "travelMode": "car",
        "distanceKm": 12.3
      },
      {
        "id": "block-4",
        "blockType": "note",
        "sequence": 4,
        "instruction": "Pace yourself with wine tasting - you're driving! Consider a designated driver or wine tour service.",
        "icon": "💡"
      },
      {
        "id": "block-5",
        "blockType": "activity",
        "sequence": 5,
        "mediaContentId": "mc-wine-002",
        "mediaContent": {
          "id": "mc-wine-002",
          "title": "Sterling Vineyards",
          "description": "Aerial tram to hilltop winery with panoramic views",
          "imageUrl": "https://example.com/sterling.jpg",
          "city": "Calistoga",
          "contentType": "TRAVEL",
          "categories": ["Travel", "Wine"],
          "location": { "type": "Point", "coordinates": [-122.5798, 38.5712] },
          "isFavorite": false
        },
        "timeSlot": { "date": "2026-02-21", "startTime": "3:00 PM", "duration": "2 hrs" },
        "planProperties": { "note": "Don't miss the aerial tram ride!" },
        "travelTime": "35 min",
        "travelMode": "car",
        "distanceKm": 28.7
      },
      {
        "id": "block-6",
        "blockType": "transition",
        "sequence": 6,
        "instruction": "Head back to San Francisco via scenic Route 29",
        "icon": "🚗",
        "travelTime": "1 hr 30 min",
        "travelMode": "car",
        "distanceKm": 95.0
      }
    ]
  }
}
```

---

## 2. Dinner Night Plan

**User Request:** "Plan a romantic dinner night"

```json
{
  "conversationId": "conv-002",
  "message": "I've planned a romantic dinner night with pre-dinner drinks and a dessert spot!",
  "plan": {
    "id": "plan-dinner-001",
    "title": "Romantic Dinner Night",
    "planType": "dinner",
    "description": "An evening of fine dining with cocktails and dessert",
    "startDate": "2026-02-21",
    "context": {
      "location": { "name": "San Francisco, CA", "latitude": 37.7749, "longitude": -122.4194 },
      "weather": { "summary": "Clear, 58°F", "condition": "clear" },
      "budget": { "min": 200, "max": 350, "currency": "USD" }
    },
    "properties": {
      "occasion": "date night",
      "dressCode": "smart casual"
    },
    "blocks": [
      {
        "id": "block-1",
        "blockType": "instruction",
        "sequence": 1,
        "instruction": "Start your evening with pre-dinner cocktails",
        "icon": "🍸",
        "timeSlot": { "date": "2026-02-21", "startTime": "6:00 PM" }
      },
      {
        "id": "block-2",
        "blockType": "activity",
        "sequence": 2,
        "mediaContentId": "mc-bar-001",
        "mediaContent": {
          "id": "mc-bar-001",
          "title": "Trick Dog",
          "description": "Award-winning cocktail bar with creative drinks",
          "imageUrl": "https://example.com/trickdog.jpg",
          "city": "San Francisco",
          "contentType": "FOOD",
          "categories": ["Food", "Bar", "Cocktails"],
          "location": { "type": "Point", "coordinates": [-122.4214, 37.7612] },
          "isFavorite": true
        },
        "timeSlot": { "date": "2026-02-21", "startTime": "6:00 PM", "duration": "1 hr" },
        "planProperties": { "note": "Try their seasonal menu cocktails" }
      },
      {
        "id": "block-3",
        "blockType": "activity",
        "sequence": 3,
        "mediaContentId": "mc-restaurant-001",
        "mediaContent": {
          "id": "mc-restaurant-001",
          "title": "Foreign Cinema",
          "description": "California-Mediterranean cuisine with outdoor movies",
          "imageUrl": "https://example.com/foreigncinema.jpg",
          "city": "San Francisco",
          "contentType": "FOOD",
          "categories": ["Food", "Fine Dining", "Romantic"],
          "location": { "type": "Point", "coordinates": [-122.4189, 37.7598] },
          "isFavorite": true,
          "metadata": { "priceRange": "$$$", "rating": 4.5 }
        },
        "timeSlot": { "date": "2026-02-21", "startTime": "7:30 PM", "duration": "2 hrs" },
        "planProperties": {
          "reservationTime": "7:30 PM",
          "note": "Request patio seating for movie views",
          "recommendedDishes": ["Grilled Lamb", "Oysters"]
        },
        "travelTime": "5 min walk",
        "travelMode": "walk",
        "distanceKm": 0.4
      },
      {
        "id": "block-4",
        "blockType": "note",
        "sequence": 4,
        "instruction": "They project classic films on the patio - a perfect romantic touch!",
        "icon": "🎬"
      },
      {
        "id": "block-5",
        "blockType": "activity",
        "sequence": 5,
        "mediaContentId": "mc-dessert-001",
        "mediaContent": {
          "id": "mc-dessert-001",
          "title": "Tartine Manufactory",
          "description": "Artisanal bakery with amazing pastries and desserts",
          "imageUrl": "https://example.com/tartine.jpg",
          "city": "San Francisco",
          "contentType": "FOOD",
          "categories": ["Food", "Bakery", "Dessert"],
          "location": { "type": "Point", "coordinates": [-122.4123, 37.7612] },
          "isFavorite": false
        },
        "timeSlot": { "date": "2026-02-21", "startTime": "9:45 PM", "duration": "45 min" },
        "planProperties": { "note": "Try the chocolate croissant or fruit tart" },
        "travelTime": "8 min walk",
        "travelMode": "walk",
        "distanceKm": 0.6
      }
    ]
  }
}
```

---

## 3. Workout Routine Plan

**User Request:** "Create a workout routine for me"

```json
{
  "conversationId": "conv-003",
  "message": "Here's a workout routine using your saved fitness content!",
  "plan": {
    "id": "plan-workout-001",
    "title": "Morning Strength & Cardio",
    "planType": "workout",
    "description": "A balanced workout combining strength training and cardio",
    "startDate": "2026-02-21",
    "context": {
      "budget": { "label": "Free (home workout)" }
    },
    "properties": {
      "duration": "60 minutes",
      "difficulty": "intermediate",
      "equipment": ["dumbbells", "yoga mat", "resistance bands"],
      "targetMuscles": ["full body"],
      "caloriesBurned": 400
    },
    "items": [
      { "id": "equip-1", "name": "Dumbbells (15-20 lbs)", "isCompleted": false },
      { "id": "equip-2", "name": "Yoga mat", "isCompleted": false },
      { "id": "equip-3", "name": "Water bottle", "isCompleted": false },
      { "id": "equip-4", "name": "Resistance bands", "isCompleted": false }
    ],
    "blocks": [
      {
        "id": "block-1",
        "blockType": "instruction",
        "sequence": 1,
        "instruction": "Start with a 5-minute warm-up: jumping jacks, arm circles, leg swings",
        "icon": "🔥",
        "timeSlot": { "startTime": "7:00 AM", "duration": "5 min" }
      },
      {
        "id": "block-2",
        "blockType": "activity",
        "sequence": 2,
        "mediaContentId": "mc-workout-001",
        "mediaContent": {
          "id": "mc-workout-001",
          "title": "HIIT Cardio Blast",
          "description": "20-minute high-intensity interval training",
          "imageUrl": "https://example.com/hiit.jpg",
          "contentType": "OTHER",
          "categories": ["Fitness", "HIIT", "Cardio"],
          "sourceUrl": "https://youtube.com/watch?v=abc123",
          "isFavorite": true,
          "metadata": {
            "duration": "20 min",
            "difficulty": "intermediate",
            "instructor": "Sydney Cummings"
          }
        },
        "timeSlot": { "startTime": "7:05 AM", "duration": "20 min" },
        "planProperties": {
          "sets": 4,
          "restBetweenSets": "30 sec",
          "note": "Follow along with the video"
        }
      },
      {
        "id": "block-3",
        "blockType": "note",
        "sequence": 3,
        "instruction": "Rest for 2 minutes and hydrate before strength training",
        "icon": "💧"
      },
      {
        "id": "block-4",
        "blockType": "activity",
        "sequence": 4,
        "mediaContentId": "mc-workout-002",
        "mediaContent": {
          "id": "mc-workout-002",
          "title": "Upper Body Dumbbell Workout",
          "description": "Targeted strength training for arms, chest, and back",
          "imageUrl": "https://example.com/upperbody.jpg",
          "contentType": "OTHER",
          "categories": ["Fitness", "Strength", "Upper Body"],
          "sourceUrl": "https://youtube.com/watch?v=def456",
          "isFavorite": true,
          "metadata": {
            "duration": "25 min",
            "equipment": ["dumbbells"],
            "targetMuscles": ["biceps", "triceps", "chest", "back"]
          }
        },
        "timeSlot": { "startTime": "7:27 AM", "duration": "25 min" },
        "planProperties": {
          "exercises": [
            { "name": "Bicep Curls", "sets": 3, "reps": "12" },
            { "name": "Tricep Dips", "sets": 3, "reps": "15" },
            { "name": "Push-ups", "sets": 3, "reps": "10-15" },
            { "name": "Dumbbell Rows", "sets": 3, "reps": "12 each arm" }
          ]
        }
      },
      {
        "id": "block-5",
        "blockType": "activity",
        "sequence": 5,
        "mediaContentId": "mc-workout-003",
        "mediaContent": {
          "id": "mc-workout-003",
          "title": "10-Minute Cool Down Stretch",
          "description": "Relaxing stretches to prevent soreness",
          "imageUrl": "https://example.com/stretch.jpg",
          "contentType": "OTHER",
          "categories": ["Fitness", "Stretching", "Recovery"],
          "sourceUrl": "https://youtube.com/watch?v=ghi789",
          "isFavorite": false
        },
        "timeSlot": { "startTime": "7:52 AM", "duration": "10 min" },
        "planProperties": { "note": "Focus on deep breathing" }
      },
      {
        "id": "block-6",
        "blockType": "instruction",
        "sequence": 6,
        "instruction": "Great job! Remember to hydrate and have a protein-rich breakfast within 30 minutes",
        "icon": "✅"
      }
    ]
  }
}
```

---

## 4. Weekend Trip Plan (Multi-Day)

**User Request:** "Plan my weekend getaway"

```json
{
  "conversationId": "conv-004",
  "message": "Here's your perfect weekend getaway to Carmel-by-the-Sea!",
  "plan": {
    "id": "plan-weekend-001",
    "title": "Carmel Weekend Escape",
    "planType": "weekend",
    "description": "A relaxing 2-day trip to the beautiful Monterey Peninsula",
    "startDate": "2026-02-21",
    "endDate": "2026-02-22",
    "context": {
      "location": { "name": "Carmel-by-the-Sea, CA", "latitude": 36.5552, "longitude": -121.9233 },
      "weather": { "summary": "Mostly sunny, 62°F", "condition": "partly_cloudy", "high": 65, "low": 48 },
      "budget": { "min": 400, "max": 600, "currency": "USD" }
    },
    "items": [
      { "id": "pack-1", "name": "Comfortable walking shoes", "isCompleted": false },
      { "id": "pack-2", "name": "Light jacket (coastal breeze)", "isCompleted": false },
      { "id": "pack-3", "name": "Camera", "isCompleted": false },
      { "id": "pack-4", "name": "Sunscreen", "isCompleted": false }
    ],
    "blocks": [
      {
        "id": "block-d1-1",
        "blockType": "instruction",
        "sequence": 1,
        "instruction": "Day 1: Start your coastal adventure!",
        "icon": "🌅",
        "timeSlot": { "date": "2026-02-21", "startTime": "8:00 AM" }
      },
      {
        "id": "block-d1-2",
        "blockType": "activity",
        "sequence": 2,
        "mediaContentId": "mc-hotel-001",
        "mediaContent": {
          "id": "mc-hotel-001",
          "title": "Cypress Inn",
          "description": "Charming boutique hotel in downtown Carmel",
          "imageUrl": "https://example.com/cypressinn.jpg",
          "city": "Carmel-by-the-Sea",
          "contentType": "TRAVEL",
          "categories": ["Travel", "Hotel"],
          "location": { "type": "Point", "coordinates": [-121.9221, 36.5546] },
          "isFavorite": true,
          "metadata": { "petFriendly": true, "checkIn": "3:00 PM" }
        },
        "timeSlot": { "date": "2026-02-21", "startTime": "10:30 AM" },
        "planProperties": { "note": "Drop off luggage, explore town before check-in" },
        "travelTime": "2 hrs from SF",
        "travelMode": "car",
        "distanceKm": 185.0
      },
      {
        "id": "block-d1-3",
        "blockType": "activity",
        "sequence": 3,
        "mediaContentId": "mc-beach-001",
        "mediaContent": {
          "id": "mc-beach-001",
          "title": "Carmel Beach",
          "description": "Stunning white sand beach with cypress trees",
          "imageUrl": "https://example.com/carmelbeach.jpg",
          "city": "Carmel-by-the-Sea",
          "contentType": "TRAVEL",
          "categories": ["Travel", "Beach", "Nature"],
          "location": { "type": "Point", "coordinates": [-121.9285, 36.5521] },
          "isFavorite": true
        },
        "timeSlot": { "date": "2026-02-21", "startTime": "11:00 AM", "duration": "1.5 hrs" },
        "planProperties": { "note": "Dogs allowed off-leash!" },
        "travelTime": "5 min walk",
        "travelMode": "walk",
        "distanceKm": 0.4
      },
      {
        "id": "block-d1-4",
        "blockType": "activity",
        "sequence": 4,
        "mediaContentId": "mc-lunch-001",
        "mediaContent": {
          "id": "mc-lunch-001",
          "title": "Dametra Cafe",
          "description": "Mediterranean cuisine with live music",
          "imageUrl": "https://example.com/dametra.jpg",
          "city": "Carmel-by-the-Sea",
          "contentType": "FOOD",
          "categories": ["Food", "Mediterranean"],
          "isFavorite": true
        },
        "timeSlot": { "date": "2026-02-21", "startTime": "1:00 PM", "duration": "1.5 hrs" },
        "planProperties": { "reservationTime": "1:00 PM" },
        "travelTime": "10 min walk",
        "travelMode": "walk"
      },
      {
        "id": "block-d1-5",
        "blockType": "activity",
        "sequence": 5,
        "mediaContentId": "mc-nature-001",
        "mediaContent": {
          "id": "mc-nature-001",
          "title": "Point Lobos State Reserve",
          "description": "Dramatic coastal scenery and wildlife",
          "imageUrl": "https://example.com/pointlobos.jpg",
          "city": "Carmel",
          "contentType": "TRAVEL",
          "categories": ["Travel", "Nature", "Hiking"],
          "location": { "type": "Point", "coordinates": [-121.9504, 36.5168] },
          "isFavorite": true
        },
        "timeSlot": { "date": "2026-02-21", "startTime": "3:00 PM", "duration": "2 hrs" },
        "planProperties": { "note": "Look for sea otters and harbor seals!" },
        "travelTime": "10 min drive",
        "travelMode": "car",
        "distanceKm": 6.5
      },
      {
        "id": "block-d1-6",
        "blockType": "activity",
        "sequence": 6,
        "mediaContentId": "mc-dinner-001",
        "mediaContent": {
          "id": "mc-dinner-001",
          "title": "Casanova Restaurant",
          "description": "Romantic French-Italian cuisine in a cozy cottage",
          "imageUrl": "https://example.com/casanova.jpg",
          "city": "Carmel-by-the-Sea",
          "contentType": "FOOD",
          "categories": ["Food", "Fine Dining", "Romantic"],
          "isFavorite": true,
          "metadata": { "priceRange": "$$$", "dressCode": "smart casual" }
        },
        "timeSlot": { "date": "2026-02-21", "startTime": "7:00 PM", "duration": "2 hrs" },
        "planProperties": { "reservationTime": "7:00 PM" },
        "travelTime": "15 min drive",
        "travelMode": "car"
      },
      {
        "id": "block-d2-1",
        "blockType": "instruction",
        "sequence": 7,
        "instruction": "Day 2: Explore Monterey and head home",
        "icon": "🌊",
        "timeSlot": { "date": "2026-02-22", "startTime": "9:00 AM" }
      },
      {
        "id": "block-d2-2",
        "blockType": "activity",
        "sequence": 8,
        "mediaContentId": "mc-aquarium-001",
        "mediaContent": {
          "id": "mc-aquarium-001",
          "title": "Monterey Bay Aquarium",
          "description": "World-renowned aquarium with amazing exhibits",
          "imageUrl": "https://example.com/aquarium.jpg",
          "city": "Monterey",
          "contentType": "EVENTS",
          "categories": ["Events", "Family", "Educational"],
          "location": { "type": "Point", "coordinates": [-121.9017, 36.6185] },
          "isFavorite": true,
          "metadata": { "ticketPrice": "$50", "duration": "3-4 hrs" }
        },
        "timeSlot": { "date": "2026-02-22", "startTime": "10:00 AM", "duration": "3 hrs" },
        "planProperties": { "note": "Book tickets online to skip the line" },
        "travelTime": "15 min drive",
        "travelMode": "car",
        "distanceKm": 8.2
      },
      {
        "id": "block-d2-3",
        "blockType": "activity",
        "sequence": 9,
        "mediaContentId": "mc-lunch-002",
        "mediaContent": {
          "id": "mc-lunch-002",
          "title": "Old Fisherman's Grotto",
          "description": "Classic seafood on Fisherman's Wharf",
          "imageUrl": "https://example.com/grotto.jpg",
          "city": "Monterey",
          "contentType": "FOOD",
          "categories": ["Food", "Seafood"],
          "isFavorite": false
        },
        "timeSlot": { "date": "2026-02-22", "startTime": "1:30 PM", "duration": "1.5 hrs" },
        "travelTime": "5 min walk",
        "travelMode": "walk"
      },
      {
        "id": "block-d2-4",
        "blockType": "transition",
        "sequence": 10,
        "instruction": "Head back to San Francisco via scenic Highway 1",
        "icon": "🚗",
        "travelTime": "2 hrs 30 min",
        "travelMode": "car",
        "distanceKm": 195.0,
        "timeSlot": { "date": "2026-02-22", "startTime": "3:30 PM" }
      }
    ]
  }
}
```

---

## 5. Recipe/Cooking Plan

**User Request:** "Plan a cooking session with my saved recipes"

```json
{
  "conversationId": "conv-005",
  "message": "Here's a cooking session plan using your saved recipes for a dinner party!",
  "plan": {
    "id": "plan-recipe-001",
    "title": "Italian Dinner Party Prep",
    "planType": "recipe",
    "description": "A 3-course Italian dinner with appetizer, main, and dessert",
    "startDate": "2026-02-21",
    "context": {
      "budget": { "min": 50, "max": 80, "currency": "USD", "label": "Groceries" }
    },
    "properties": {
      "servings": 4,
      "totalPrepTime": "2.5 hours",
      "skillLevel": "intermediate"
    },
    "items": [
      { "id": "ing-1", "name": "Fresh pasta sheets", "quantity": "1 lb", "isCompleted": false },
      { "id": "ing-2", "name": "Ricotta cheese", "quantity": "2 cups", "isCompleted": false },
      { "id": "ing-3", "name": "San Marzano tomatoes", "quantity": "2 cans", "isCompleted": false },
      { "id": "ing-4", "name": "Fresh basil", "quantity": "1 bunch", "isCompleted": false },
      { "id": "ing-5", "name": "Burrata cheese", "quantity": "2 balls", "isCompleted": false },
      { "id": "ing-6", "name": "Ladyfinger cookies", "quantity": "24", "isCompleted": false },
      { "id": "ing-7", "name": "Mascarpone", "quantity": "16 oz", "isCompleted": false },
      { "id": "ing-8", "name": "Espresso", "quantity": "2 cups", "isCompleted": false }
    ],
    "blocks": [
      {
        "id": "block-1",
        "blockType": "instruction",
        "sequence": 1,
        "instruction": "Start with dessert (needs to chill) and work backwards",
        "icon": "👨‍🍳",
        "timeSlot": { "startTime": "3:00 PM" }
      },
      {
        "id": "block-2",
        "blockType": "activity",
        "sequence": 2,
        "mediaContentId": "mc-recipe-001",
        "mediaContent": {
          "id": "mc-recipe-001",
          "title": "Classic Tiramisu",
          "description": "Authentic Italian coffee-flavored dessert",
          "imageUrl": "https://example.com/tiramisu.jpg",
          "contentType": "RECIPE",
          "categories": ["Recipe", "Dessert", "Italian"],
          "sourceUrl": "https://example.com/tiramisu-recipe",
          "isFavorite": true,
          "metadata": {
            "prepTime": "30 min",
            "chillTime": "4 hours",
            "servings": 8,
            "difficulty": "easy"
          }
        },
        "timeSlot": { "startTime": "3:00 PM", "duration": "30 min" },
        "planProperties": {
          "steps": [
            "Brew espresso and let cool",
            "Whip egg yolks with sugar",
            "Fold in mascarpone",
            "Dip ladyfingers and layer",
            "Refrigerate 4+ hours"
          ],
          "note": "Make this first - it needs 4 hours to set!"
        }
      },
      {
        "id": "block-3",
        "blockType": "note",
        "sequence": 3,
        "instruction": "While tiramisu chills, prep the main course",
        "icon": "⏰"
      },
      {
        "id": "block-4",
        "blockType": "activity",
        "sequence": 4,
        "mediaContentId": "mc-recipe-002",
        "mediaContent": {
          "id": "mc-recipe-002",
          "title": "Homemade Lasagna",
          "description": "Layers of pasta, meat sauce, and béchamel",
          "imageUrl": "https://example.com/lasagna.jpg",
          "contentType": "RECIPE",
          "categories": ["Recipe", "Main Course", "Italian"],
          "sourceUrl": "https://example.com/lasagna-recipe",
          "isFavorite": true,
          "metadata": {
            "prepTime": "45 min",
            "cookTime": "1 hour",
            "servings": 6,
            "difficulty": "intermediate"
          }
        },
        "timeSlot": { "startTime": "3:45 PM", "duration": "1 hr 45 min" },
        "planProperties": {
          "steps": [
            "Make meat sauce (30 min)",
            "Prepare béchamel (15 min)",
            "Layer pasta, sauce, cheese",
            "Bake at 375°F for 45 min"
          ],
          "note": "Let rest 15 min before serving"
        }
      },
      {
        "id": "block-5",
        "blockType": "activity",
        "sequence": 5,
        "mediaContentId": "mc-recipe-003",
        "mediaContent": {
          "id": "mc-recipe-003",
          "title": "Caprese Salad",
          "description": "Fresh tomatoes, mozzarella, and basil",
          "imageUrl": "https://example.com/caprese.jpg",
          "contentType": "RECIPE",
          "categories": ["Recipe", "Appetizer", "Italian"],
          "sourceUrl": "https://example.com/caprese-recipe",
          "isFavorite": false,
          "metadata": {
            "prepTime": "10 min",
            "servings": 4,
            "difficulty": "easy"
          }
        },
        "timeSlot": { "startTime": "6:30 PM", "duration": "15 min" },
        "planProperties": {
          "note": "Assemble just before guests arrive for freshness"
        }
      },
      {
        "id": "block-6",
        "blockType": "instruction",
        "sequence": 6,
        "instruction": "Dinner is ready! Serve appetizer while lasagna rests.",
        "icon": "🍽️",
        "timeSlot": { "startTime": "7:00 PM" }
      }
    ]
  }
}
```

---

## 6. Event Plan

**User Request:** "Plan my concert night"

```json
{
  "conversationId": "conv-006",
  "message": "Here's your concert night plan with dinner beforehand!",
  "plan": {
    "id": "plan-event-001",
    "title": "Concert Night Out",
    "planType": "event",
    "description": "Pre-concert dinner and show at Chase Center",
    "startDate": "2026-02-21",
    "context": {
      "location": { "name": "San Francisco, CA" },
      "weather": { "summary": "Clear, 55°F", "condition": "clear" },
      "budget": { "min": 200, "max": 300, "currency": "USD" }
    },
    "items": [
      { "id": "item-1", "name": "Concert tickets (on phone)", "isCompleted": false },
      { "id": "item-2", "name": "ID for venue entry", "isCompleted": false },
      { "id": "item-3", "name": "Light jacket", "isCompleted": false }
    ],
    "blocks": [
      {
        "id": "block-1",
        "blockType": "note",
        "sequence": 1,
        "instruction": "Tip: Take public transit to avoid parking hassles at Chase Center",
        "icon": "🚇"
      },
      {
        "id": "block-2",
        "blockType": "activity",
        "sequence": 2,
        "mediaContentId": "mc-preshow-001",
        "mediaContent": {
          "id": "mc-preshow-001",
          "title": "Garaje",
          "description": "Mexican street food near the venue",
          "imageUrl": "https://example.com/garaje.jpg",
          "city": "San Francisco",
          "contentType": "FOOD",
          "categories": ["Food", "Mexican", "Casual"],
          "location": { "type": "Point", "coordinates": [-122.3912, 37.7701] },
          "isFavorite": true
        },
        "timeSlot": { "date": "2026-02-21", "startTime": "5:30 PM", "duration": "1.5 hrs" },
        "planProperties": { "note": "Great tacos, close to venue" },
        "travelTime": "15 min BART ride",
        "travelMode": "transit"
      },
      {
        "id": "block-3",
        "blockType": "transition",
        "sequence": 3,
        "instruction": "Walk to Chase Center",
        "icon": "🚶",
        "travelTime": "10 min walk",
        "travelMode": "walk",
        "distanceKm": 0.8
      },
      {
        "id": "block-4",
        "blockType": "activity",
        "sequence": 4,
        "mediaContentId": "mc-event-001",
        "mediaContent": {
          "id": "mc-event-001",
          "title": "Taylor Swift - Eras Tour",
          "description": "The Eras Tour at Chase Center",
          "imageUrl": "https://example.com/erasstour.jpg",
          "city": "San Francisco",
          "contentType": "EVENTS",
          "categories": ["Events", "Concert", "Music"],
          "location": { "type": "Point", "coordinates": [-122.3877, 37.7680] },
          "sourceUrl": "https://chasecenter.com/events",
          "isFavorite": true,
          "metadata": {
            "venue": "Chase Center",
            "doorsOpen": "6:30 PM",
            "showTime": "8:00 PM",
            "ticketPrice": "$150-$500"
          }
        },
        "timeSlot": { "date": "2026-02-21", "startTime": "7:30 PM", "duration": "3.5 hrs" },
        "planProperties": {
          "doorsOpen": "6:30 PM",
          "showStarts": "8:00 PM",
          "section": "Floor A",
          "note": "Arrive early for merch!"
        }
      },
      {
        "id": "block-5",
        "blockType": "instruction",
        "sequence": 5,
        "instruction": "Show ends around 11:00 PM. BART runs until midnight on weekends.",
        "icon": "🚇",
        "timeSlot": { "startTime": "11:00 PM" }
      }
    ]
  }
}
```

---

## Key Differences by Plan Type

| Plan Type | Key Blocks | Items Used For | Special Properties |
|-----------|------------|----------------|-------------------|
| **daytrip** | Activities + transitions | N/A | travelTime between stops |
| **dinner** | Activities (restaurants/bars) | N/A | reservationTime, dressCode |
| **workout** | Activities (exercises) | Equipment list | sets, reps, exercises |
| **weekend** | Multi-day activities | Packing list | Multiple dates, hotel |
| **recipe** | Activities (recipes) | Ingredients | steps, prepTime, servings |
| **event** | Main event + pre/post | Things to bring | venue, ticketPrice, showTime |

---

*This document provides examples for the frontend to handle different plan types appropriately.*

