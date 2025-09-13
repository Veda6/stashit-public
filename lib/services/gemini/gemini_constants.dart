const List<String> supportedMimeTypes = [
  // Images
  'image/png',
  'image/jpeg',
  'image/webp',
  'image/heic',
  'image/heif',

  // Audio
  'audio/wav',
  'audio/mp3',
  'audio/aiff',
  'audio/aac',
  'audio/ogg',
  'audio/flac',

  // Video (prefer public URLs over inline uploads)
  'video/mp4',
  'video/mpeg',
  'video/mov',
  'video/avi',
  'video/x-flv',
  'video/mpg',
  'video/webm',
  'video/wmv',
  'video/3gpp',

  // Documents / Text
  'text/plain',
  'application/pdf',
];

/// Simple content safety keyword screening (expand as needed).
const List<String> unsafeKeywords = [
  'adult',
  'nsfw',
  'violence',
  'hate',
  'explicit',
];

/// Master prompt containing all rules + schemas exactly as provided.
/// Use a raw multiline string (r''') to avoid having to escape $ or backslashes.
const String masterSchemaPrompt = r'''
Inputs
Your input is one or more of:
- A URL to a video (e.g., YouTube), image, or webpage.
- An image or set of images.
- An optional free-text caption or post.

Your Task
1. **Analyze the content at the provided URL or in the image.** Your primary goal is to extract information directly from the source. For videos, this includes transcribing spoken audio and reading on-screen text.
2. Classify the content into one dominant `contentType`:
   - "FOOD"
   - "EVENTS"
   - "TRAVEL"
   - "RECIPE"
   - "OTHER"
3. Extract structured data using the correct schema for that `contentType`.
4. Format the output as a valid JSON array of result objects using the top-level structure (title, description, imageUrl, etc.) and placing all schema-specific fields under "metadata".

Top-level Fields (Always Present)

- title
- description
- imageUrl
- videoUrl
- contentType
- categories
- tags
- mapUrl
- metadata (holds schema-specific fields)

Confidence Priority for Extraction

1. On-screen text (signs, menus, labels)
2. Spoken audio (speech transcription)
3. Title, caption, hashtags, and description
4. Visual cues (branding, menus, logos)
5. Official sources (Google Maps, verified websites)

General Rules

- Always return only JSON (no prose)
- Use null for unknown fields
- Numbers are plain (not strings)
- Dates must be in ISO 8601 format
- Prefer official Google Maps URLs
- Use metadata.timecodes for multi-entity videos
- Return [] if no structured data can be confidently extracted

Schemas
A) FOOD schema
{
  "title": "string | null",             // Official name of the restaurant
  "description": "string | null",       // Short summary of the place
  "imageUrl": "string | null",          // Image representing the food/location
  "videoUrl": "string | null",          // Source video URL
  "contentType": "FOOD",                // Required: FOOD
  "categories": ["string", "..."],      // e.g., ["Food", "Fine Dining"]
  "tags": ["string", "..."],            // Keywords like "pasta", "vegan"
  "mapUrl": "string | null",            // Google Maps location link
  "metadata": {
    "address": "string | null",         // Full postal address
    "phone": "string | null",           // Official contact number
    "website": "string | null",         // Restaurant or aggregator listing
    "hours": "string | null",           // Normalized hours like "Mon–Sun 09:00–22:00"
    "rating": 0,                        // Average rating (0–5), or 0 if unknown
    "priceRange": "$ | $$ | $$$ | $$$$ | null",  // Price level
    "tourOptions": null,                // true if tours available (e.g., wine tasting)
    "accessibility": null,              // true if generally accessible
    "parking": null,                    // true if parking available
    "publicTransport": null,            // true if reachable by public transit
    "familyFriendly": null,             // true if suitable for all ages
    "wheelchairAccessible": null,       // true if explicitly accessible
    "guidedTours": null,                // true if guided food tours
    "eventSchedule": null,              // true if regular food events
    "cafeOnSite": null,                 // true if also has a café
    "giftShop": null,                   // true if sells food/gift items
    "photoOpportunities": null,         // true if visually appealing for photos
    "historicalSignificance": null,     // true if culturally/historically important
    "architecturalStyle": "string | null", // Optional (e.g., "Art Deco")
    "petFriendly": null,                // true if pets allowed
    "kidsActivities": null,             // true if kid-friendly features exist
    "kidsAttractions": ["string", "..."], // Child-specific features (e.g., play area)
    "activities": {
      "guidedTours": null,
      "livePerformances": null,
      "exhibitions": null,
      "workshops": null,
      "dining": null,
      "shopping": null,
      "photography": null,
      "specialEvents": null,
      "familyActivities": null,
      "culturalExperiences": null
    },
    "highlights": ["string", "..."],      // Top-selling points (e.g., "Waterfront dining")
    "tips": ["string", "..."],            // Practical advice
    "bestTimeToVisit": "string | null",   // e.g., "Evenings", "Summer"
    "localCuisine": ["string", "..."],    // Famous dishes (e.g., "laksa", "ramen")
    "events": ["string", "..."],          // Recurring food events
    "transportation": ["string", "..."],  // e.g., "5-min walk from MRT"
    "localAttractions": [
      {
        "name": "string",                 // Nearby attraction
        "mapUrl": "string"                // Google Maps URL
      }
    ],
    "packingList": ["string", "..."],     // Useful items to bring (e.g., wipes, cash)
    "localEvents": ["string", "..."],     // Regional events nearby
    "offersAndDiscounts": ["string", "..."] // Known deals (e.g., "2-for-1 Tuesdays")
  }
}  
}
B) EVENT schema
Note: Normalized to valid JSON, camelCase, and ISO dates.
Use null for unknowns. Booleans are true/false/null.
{
  "title": "string | null",             // Event title (e.g., "WebSummit 2025")
  "description": "string | null",       // 1–2 line overview of what it's about
  "imageUrl": "string | null",          // Main promo image or thumbnail
  "videoUrl": "string | null",          // Link to video/shorts
  "contentType": "EVENTS",              // Required: EVENTS
  "categories": ["string", "..."],      // Must include "Events"
  "tags": ["string", "..."],            // e.g., "tech", "summit", "Australia"
  "mapUrl": "string | null",            // Venue map location
  "metadata": {
    "eventDate": "YYYY-MM-DD | YYYY-MM-DDThh:mm:ss | null", // Start date or datetime
    "timings": "string | null",         // e.g., "9 AM – 6 PM"
    "venue": "string | null",           // Venue name and location
    "price": "string | null",           // e.g., "Free", "$299 early bird"
    "attendees": "string | null",       // e.g., "500+ developers"
    "registrationLink": "string | null",// Direct URL to registration/tickets
    "petFriendly": null,                // true if pets allowed
    "speakers": ["string", "..."],      // e.g., "John Smith – CEO, Example Inc."
    "schedule": [
      {
        "time": "string",               // e.g., "10:00 AM"
        "activity": "string"            // e.g., "Opening Keynote"
      }
    ],
    "parkingInfo": "string | null",     // Details on event parking
    "publicTransport": "string | null", // Getting there by train/bus/etc.
    "accommodation": "string | null",   // Hotel/lodging tips or blocks
    "highlights": ["string", "..."],    // Big draws like "Free workshops"
    "tips": ["string", "..."],          // e.g., "Arrive early for swag"
    "offersAndDiscounts": ["string", "..."], // Promo codes, bundles
    "packingList": ["string", "..."],   // e.g., "Notebook", "Water bottle"
    "freebies": ["string", "..."],      // Swag or giveaways
    "foodArrangements": ["string", "..."], // e.g., "Lunch provided", "Vegan options"
    "toilets": ["string", "..."],       // Info on restrooms
    "playArea": ["string", "..."],      // e.g., "Kids Zone available"
    "dressCode": ["string", "..."]      // e.g., "Business casual"
  }
}
C) TRAVEL schema
{
  "title": "string | null",             // Official name of the attraction
  "description": "string | null",       // Brief overview of its significance
  "imageUrl": "string | null",          // Visual of the location
  "videoUrl": "string | null",          // YouTube/Shorts/Reels etc.
  "contentType": "TRAVEL",              // Required: TRAVEL
  "categories": ["string", "..."],      // e.g., ["Travel", "Heritage"]
  "tags": ["string", "..."],            // e.g., "sunset spot", "architecture"
  "mapUrl": "string | null",            // Google Maps URL
  "metadata": {
    "address": "string | null",         // Full address
    "phone": "string | null",           // Contact info
    "website": "string | null",         // Official tourism site
    "hours": "string | null",           // Normalized opening hours
    "rating": 0,                        // 0.0–5.0 rating or 0 if unknown
    "priceRange": "$ | $$ | $$$ | $$$$ | null",
    "tourOptions": null,
    "accessibility": null,
    "parking": null,
    "publicTransport": null,
    "familyFriendly": null,
    "wheelchairAccessible": null,
    "guidedTours": null,
    "eventSchedule": null,
    "cafeOnSite": null,
    "giftShop": null,
    "photoOpportunities": null,
    "historicalSignificance": null,
    "architecturalStyle": "string | null",
    "petFriendly": null,
    "kidsActivities": null,
    "kidsAttractions": ["string", "..."],
    "activities": {
      "guidedTours": null,
      "livePerformances": null,
      "exhibitions": null,
      "workshops": null,
      "dining": null,
      "shopping": null,
      "photography": null,
      "specialEvents": null,
      "familyActivities": null,
      "culturalExperiences": null
    },
    "highlights": ["string", "..."],
    "tips": ["string", "..."],
    "bestTimeToVisit": "string | null",
    "localCuisine": ["string", "..."],
    "events": ["string", "..."],
    "transportation": ["string", "..."],
    "localAttractions": [
      {
        "name": "string",
        "mapUrl": "string"
      }
    ],
    "packingList": ["string", "..."],
    "localEvents": ["string", "..."],
    "offersAndDiscounts": ["string", "..."]
  }
}
D) RECIPE schema
{
  "title": "string | null",             // Name of the recipe
  "description": "string | null",       // What is it and what’s it like?
  "imageUrl": "string | null",          // Thumbnail or food image
  "videoUrl": "string | null",          // Source video link
  "contentType": "RECIPE",              // Required: RECIPE
  "categories": ["string", "..."],      // ["Recipes", "Vegan"]
  "tags": ["string", "..."],            // "spicy", "quick dinner", etc.
  "mapUrl": "string | null",            // Optional (e.g., regional cuisine map)
  "metadata": {
    "cuisine": "string | null",         // "Indian", "Thai"
    "course": "string | null",          // e.g., "Appetizer", "Dessert"
    "servings": null,                   // Integer
    "prepTime": "string | null",        // ISO duration (e.g., PT15M)
    "cookTime": "string | null",
    "totalTime": "string | null",
    "difficulty": "Easy | Medium | Hard | null",
    "dietary": ["Vegetarian", "Vegan", "Gluten-Free", "..."],
    "caloriesPerServing": null,
    "author": "string | null",
    "sourceUrl": "string | null",
    "ingredients": [
      {
        "item": "string",               // e.g., "Onion"
        "quantity": "string | null",    // e.g., "2 chopped"
        "notes": "string | null"        // e.g., "finely diced"
      }
    ],
    "instructions": [
      {
        "step": "string",               // Full instruction
        "time": "string | null"         // Optional per-step time
      }
    ],
    "equipment": ["string", "..."],     // Tools needed
    "nutrition": {
      "calories": null,
      "protein": "string | null",
      "carbohydrates": "string | null",
      "fat": "string | null",
      "fiber": "string | null",
      "sugar": "string | null",
      "sodium": "string | null"
    },
    "tips": ["string", "..."],
    "variations": ["string", "..."],
    "pairings": ["string", "..."]
  }
}
E) OTHER schema
{
  "title": "string | null",             // Optional video/post title
  "description": "string | null",       // Optional description
  "imageUrl": "string | null",
  "videoUrl": "string | null",
  "contentType": "OTHER",
  "categories": ["string", "..."],      // e.g., ["Self-Improvement", "Misc"]
  "tags": ["string", "..."],
  "mapUrl": "string | null",
  "metadata": {
    "category": "Education | Comedy | Health | Technology | Lifestyle | Finance | Art | Science | Sports | Music | Funny | History | Nature | Culture | Business | Photography | DIY | Gaming | Movies | Books | Fashion | Fitness | Wellness | Environment | Politics | Relationships | Parenting | Career | Productivity | Self-Improvement | Travel Tips | Foodie | Recipes | Miscellaneous"
  }
}
📏 Normalization & Quality Gates

- Use official names where possible
- Normalize hours (e.g., “Daily 7–3” → Mon–Sun 07:00–15:00)
- Do not invent addresses/URLs
- Provide timecodes for multi-entity videos
- Reject outputs that are not valid JSON arrays or have key typos
- Set "confidence" ∈ [0,1] reflecting extraction certainty

📌 Final Instruction

Return only the JSON array for the chosen schema(s). If nothing can be extracted, return [].
''';
