# SaveItAI Plan API Schema (Concise)

## Response Structure

```json
{
  "conversationId": "string",
  "message": "AI response text",
  "plan": {
    "id": "plan-001",
    "title": "Plan Title",
    "planType": "daytrip|dinner|workout|weekend|recipe|event",
    "description": "Brief description",
    "startDate": "2026-02-21",
    "endDate": "2026-02-22",
    "context": {
      "location": { "name": "City, State", "latitude": 37.77, "longitude": -122.41 },
      "weather": { "summary": "Sunny, 72°F", "condition": "sunny|cloudy|rainy|clear", "high": 72, "low": 55 },
      "budget": { "min": 100, "max": 200, "currency": "USD", "label": "optional label" }
    },
    "properties": {},
    "items": [
      { "id": "item-1", "name": "Item name", "quantity": "optional", "isCompleted": false }
    ],
    "blocks": []
  }
}
```

## Block Types

### 1. instruction
```json
{
  "id": "block-1",
  "blockType": "instruction",
  "sequence": 1,
  "instruction": "Text instruction or section header",
  "icon": "🚗",
  "timeSlot": { "date": "2026-02-21", "startTime": "8:00 AM" }
}
```

### 2. activity (with MediaContent)
```json
{
  "id": "block-2",
  "blockType": "activity",
  "sequence": 2,
  "mediaContentId": "mc-001",
  "mediaContent": {
    "id": "mc-001",
    "title": "Place Name",
    "description": "2-3 sentence description of the place",
    "imageUrl": "https://example.com/image.jpg",
    "city": "San Francisco",
    "contentType": "TRAVEL|FOOD|RECIPE|EVENTS|OTHER",
    "categories": ["Travel", "Food", "Recipe", "Events", "Fitness"],
    "tags": ["keyword1", "keyword2"],
    "mapUrl": "Google Maps URL",
    "location": { "type": "Point", "coordinates": [-122.41, 37.77] },
    "sourceUrl": "https://original-source.com",
    "isFavorite": true,
    "metadata": {
      "address": "123 Main St, San Francisco, CA 94102",
      "phone": "+14155551234",
      "website": "https://example.com",
      "hours": "Mon-Sun 09:00-22:00",
      "rating": 4.5,
      "priceRange": "$|$$|$$$|$$$$",
      "highlights": ["ocean views", "signature dessert", "live music"],
      "tips": ["arrive early on weekends"],
      "cuisine": "Italian (for FOOD type)",
      "ambience": ["romantic", "casual"]
    }
  },
  "timeSlot": { "date": "2026-02-21", "startTime": "10:00 AM", "duration": "1.5 hrs" },
  "planProperties": {
    "note": "Additional context",
    "reservationTime": "10:00 AM"
  },
  "travelTime": "30 min",
  "travelMode": "car|walk|transit|train|bus|flight",
  "distanceKm": 15.5
}
```

### 3. transition
```json
{
  "id": "block-3",
  "blockType": "transition",
  "sequence": 3,
  "instruction": "Travel description",
  "icon": "🚗",
  "travelTime": "1 hr 30 min",
  "travelMode": "car",
  "distanceKm": 95.0
}
```

### 4. note
```json
{
  "id": "block-4",
  "blockType": "note",
  "sequence": 4,
  "instruction": "Tip or important note",
  "icon": "💡"
}
```

## Plan Type Specifics

| Type | items[] usage | Key planProperties |
|------|---------------|-------------------|
| daytrip | - | travelTime, travelMode |
| dinner | - | reservationTime, recommendedDishes |
| workout | Equipment list | sets, reps, exercises[], restBetweenSets |
| weekend | Packing list | Multi-day (use date in timeSlot) |
| recipe | Ingredients (with quantity) | steps[], prepTime, servings |
| event | Things to bring | venue, doorsOpen, showTime, ticketPrice |

## Recipe-specific planProperties
```json
{
  "steps": ["Step 1", "Step 2"],
  "prepTime": "30 min",
  "cookTime": "1 hour",
  "servings": 4
}
```

## Workout-specific planProperties
```json
{
  "sets": 3,
  "reps": "12",
  "restBetweenSets": "30 sec",
  "exercises": [
    { "name": "Push-ups", "sets": 3, "reps": "10-15" }
  ]
}
```

## Event-specific planProperties
```json
{
  "venue": "Chase Center",
  "doorsOpen": "6:30 PM",
  "showStarts": "8:00 PM",
  "section": "Floor A",
  "ticketPrice": "$150"
}
```

## Multi-day Plans
For weekend/multi-day trips, use `date` in each block's `timeSlot` to indicate which day:
```json
{ "timeSlot": { "date": "2026-02-21", "startTime": "10:00 AM" } }
{ "timeSlot": { "date": "2026-02-22", "startTime": "9:00 AM" } }
```

## Icons Reference
- 🚗 driving | 🚶 walking | 🚇 transit | ✈️ flight
- 🍽️ dining | 👨‍🍳 cooking | 🔥 warmup | 💧 hydrate
- 🌅 morning | 🌊 beach | 💡 tip | ⏰ timing | ✅ complete

