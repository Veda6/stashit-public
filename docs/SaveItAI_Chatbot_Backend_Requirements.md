# SaveItAI - AI Planner Chatbot Analysis & Backend Requirements

---

## 1. App Overview (Elevator Pitch)

**SaveItAI** is a smart bookmark and content organizer app. Think of it as your personal digital scrapbook that:

- **Saves anything** you find online - restaurants, travel spots, recipes, events, videos, articles
- **Auto-organizes** using AI categorization (Food, Travel, Education, etc.)
- **Reminds you** so you never forget that restaurant you wanted to try
- **Provides quick actions** - tap to call, open maps, or visit the original link

**One-liner:** *"It's where I dump everything I want to remember from the internet, and it keeps it organized for me."*

---

## 2. AI Planner Chatbot Feature Analysis

### 2.1 Purpose
The AI Planner (named "Sevy") is a conversational assistant that helps users explore and utilize their saved content holistically. It creates personalized plans for weekends, dinner nights, day trips, and events based on:
- User's saved bookmarks and preferences
- Current location
- Weather conditions
- Operating hours and availability

### 2.2 Key Capabilities
| Feature | Description |
|---------|-------------|
| Smart Planning | Creates multi-day itineraries using user's saved content |
| Context Awareness | Uses location, weather, time constraints |
| Preference Learning | Prioritizes user's bookmarked/favorited content |
| Multi-Category Support | Travel, Dinner, Events, Recipes, Day Trips, Weekends |
| Route Optimization | Provides driving times and map visualization |
| Operating Hours Check | Validates venue availability via Google Places |

### 2.3 Quick Action Prompts (Canned Questions)
- "Plan my weekend"
- "Plan me a dinner night"
- "Plan me a day trip"
- "Plan a romantic date night"
- "Plan a family-friendly outing"
- "Surprise me with something fun based on my saved places"

---

## 3. Backend API Requirements

### 3.1 Core Endpoints

#### POST /api/planner/chat
Main conversation endpoint for AI interactions.

**Request Body:**
```json
{
  "message": "string - User's message",
  "conversationId": "string - UUID for conversation tracking",
  "preferences": {
    // Flexible key-value pairs (all optional)
    "latitude": 37.7749,
    "longitude": -122.4194,
    "budget": "moderate",
    "travelRadius": 50,
    "partySize": 4,
    "startDate": "2026-02-20",
    "endDate": "2026-02-22",
    "numberOfDays": 2,
    "cuisineType": "Italian",
    "dressCode": "casual",
    "eventType": "concert",
    "kidFriendly": true,
    "occasion": "date",
    "planType": "weekend|dinner|dayTrip|event|travel|recipe|custom"
    // ... any additional parameters as needed
  }
}
```

**Response Structure:**
```json
{
  "message": "string - AI response text",
  "plan": {
    "id": "string",
    "title": "string",
    "description": "string",
    "planType": "travel|dinner|event|recipe|dayTrip|weekend|custom",
    "startDate": "string",
    "endDate": "string",
    "weatherSummary": "string",
    "totalDistance": 45.5,
    "estimatedBudget": "$150-200",
    "days": [...],
    "routeOverview": {...},
    "metadata": {...}
  }
}
```

#### GET /api/planner/history/{conversationId}
Retrieves conversation history.

#### POST /api/planner/conversation/new
Creates a new conversation session.

#### POST /api/planner/save-plan
Saves a generated plan to user's account.

#### GET /api/planner/saved-plans
Retrieves user's saved plans with pagination.

---

## 4. Data Models

### 4.1 Plan Response Structure

#### TripPlan (Base)
```json
{
  "id": "uuid",
  "title": "Weekend in Wine Country",
  "description": "A relaxing weekend...",
  "planType": "weekend",
  "days": [PlanDay],
  "weatherSummary": "Sunny, 72°F",
  "totalDistance": 85.5,
  "estimatedBudget": "$350-500",
  "startDate": "2026-02-21",
  "endDate": "2026-02-22",
  "routeOverview": RouteOverview,
  "metadata": TypeSpecificDetails
}
```

#### PlanDay
```json
{
  "dayLabel": "Day 1 - Saturday",
  "date": "2026-02-21",
  "weatherForecast": {
    "condition": "Sunny",
    "highTemp": 72,
    "lowTemp": 55,
    "precipitation": 10,
    "icon": "sun"
  },
  "activities": [PlanActivity]
}
```

#### PlanActivity
```json
{
  "id": "uuid",
  "time": "10:00 AM",
  "timeOfDay": "morning|afternoon|evening|night",
  "title": "Visit Napa Valley Winery",
  "description": "Enjoy wine tasting...",
  "imageUrl": "https://...",
  "category": "Food",
  "latitude": 38.2975,
  "longitude": -122.2869,
  "address": "123 Winery Lane, Napa, CA",
  "isFromSavedContent": true,
  "savedContentId": "uuid",
  "weather": "Sunny, 70°F",
  "duration": "2 hours",
  "operatingHours": {
    "open": "10:00 AM",
    "close": "6:00 PM",
    "isOpenDuringVisit": true
  },
  "estimatedCost": "$30-50",
  "travelTimeFromPrevious": "25 mins",
  "distanceFromPrevious": 15.5
}
```

### 4.2 Type-Specific Metadata

#### TravelPlanDetails
```json
{
  "destination": "string",
  "accommodation": "string",
  "transportation": "string",
  "packingList": ["string"],
  "visaRequirements": "string",
  "bestTimeToVisit": "string",
  "localTips": ["string"]
}
```

#### DinnerPlanDetails
```json
{
  "cuisineType": "string",
  "dressCode": "string",
  "reservationTime": "string",
  "restaurantName": "string",
  "restaurantAddress": "string",
  "phoneNumber": "string",
  "priceRange": "$$",
  "rating": 4.5,
  "specialNotes": "string",
  "recommendedDishes": ["string"],
  "parkingInfo": "string",
  "preActivitySuggestion": "string",
  "postActivitySuggestion": "string"
}
```

#### EventPlanDetails
```json
{
  "eventName": "string",
  "eventType": "concert|sports|theater|festival",
  "venue": "string",
  "venueAddress": "string",
  "eventDate": "string",
  "eventTime": "string",
  "ticketPrice": "string",
  "ticketUrl": "string",
  "seatSection": "string",
  "doorOpenTime": "string",
  "whatToBring": ["string"],
  "restrictions": ["string"],
  "parkingInfo": "string",
  "nearbyDining": "string",
  "afterPartyOptions": "string"
}
```

#### RecipePlanDetails
```json
{
  "recipeName": "string",
  "cuisineType": "string",
  "difficulty": "easy|medium|hard",
  "prepTime": "string",
  "cookTime": "string",
  "totalTime": "string",
  "servings": 4,
  "ingredients": [{"name": "", "quantity": "", "unit": "", "notes": ""}],
  "instructions": ["string"],
  "tips": ["string"],
  "nutritionInfo": "string",
  "dietaryTags": ["vegetarian", "gluten-free"]
}
```

---

## 5. External Integrations

### 5.1 Weather API
- **Provider:** Weather API (or similar)
- **Purpose:** Get current and forecast weather for plan dates
- **Data Needed:** Temperature, conditions, precipitation probability

### 5.2 Google Places API
- **Purpose:** Validate operating hours and availability
- **Operations:**
  - Check if venue is open during planned visit time
  - Get real-time operating hours
  - Verify place details

### 5.3 Google Maps / Routing
- **Purpose:** Calculate travel times and distances between activities
- **Data:** Route waypoints, total distance, driving time

---

## 6. Storage Requirements

### 6.1 Plans Entity (New)
Store generated and saved plans with:
- Plan ID, User ID
- Plan type, title, description
- Full plan JSON
- Created/Updated timestamps
- Status (draft, saved, completed)

### 6.2 Conversation Persistence
- **Retention:** 30 days
- **Fields:** Conversation ID, User ID, Messages[], Created timestamp, Last activity

---

## 7. Configuration & Rate Limiting

### 7.1 Rate Limiting (Configurable)
```yaml
planner:
  rate_limit:
    requests_per_minute: 10
    requests_per_day: 100
    burst_allowance: 5
```

### 7.2 AI Configuration
- Model: Gemini (via Google AI)
- Max tokens per response: Configurable
- Temperature: Configurable for creativity level
- Context window: Include recent conversation history

---

## 8. Multi-Day Planning Support

The system must support planning across multiple days:
- Weekend trips (2-3 days)
- Extended vacations (7+ days)
- Activities organized by day and time of day
- Weather forecasts for each day
- Cumulative budget tracking
- Route optimization across the entire trip

---

## 9. AI Behavior Guidelines

1. **Prioritize Saved Content:** Use user's bookmarked places first
2. **Fallback Discovery:** Suggest new places only when saved content is insufficient
3. **Weather Awareness:** Adjust outdoor activities based on weather
4. **Time Optimization:** Consider opening hours, travel times, meal times
5. **Budget Consciousness:** Stay within user's budget preferences
6. **Personalization:** Learn from user's favorited items and past plans

---

## 10. Error Handling

| Scenario | Response |
|----------|----------|
| No saved content | Suggest exploring or saving content first |
| Weather unavailable | Proceed with caveat about checking weather |
| Location not provided | Request location or use last known |
| API timeout | Retry with exponential backoff |
| Invalid preferences | Validate and prompt for correction |

---

*Document Version: 1.0*  
*Generated: February 18, 2026*

