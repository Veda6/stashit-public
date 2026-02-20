# SaveItAI - Backend Implementation Prompt (MongoDB)

## Overview

This document provides the backend implementation requirements for the SaveItAI AI Planner feature. The system uses a **simplified approach that reuses existing MediaContent** for activity data, avoiding field duplication.

---

## Core Principles

1. **Reuse MediaContent** - Activities reference existing MediaContent documents instead of duplicating fields
2. **Lightweight PlanBlocks** - Only contain plan-specific data (timing, sequence, travel info)
3. **Sequence-based structure** - Plans are ordered sequences of instructions and MediaContent references
4. **AI assembles from saved content** - Gemini creates plans using user's existing bookmarks

---

## Architecture Diagram

```
PLAN
├── id, title, planType, dates, context (weather, budget)
├── items[] (optional: packing list, etc.)
└── blocks[] (ordered sequence)
    ├── PlanBlock (type: "instruction") → "Start journey by car at 7AM"
    │   └── Only: instruction text, icon, timeSlot
    ├── PlanBlock (type: "activity") → References MediaContent #1
    │   └── mediaContentId + planProperties (reservationTime, duration)
    ├── PlanBlock (type: "transition") → "Drive 30 min to next stop"
    │   └── travelTime, travelMode, distanceKm
    ├── PlanBlock (type: "activity") → References MediaContent #2
    └── PlanBlock (type: "note") → "Tip: Book in advance"
```

---

## MongoDB Schema

### Plans Collection

```javascript
// plans collection
{
  _id: ObjectId,
  userId: ObjectId,  // Reference to users collection
  title: String,
  planType: String,  // 'weekend', 'daytrip', 'dinner', 'workout', 'recipe', 'event'
  description: String,
  startDate: Date,
  endDate: Date,
  context: {
    location: {
      name: String,
      latitude: Number,
      longitude: Number
    },
    weather: {
      summary: String,
      condition: String,  // 'sunny', 'cloudy', 'rainy', etc.
      high: Number,
      low: Number,
      precipitation: Number
    },
    budget: {
      min: Number,
      max: Number,
      currency: String,  // 'USD', 'EUR', etc.
      label: String      // Optional display label
    }
  },
  properties: Object,    // Plan-level flexible properties
  items: [               // Top-level items (packing list, ingredients, equipment)
    {
      id: String,
      name: String,
      quantity: String,
      unit: String,
      isCompleted: Boolean
    }
  ],
  blocks: [              // Embedded blocks array (ordered sequence)
    {
      id: String,
      blockType: String,  // 'instruction', 'activity', 'transition', 'note'
      sequence: Number,
      
      // For instruction/note blocks
      instruction: String,
      icon: String,
      
      // For activity blocks - REFERENCE to MediaContent
      mediaContentId: ObjectId,
      
      // Plan-specific timing
      timeSlot: {
        date: String,      // 'YYYY-MM-DD'
        startTime: String, // 'HH:MM AM/PM'
        endTime: String,
        duration: String
      },
      
      // Plan-specific properties (NOT duplicating MediaContent)
      planProperties: Object,  // { reservationTime, note, duration, etc. }
      
      // Travel info
      travelTime: String,
      travelMode: String,   // 'car', 'walk', 'transit', 'bike'
      distanceKm: Number
    }
  ],
  status: String,        // 'draft', 'saved', 'completed'
  createdAt: Date,
  updatedAt: Date
}

// Create indexes
db.plans.createIndex({ userId: 1, status: 1 });
db.plans.createIndex({ userId: 1, planType: 1 });
db.plans.createIndex({ "blocks.mediaContentId": 1 });
db.plans.createIndex({ createdAt: -1 });
```

### Conversations Collection

```javascript
// conversations collection (30-day retention)
{
  _id: ObjectId,
  userId: ObjectId,
  messages: [
    {
      id: String,
      role: String,      // 'user', 'assistant'
      content: String,
      planId: ObjectId,  // Optional - if message contains a plan
      timestamp: Date
    }
  ],
  createdAt: Date,
  lastActivity: Date
}

// Create indexes
db.conversations.createIndex({ userId: 1 });
db.conversations.createIndex({ lastActivity: 1 }, { expireAfterSeconds: 2592000 }); // 30 days TTL
```

### Mongoose Schemas (if using Node.js)

```javascript
// models/Plan.js
const mongoose = require('mongoose');

const BlockItemSchema = new mongoose.Schema({
  id: String,
  name: { type: String, required: true },
  quantity: String,
  unit: String,
  isCompleted: { type: Boolean, default: false }
}, { _id: false });

const TimeSlotSchema = new mongoose.Schema({
  date: String,
  startTime: String,
  endTime: String,
  duration: String
}, { _id: false });

const PlanBlockSchema = new mongoose.Schema({
  id: { type: String, required: true },
  blockType: { 
    type: String, 
    enum: ['instruction', 'activity', 'transition', 'note'],
    required: true 
  },
  sequence: { type: Number, required: true },
  instruction: String,
  icon: String,
  mediaContentId: { type: mongoose.Schema.Types.ObjectId, ref: 'MediaContent' },
  timeSlot: TimeSlotSchema,
  planProperties: mongoose.Schema.Types.Mixed,
  travelTime: String,
  travelMode: { type: String, enum: ['car', 'walk', 'transit', 'bike', 'flight'] },
  distanceKm: Number
}, { _id: false });

const PlanContextSchema = new mongoose.Schema({
  location: {
    name: String,
    latitude: Number,
    longitude: Number
  },
  weather: {
    summary: String,
    condition: String,
    high: Number,
    low: Number,
    precipitation: Number
  },
  budget: {
    min: Number,
    max: Number,
    currency: { type: String, default: 'USD' },
    label: String
  }
}, { _id: false });

const PlanSchema = new mongoose.Schema({
  userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  title: { type: String, required: true },
  planType: { 
    type: String, 
    enum: ['daytrip', 'weekend', 'dinner', 'workout', 'recipe', 'event', 'travel', 'custom'],
    required: true 
  },
  description: String,
  startDate: Date,
  endDate: Date,
  context: PlanContextSchema,
  properties: mongoose.Schema.Types.Mixed,
  items: [BlockItemSchema],
  blocks: [PlanBlockSchema],
  status: { type: String, enum: ['draft', 'saved', 'completed'], default: 'draft' }
}, { 
  timestamps: true  // Adds createdAt and updatedAt
});

// Indexes
PlanSchema.index({ userId: 1, status: 1 });
PlanSchema.index({ userId: 1, planType: 1 });

module.exports = mongoose.model('Plan', PlanSchema);
```

```javascript
// models/Conversation.js
const mongoose = require('mongoose');

const MessageSchema = new mongoose.Schema({
  id: String,
  role: { type: String, enum: ['user', 'assistant'], required: true },
  content: { type: String, required: true },
  planId: { type: mongoose.Schema.Types.ObjectId, ref: 'Plan' },
  timestamp: { type: Date, default: Date.now }
}, { _id: false });

const ConversationSchema = new mongoose.Schema({
  userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  messages: [MessageSchema],
  lastActivity: { type: Date, default: Date.now }
}, { 
  timestamps: true
});

// TTL index for 30-day retention
ConversationSchema.index({ lastActivity: 1 }, { expireAfterSeconds: 2592000 });

module.exports = mongoose.model('Conversation', ConversationSchema);
```

---

## API Endpoints

### 1. Chat/Plan Generation

**POST /api/v1/planner/chat**

Request:
```json
{
  "conversationId": "optional-conversation-id",
  "message": "Plan a day trip with food stops along the way",
  "preferences": {
    "latitude": 37.7749,
    "longitude": -122.4194,
    "planType": "daytrip",
    "budget": "moderate"
  }
}
```

Response:
```json
{
  "conversationId": "conv-id-123",
  "message": "Here's a day trip with some great food stops from your saved places!",
  "plan": {
    "id": "plan-id-456",
    "title": "Coastal Day Trip",
    "planType": "daytrip",
    "description": "A scenic drive with food stops",
    "startDate": "2026-02-21",
    "context": {
      "weather": { "summary": "Sunny, 68°F" },
      "budget": { "min": 50, "max": 100, "currency": "USD" }
    },
    "blocks": [
      {
        "id": "block-1",
        "blockType": "instruction",
        "sequence": 1,
        "instruction": "Start your journey from San Francisco",
        "icon": "🚗",
        "timeSlot": { "startTime": "7:00 AM" }
      },
      {
        "id": "block-2",
        "blockType": "activity",
        "sequence": 2,
        "mediaContentId": "mc-123",
        "mediaContent": {
          "_id": "mc-123",
          "title": "Half Moon Bay State Beach",
          "description": "Beautiful coastal views",
          "imageUrl": "https://...",
          "city": "Half Moon Bay",
          "contentType": "TRAVEL",
          "categories": ["Travel"],
          "location": { "type": "Point", "coordinates": [-122.4286, 37.4636] },
          "isFavorite": true
        },
        "timeSlot": { "date": "2026-02-21", "startTime": "8:30 AM", "duration": "1.5 hrs" },
        "travelTime": "45 min drive",
        "travelMode": "car",
        "distanceKm": 48.5
      },
      {
        "id": "block-3",
        "blockType": "activity",
        "sequence": 3,
        "mediaContentId": "mc-456",
        "mediaContent": {
          "_id": "mc-456",
          "title": "Sam's Chowder House",
          "description": "Famous for lobster rolls",
          "imageUrl": "https://...",
          "city": "Half Moon Bay",
          "contentType": "FOOD",
          "categories": ["Food", "Seafood"],
          "isFavorite": false
        },
        "timeSlot": { "date": "2026-02-21", "startTime": "10:30 AM", "duration": "1 hr" },
        "planProperties": {
          "reservationTime": "10:30 AM",
          "note": "Try the lobster roll!"
        },
        "travelTime": "10 min drive",
        "travelMode": "car",
        "distanceKm": 3.2
      },
      {
        "id": "block-4",
        "blockType": "note",
        "sequence": 4,
        "instruction": "Tip: The afternoon fog often rolls in, so morning is best for beach activities",
        "icon": "💡"
      },
      {
        "id": "block-5",
        "blockType": "transition",
        "sequence": 5,
        "instruction": "Head back to San Francisco",
        "icon": "🚗",
        "travelTime": "1 hr drive",
        "travelMode": "car",
        "distanceKm": 52.0
      }
    ]
  }
}
```

### 2. Save Plan

**POST /api/v1/plans**

Request:
```json
{
  "title": "Coastal Day Trip",
  "planType": "daytrip",
  "description": "A scenic drive with food stops",
  "startDate": "2026-02-21",
  "context": {
    "location": {
      "name": "San Francisco",
      "latitude": 37.7749,
      "longitude": -122.4194
    },
    "weather": {
      "summary": "Sunny, 68°F",
      "condition": "sunny",
      "high": 20,
      "low": 15,
      "precipitation": 0
    },
    "budget": {
      "min": 50,
      "max": 100,
      "currency": "USD",
      "label": "Moderate"
    }
  },
  "blocks": [
    {
      "id": "block-1",
      "blockType": "instruction",
      "sequence": 1,
      "instruction": "Start your journey from San Francisco",
      "icon": "🚗",
      "timeSlot": { "startTime": "7:00 AM" }
    },
    {
      "id": "block-2",
      "blockType": "activity",
      "sequence": 2,
      "mediaContentId": "mc-123",
      "timeSlot": { "date": "2026-02-21", "startTime": "8:30 AM", "duration": "1.5 hrs" },
      "travelTime": "45 min drive",
      "travelMode": "car",
      "distanceKm": 48.5
    }
  ]
}
```

Response:
```json
{
  "id": "plan-id-456",
  "title": "Coastal Day Trip",
  "planType": "daytrip",
  "description": "A scenic drive with food stops",
  "startDate": "2026-02-21",
  "context": {
    "location": {
      "name": "San Francisco",
      "latitude": 37.7749,
      "longitude": -122.4194
    },
    "weather": {
      "summary": "Sunny, 68°F",
      "condition": "sunny",
      "high": 20,
      "low": 15,
      "precipitation": 0
    },
    "budget": {
      "min": 50,
      "max": 100,
      "currency": "USD",
      "label": "Moderate"
    }
  },
  "blocks": [
    {
      "id": "block-1",
      "blockType": "instruction",
      "sequence": 1,
      "instruction": "Start your journey from San Francisco",
      "icon": "🚗",
      "timeSlot": { "startTime": "7:00 AM" }
    },
    {
      "id": "block-2",
      "blockType": "activity",
      "sequence": 2,
      "mediaContentId": "mc-123",
      "mediaContent": {
        "_id": "mc-123",
        "title": "Half Moon Bay State Beach",
        "description": "Beautiful coastal views",
        "imageUrl": "https://...",
        "city": "Half Moon Bay",
        "contentType": "TRAVEL",
        "categories": ["Travel"],
        "location": { "type": "Point", "coordinates": [-122.4286, 37.4636] },
        "isFavorite": true
      },
      "timeSlot": { "date": "2026-02-21", "startTime": "8:30 AM", "duration": "1.5 hrs" },
      "travelTime": "45 min drive",
      "travelMode": "car",
      "distanceKm": 48.5
    }
  ],
  "status": "draft",
  "createdAt": "2026-02-18T12:00:00Z",
  "updatedAt": "2026-02-18T12:00:00Z"
}
```

### 3. Get User Plans

**GET /api/v1/plans?status=saved&planType=weekend&page=0&limit=20**

Response:
```json
{
  "plans": [
    {
      "id": "plan-id-456",
      "title": "Coastal Day Trip",
      "planType": "daytrip",
      "description": "A scenic drive with food stops",
      "startDate": "2026-02-21",
      "context": {
        "weather": { "summary": "Sunny, 68°F" },
        "budget": { "min": 50, "max": 100, "currency": "USD" }
      },
      "blocks": [
        {
          "id": "block-1",
          "blockType": "instruction",
          "sequence": 1,
          "instruction": "Start your journey from San Francisco",
          "icon": "🚗",
          "timeSlot": { "startTime": "7:00 AM" }
        },
        {
          "id": "block-2",
          "blockType": "activity",
          "sequence": 2,
          "mediaContentId": "mc-123",
          "mediaContent": {
            "_id": "mc-123",
            "title": "Half Moon Bay State Beach",
            "description": "Beautiful coastal views",
            "imageUrl": "https://...",
            "city": "Half Moon Bay",
            "contentType": "TRAVEL",
            "categories": ["Travel"],
            "location": { "type": "Point", "coordinates": [-122.4286, 37.4636] },
            "isFavorite": true
          },
          "timeSlot": { "date": "2026-02-21", "startTime": "8:30 AM", "duration": "1.5 hrs" },
          "travelTime": "45 min drive",
          "travelMode": "car",
          "distanceKm": 48.5
        }
      ]
    }
  ],
  "total": 1,
  "page": 0,
  "limit": 20
}
```

### 4. Get Plan by ID (with populated MediaContent)

**GET /api/v1/plans/:id**

Response:
```json
{
  "id": "plan-id-456",
  "title": "Coastal Day Trip",
  "planType": "daytrip",
  "description": "A scenic drive with food stops",
  "startDate": "2026-02-21",
  "context": {
    "weather": { "summary": "Sunny, 68°F" },
    "budget": { "min": 50, "max": 100, "currency": "USD" }
  },
  "blocks": [
    {
      "id": "block-1",
      "blockType": "instruction",
      "sequence": 1,
      "instruction": "Start your journey from San Francisco",
      "icon": "🚗",
      "timeSlot": { "startTime": "7:00 AM" }
    },
    {
      "id": "block-2",
      "blockType": "activity",
      "sequence": 2,
      "mediaContentId": "mc-123",
      "mediaContent": {
        "_id": "mc-123",
        "title": "Half Moon Bay State Beach",
        "description": "Beautiful coastal views",
        "imageUrl": "https://...",
        "city": "Half Moon Bay",
        "contentType": "TRAVEL",
        "categories": ["Travel"],
        "location": { "type": "Point", "coordinates": [-122.4286, 37.4636] },
        "isFavorite": true
      },
      "timeSlot": { "date": "2026-02-21", "startTime": "8:30 AM", "duration": "1.5 hrs" },
      "travelTime": "45 min drive",
      "travelMode": "car",
      "distanceKm": 48.5
    }
  ],
  "status": "draft",
  "createdAt": "2026-02-18T12:00:00Z",
  "updatedAt": "2026-02-18T12:00:00Z"
}
```

### 5. Update Plan

**PUT /api/v1/plans/:id**

Request:
```json
{
  "title": "Updated Coastal Day Trip",
  "planType": "daytrip",
  "description": "An updated scenic drive with food stops",
  "startDate": "2026-02-22",
  "context": {
    "location": {
      "name": "San Francisco",
      "latitude": 37.7749,
      "longitude": -122.4194
    },
    "weather": {
      "summary": "Partly cloudy, 65°F",
      "condition": "partly-cloudy",
      "high": 18,
      "low": 14,
      "precipitation": 0
    },
    "budget": {
      "min": 60,
      "max": 120,
      "currency": "USD",
      "label": "Moderate to High"
    }
  },
  "blocks": [
    {
      "id": "block-1",
      "blockType": "instruction",
      "sequence": 1,
      "instruction": "Start your journey from San Francisco",
      "icon": "🚗",
      "timeSlot": { "startTime": "7:00 AM" }
    },
    {
      "id": "block-2",
      "blockType": "activity",
      "sequence": 2,
      "mediaContentId": "mc-123",
      "timeSlot": { "date": "2026-02-22", "startTime": "8:30 AM", "duration": "2 hrs" },
      "travelTime": "1 hr drive",
      "travelMode": "car",
      "distanceKm": 48.5
    }
  ]
}
```

Response:
```json
{
  "id": "plan-id-456",
  "title": "Updated Coastal Day Trip",
  "planType": "daytrip",
  "description": "An updated scenic drive with food stops",
  "startDate": "2026-02-22",
  "context": {
    "location": {
      "name": "San Francisco",
      "latitude": 37.7749,
      "longitude": -122.4194
    },
    "weather": {
      "summary": "Partly cloudy, 65°F",
      "condition": "partly-cloudy",
      "high": 18,
      "low": 14,
      "precipitation": 0
    },
    "budget": {
      "min": 60,
      "max": 120,
      "currency": "USD",
      "label": "Moderate to High"
    }
  },
  "blocks": [
    {
      "id": "block-1",
      "blockType": "instruction",
      "sequence": 1,
      "instruction": "Start your journey from San Francisco",
      "icon": "🚗",
      "timeSlot": { "startTime": "7:00 AM" }
    },
    {
      "id": "block-2",
      "blockType": "activity",
      "sequence": 2,
      "mediaContentId": "mc-123",
      "mediaContent": {
        "_id": "mc-123",
        "title": "Half Moon Bay State Beach",
        "description": "Beautiful coastal views",
        "imageUrl": "https://...",
        "city": "Half Moon Bay",
        "contentType": "TRAVEL",
        "categories": ["Travel"],
        "location": { "type": "Point", "coordinates": [-122.4286, 37.4636] },
        "isFavorite": true
      },
      "timeSlot": { "date": "2026-02-22", "startTime": "8:30 AM", "duration": "2 hrs" },
      "travelTime": "1 hr drive",
      "travelMode": "car",
      "distanceKm": 48.5
    }
  ],
  "status": "draft",
  "createdAt": "2026-02-18T12:00:00Z",
  "updatedAt": "2026-02-18T12:00:00Z"
}
```

### 6. Delete Plan

**DELETE /api/v1/plans/:id**

Response:
```json
{
  "message": "Plan deleted successfully"
}
```

---

## MongoDB Aggregation for Plan with MediaContent

```javascript
// Get plan with populated MediaContent
db.plans.aggregate([
  { $match: { _id: ObjectId("plan-id-here") } },
  {
    $lookup: {
      from: "mediacontents",
      localField: "blocks.mediaContentId",
      foreignField: "_id",
      as: "mediaContents"
    }
  },
  {
    $addFields: {
      blocks: {
        $map: {
          input: "$blocks",
          as: "block",
          in: {
            $mergeObjects: [
              "$$block",
              {
                mediaContent: {
                  $arrayElemAt: [
                    {
                      $filter: {
                        input: "$mediaContents",
                        cond: { $eq: ["$$this._id", "$$block.mediaContentId"] }
                      }
                    },
                    0
                  ]
                }
              }
            ]
          }
        }
      }
    }
  },
  { $project: { mediaContents: 0 } }
]);
```

---

## AI Prompt Template for Gemini

```
You are Sevy, an AI planning assistant for SaveItAI. Create plans by assembling the user's saved MediaContent in a logical sequence.

BLOCK TYPES:
- "instruction": Text instructions (start journey, reminders)
- "activity": References a MediaContent item by ID
- "transition": Travel between activities  
- "note": Tips and suggestions

IMPORTANT RULES:
1. ONLY reference MediaContent items from the user's saved content
2. Set mediaContentId for activity blocks - the full mediaContent will be populated by backend
3. Calculate realistic travel times between locations
4. Add planProperties for activity-specific details (reservations, duration)
5. Include helpful instructions and notes
6. Order blocks by sequence number

OUTPUT FORMAT:
{
  "id": "generate-uuid",
  "title": "string",
  "planType": "daytrip|weekend|dinner|workout|recipe|event",
  "description": "string",
  "startDate": "YYYY-MM-DD",
  "endDate": "YYYY-MM-DD (optional for single-day)",
  "context": {
    "location": { "name": "string", "latitude": number, "longitude": number },
    "weather": { "summary": "string", "condition": "sunny|cloudy|rainy" },
    "budget": { "min": number, "max": number, "currency": "USD" }
  },
  "properties": { /* plan-type specific: servings, equipment, occasion */ },
  "items": [ /* packing list, ingredients, equipment */ ],
  "blocks": [
    {
      "id": "string",
      "blockType": "instruction|activity|transition|note",
      "sequence": number,
      "instruction": "string (for non-activity blocks)",
      "icon": "emoji",
      "mediaContentId": "ObjectId string (for activity blocks)",
      "timeSlot": { "date": "YYYY-MM-DD", "startTime": "HH:MM AM/PM", "duration": "string" },
      "planProperties": { "reservationTime": "", "note": "", "sets": 3, "reps": 12 },
      "travelTime": "string",
      "travelMode": "car|walk|transit",
      "distanceKm": number
    }
  ]
}

USER'S SAVED CONTENT (use mediaContentId references):
{savedContentList}

USER'S LOCATION: {latitude}, {longitude}
USER'S PREFERENCES: {preferences}
```

---

## Rate Limiting Configuration

```javascript
// config/rateLimiting.js
module.exports = {
  planner: {
    windowMs: 60 * 1000,       // 1 minute
    maxRequests: 10,            // 10 requests per minute
    dailyLimit: 100,            // 100 requests per day
    
    // Configurable via environment variables
    gemini: {
      maxTokens: process.env.GEMINI_MAX_TOKENS || 4096,
      temperature: process.env.GEMINI_TEMPERATURE || 0.7,
      model: process.env.GEMINI_MODEL || 'gemini-pro'
    }
  }
};
```

---

## External Integrations

### 1. Weather API
- **Provider:** OpenWeatherMap
- **Endpoint:** `GET /data/2.5/forecast?lat={lat}&lon={lon}`
- **Data:** Temperature, conditions, precipitation

### 2. Google Places API
- **Purpose:** Validate locations, get operating hours
- **Endpoint:** Place Details API

### 3. Google Maps Directions API
- **Purpose:** Calculate travel times between blocks
- **Endpoint:** Directions API

---

## Implementation Checklist

- [ ] MongoDB collections and indexes
- [ ] Mongoose schemas with validation
- [ ] Plan CRUD endpoints with population
- [ ] Conversation management with TTL
- [ ] Gemini AI integration
- [ ] Weather API integration
- [ ] Google Places/Maps integration
- [ ] Rate limiting middleware
- [ ] Unit tests
- [ ] Integration tests

---

*Document Version: 2.1 (MongoDB)*
*Last Updated: February 18, 2026*

