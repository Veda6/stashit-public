# SaveItAI Backend Changes Required for AI Planner

## Overview

This document outlines the necessary changes to the existing Spring Boot backend (`stashit-service`) to support the AI Planner feature.

---

## 1. New Model Classes

### 1.1 Plan.java
**Location:** `src/main/java/com/stashit/mediaplatform/model/Plan.java`

```java
package com.stashit.mediaplatform.model;

import com.fasterxml.jackson.databind.JsonNode;
import lombok.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.annotation.Id;
import org.springframework.data.annotation.LastModifiedDate;
import org.springframework.data.mongodb.core.index.Indexed;
import org.springframework.data.mongodb.core.mapping.Document;

import java.time.Instant;
import java.time.LocalDate;
import java.util.List;

@Data @Builder @NoArgsConstructor @AllArgsConstructor
@Document("plans")
public class Plan {
    @Id
    private String id;
    
    @Indexed
    private String userId;
    
    private String title;
    private PlanType planType;
    private String description;
    
    private LocalDate startDate;
    private LocalDate endDate;
    
    private PlanContext context;
    private JsonNode properties;  // Flexible plan-level properties
    
    private List<BlockItem> items;  // Packing list, ingredients, equipment
    private List<PlanBlock> blocks; // Ordered sequence of activities/instructions
    
    @Indexed
    private PlanStatus status;
    
    @CreatedDate
    private Instant createdAt;
    
    @LastModifiedDate
    private Instant updatedAt;
}
```

### 1.2 PlanType.java
**Location:** `src/main/java/com/stashit/mediaplatform/model/PlanType.java`

```java
package com.stashit.mediaplatform.model;

public enum PlanType {
    DAYTRIP,
    WEEKEND,
    DINNER,
    WORKOUT,
    RECIPE,
    EVENT,
    TRAVEL,
    CUSTOM
}
```

### 1.3 PlanStatus.java
**Location:** `src/main/java/com/stashit/mediaplatform/model/PlanStatus.java`

```java
package com.stashit.mediaplatform.model;

public enum PlanStatus {
    DRAFT,
    SAVED,
    COMPLETED
}
```

### 1.4 PlanBlock.java
**Location:** `src/main/java/com/stashit/mediaplatform/model/PlanBlock.java`

```java
package com.stashit.mediaplatform.model;

import com.fasterxml.jackson.databind.JsonNode;
import lombok.*;

@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class PlanBlock {
    private String id;
    private PlanBlockType blockType;
    private int sequence;
    
    // For instruction/note blocks
    private String instruction;
    private String icon;
    
    // For activity blocks - references MediaContent
    private String mediaContentId;
    private MediaContent mediaContent; // Populated when fetching
    
    // Plan-specific timing
    private TimeSlot timeSlot;
    
    // Plan-specific properties (NOT duplicating MediaContent)
    private JsonNode planProperties;
    
    // Travel info
    private String travelTime;
    private String travelMode;
    private Double distanceKm;
}
```

### 1.5 PlanBlockType.java
**Location:** `src/main/java/com/stashit/mediaplatform/model/PlanBlockType.java`

```java
package com.stashit.mediaplatform.model;

public enum PlanBlockType {
    INSTRUCTION,
    ACTIVITY,
    TRANSITION,
    NOTE
}
```

### 1.6 TimeSlot.java
**Location:** `src/main/java/com/stashit/mediaplatform/model/TimeSlot.java`

```java
package com.stashit.mediaplatform.model;

import lombok.*;

@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class TimeSlot {
    private String date;      // "YYYY-MM-DD"
    private String startTime; // "HH:MM AM/PM"
    private String endTime;
    private String duration;
    private String recurrence;
}
```

### 1.7 BlockItem.java
**Location:** `src/main/java/com/stashit/mediaplatform/model/BlockItem.java`

```java
package com.stashit.mediaplatform.model;

import com.fasterxml.jackson.databind.JsonNode;
import lombok.*;

@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class BlockItem {
    private String id;
    private String name;
    private String description;
    private String quantity;
    private String unit;
    private boolean isCompleted;
    private JsonNode properties;
}
```

### 1.8 PlanContext.java
**Location:** `src/main/java/com/stashit/mediaplatform/model/PlanContext.java`

```java
package com.stashit.mediaplatform.model;

import lombok.*;

@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class PlanContext {
    private PlanLocation location;
    private WeatherInfo weather;
    private BudgetInfo budget;
}
```

### 1.9 PlanLocation.java
**Location:** `src/main/java/com/stashit/mediaplatform/model/PlanLocation.java`

```java
package com.stashit.mediaplatform.model;

import lombok.*;

@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class PlanLocation {
    private String name;
    private Double latitude;
    private Double longitude;
}
```

### 1.10 WeatherInfo.java
**Location:** `src/main/java/com/stashit/mediaplatform/model/WeatherInfo.java`

```java
package com.stashit.mediaplatform.model;

import lombok.*;

@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class WeatherInfo {
    private String summary;
    private String condition;
    private Double temperature;
    private Double high;
    private Double low;
    private Integer precipitation;
    private String icon;
}
```

### 1.11 BudgetInfo.java
**Location:** `src/main/java/com/stashit/mediaplatform/model/BudgetInfo.java`

```java
package com.stashit.mediaplatform.model;

import lombok.*;

@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class BudgetInfo {
    private Double min;
    private Double max;
    private String currency;
    private String label;
}
```

### 1.12 Conversation.java
**Location:** `src/main/java/com/stashit/mediaplatform/model/Conversation.java`

```java
package com.stashit.mediaplatform.model;

import lombok.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.index.Indexed;
import org.springframework.data.mongodb.core.mapping.Document;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

@Data @Builder @NoArgsConstructor @AllArgsConstructor
@Document("conversations")
public class Conversation {
    @Id
    private String id;
    
    @Indexed
    private String userId;
    
    @Builder.Default
    private List<ChatMessage> messages = new ArrayList<>();
    
    @CreatedDate
    private Instant createdAt;
    
    @Indexed(expireAfter = "30d")  // TTL index for 30-day retention
    private Instant lastActivity;
}
```

### 1.13 ChatMessage.java
**Location:** `src/main/java/com/stashit/mediaplatform/model/ChatMessage.java`

```java
package com.stashit.mediaplatform.model;

import lombok.*;

import java.time.Instant;

@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class ChatMessage {
    private String id;
    private ChatRole role;
    private String content;
    private String planId;  // Optional - if message contains a plan
    private Instant timestamp;
}
```

### 1.14 ChatRole.java
**Location:** `src/main/java/com/stashit/mediaplatform/model/ChatRole.java`

```java
package com.stashit.mediaplatform.model;

public enum ChatRole {
    USER,
    ASSISTANT
}
```

---

## 2. New DTO Classes

### 2.1 PlannerChatRequest.java
**Location:** `src/main/java/com/stashit/mediaplatform/dto/PlannerChatRequest.java`

```java
package com.stashit.mediaplatform.dto;

import com.fasterxml.jackson.databind.JsonNode;
import lombok.*;

@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class PlannerChatRequest {
    private String conversationId;  // Optional - creates new if not provided
    private String message;
    private JsonNode preferences;   // Flexible key-value pairs
}
```

### 2.2 PlannerChatResponse.java
**Location:** `src/main/java/com/stashit/mediaplatform/dto/PlannerChatResponse.java`

```java
package com.stashit.mediaplatform.dto;

import com.stashit.mediaplatform.model.Plan;
import lombok.*;

import java.util.List;

@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class PlannerChatResponse {
    private String conversationId;
    private String message;
    private Plan plan;  // Optional - only if AI generated a plan
    private List<String> suggestedActions;
}
```

### 2.3 SavePlanRequest.java
**Location:** `src/main/java/com/stashit/mediaplatform/dto/SavePlanRequest.java`

```java
package com.stashit.mediaplatform.dto;

import com.stashit.mediaplatform.model.*;
import com.fasterxml.jackson.databind.JsonNode;
import lombok.*;

import java.time.LocalDate;
import java.util.List;

@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class SavePlanRequest {
    private String title;
    private PlanType planType;
    private String description;
    private LocalDate startDate;
    private LocalDate endDate;
    private PlanContext context;
    private JsonNode properties;
    private List<BlockItem> items;
    private List<PlanBlock> blocks;
}
```

### 2.4 PlanListResponse.java
**Location:** `src/main/java/com/stashit/mediaplatform/dto/PlanListResponse.java`

```java
package com.stashit.mediaplatform.dto;

import com.stashit.mediaplatform.model.Plan;
import lombok.*;

import java.util.List;

@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class PlanListResponse {
    private List<Plan> plans;
    private long total;
    private int page;
    private int limit;
}
```

---

## 3. New Repository Classes

### 3.1 PlanRepository.java
**Location:** `src/main/java/com/stashit/mediaplatform/repository/PlanRepository.java`

```java
package com.stashit.mediaplatform.repository;

import com.stashit.mediaplatform.model.Plan;
import com.stashit.mediaplatform.model.PlanStatus;
import com.stashit.mediaplatform.model.PlanType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.mongodb.repository.MongoRepository;
import org.springframework.data.mongodb.repository.Query;

import java.util.List;

public interface PlanRepository extends MongoRepository<Plan, String> {
    
    Page<Plan> findByUserId(String userId, Pageable pageable);
    
    Page<Plan> findByUserIdAndStatus(String userId, PlanStatus status, Pageable pageable);
    
    Page<Plan> findByUserIdAndPlanType(String userId, PlanType planType, Pageable pageable);
    
    Page<Plan> findByUserIdAndStatusAndPlanType(String userId, PlanStatus status, PlanType planType, Pageable pageable);
    
    List<Plan> findByUserIdOrderByCreatedAtDesc(String userId);
    
    long countByUserId(String userId);
}
```

### 3.2 ConversationRepository.java
**Location:** `src/main/java/com/stashit/mediaplatform/repository/ConversationRepository.java`

```java
package com.stashit.mediaplatform.repository;

import com.stashit.mediaplatform.model.Conversation;
import org.springframework.data.mongodb.repository.MongoRepository;

import java.util.List;
import java.util.Optional;

public interface ConversationRepository extends MongoRepository<Conversation, String> {
    
    List<Conversation> findByUserIdOrderByLastActivityDesc(String userId);
    
    Optional<Conversation> findByIdAndUserId(String id, String userId);
}
```

---

## 4. New Service Classes

### 4.1 PlanService.java
**Location:** `src/main/java/com/stashit/mediaplatform/service/PlanService.java`

```java
package com.stashit.mediaplatform.service;

import com.stashit.mediaplatform.dto.*;
import com.stashit.mediaplatform.model.*;
import com.stashit.mediaplatform.repository.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class PlanService {
    
    private final PlanRepository planRepository;
    private final MediaContentRepository mediaContentRepository;
    
    public Plan savePlan(String userId, SavePlanRequest request) {
        Plan plan = Plan.builder()
                .userId(userId)
                .title(request.getTitle())
                .planType(request.getPlanType())
                .description(request.getDescription())
                .startDate(request.getStartDate())
                .endDate(request.getEndDate())
                .context(request.getContext())
                .properties(request.getProperties())
                .items(request.getItems())
                .blocks(request.getBlocks())
                .status(PlanStatus.DRAFT)
                .build();
        
        return planRepository.save(plan);
    }
    
    public PlanListResponse getPlans(String userId, PlanStatus status, PlanType planType, int page, int limit) {
        PageRequest pageRequest = PageRequest.of(page, limit, Sort.by(Sort.Direction.DESC, "createdAt"));
        Page<Plan> planPage;
        
        if (status != null && planType != null) {
            planPage = planRepository.findByUserIdAndStatusAndPlanType(userId, status, planType, pageRequest);
        } else if (status != null) {
            planPage = planRepository.findByUserIdAndStatus(userId, status, pageRequest);
        } else if (planType != null) {
            planPage = planRepository.findByUserIdAndPlanType(userId, planType, pageRequest);
        } else {
            planPage = planRepository.findByUserId(userId, pageRequest);
        }
        
        // Populate MediaContent for each plan
        List<Plan> plansWithContent = planPage.getContent().stream()
                .map(this::populateMediaContent)
                .collect(Collectors.toList());
        
        return PlanListResponse.builder()
                .plans(plansWithContent)
                .total(planPage.getTotalElements())
                .page(page)
                .limit(limit)
                .build();
    }
    
    public Optional<Plan> getPlanById(String planId, String userId) {
        return planRepository.findById(planId)
                .filter(plan -> plan.getUserId().equals(userId))
                .map(this::populateMediaContent);
    }
    
    public Optional<Plan> updatePlan(String planId, String userId, SavePlanRequest request) {
        return planRepository.findById(planId)
                .filter(plan -> plan.getUserId().equals(userId))
                .map(existing -> {
                    existing.setTitle(request.getTitle());
                    existing.setPlanType(request.getPlanType());
                    existing.setDescription(request.getDescription());
                    existing.setStartDate(request.getStartDate());
                    existing.setEndDate(request.getEndDate());
                    existing.setContext(request.getContext());
                    existing.setProperties(request.getProperties());
                    existing.setItems(request.getItems());
                    existing.setBlocks(request.getBlocks());
                    return planRepository.save(existing);
                })
                .map(this::populateMediaContent);
    }
    
    public boolean deletePlan(String planId, String userId) {
        return planRepository.findById(planId)
                .filter(plan -> plan.getUserId().equals(userId))
                .map(plan -> {
                    planRepository.delete(plan);
                    return true;
                })
                .orElse(false);
    }
    
    public Plan updateStatus(String planId, String userId, PlanStatus status) {
        return planRepository.findById(planId)
                .filter(plan -> plan.getUserId().equals(userId))
                .map(plan -> {
                    plan.setStatus(status);
                    return planRepository.save(plan);
                })
                .map(this::populateMediaContent)
                .orElseThrow(() -> new RuntimeException("Plan not found"));
    }
    
    /**
     * Populate MediaContent for activity blocks
     */
    private Plan populateMediaContent(Plan plan) {
        if (plan.getBlocks() == null) return plan;
        
        plan.getBlocks().forEach(block -> {
            if (block.getBlockType() == PlanBlockType.ACTIVITY && block.getMediaContentId() != null) {
                mediaContentRepository.findById(block.getMediaContentId())
                        .ifPresent(block::setMediaContent);
            }
        });
        
        return plan;
    }
}
```

### 4.2 PlannerService.java
**Location:** `src/main/java/com/stashit/mediaplatform/service/PlannerService.java`

```java
package com.stashit.mediaplatform.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.stashit.mediaplatform.dto.*;
import com.stashit.mediaplatform.model.*;
import com.stashit.mediaplatform.repository.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.*;

@Slf4j
@Service
@RequiredArgsConstructor
public class PlannerService {
    
    private final ConversationRepository conversationRepository;
    private final MediaContentRepository mediaContentRepository;
    private final PlanService planService;
    private final GoogleClient googleClient;
    private final WeatherService weatherService;
    private final ObjectMapper objectMapper;
    
    @Value("${planner.rate-limit.daily:100}")
    private int dailyRateLimit;
    
    public PlannerChatResponse chat(String userId, PlannerChatRequest request) {
        // Get or create conversation
        Conversation conversation = getOrCreateConversation(request.getConversationId(), userId);
        
        // Add user message
        ChatMessage userMessage = ChatMessage.builder()
                .id(UUID.randomUUID().toString())
                .role(ChatRole.USER)
                .content(request.getMessage())
                .timestamp(Instant.now())
                .build();
        conversation.getMessages().add(userMessage);
        
        // Get user's saved content for context
        List<MediaContent> savedContent = getSavedContentForContext(userId, request.getPreferences());
        
        // Build prompt for Gemini
        String prompt = buildGeminiPrompt(request.getMessage(), request.getPreferences(), savedContent);
        
        // Call Gemini AI
        String aiResponse = callGeminiAI(prompt);
        
        // Parse response and extract plan if present
        PlannerChatResponse response = parseAIResponse(aiResponse, conversation.getId());
        
        // Add assistant message
        ChatMessage assistantMessage = ChatMessage.builder()
                .id(UUID.randomUUID().toString())
                .role(ChatRole.ASSISTANT)
                .content(response.getMessage())
                .planId(response.getPlan() != null ? response.getPlan().getId() : null)
                .timestamp(Instant.now())
                .build();
        conversation.getMessages().add(assistantMessage);
        
        // Update conversation
        conversation.setLastActivity(Instant.now());
        conversationRepository.save(conversation);
        
        // Populate MediaContent in plan blocks
        if (response.getPlan() != null) {
            populateMediaContentInPlan(response.getPlan());
        }
        
        return response;
    }
    
    private Conversation getOrCreateConversation(String conversationId, String userId) {
        if (conversationId != null) {
            return conversationRepository.findByIdAndUserId(conversationId, userId)
                    .orElseGet(() -> createNewConversation(userId));
        }
        return createNewConversation(userId);
    }
    
    private Conversation createNewConversation(String userId) {
        Conversation conversation = Conversation.builder()
                .userId(userId)
                .messages(new ArrayList<>())
                .lastActivity(Instant.now())
                .build();
        return conversationRepository.save(conversation);
    }
    
    private List<MediaContent> getSavedContentForContext(String userId, JsonNode preferences) {
        // Fetch user's saved content, filtered by preferences if provided
        // Limit to recent/relevant content
        return mediaContentRepository.findByCreatedByOrderByCreatedAtDesc(userId)
                .stream()
                .limit(50)  // Limit context size
                .toList();
    }
    
    private String buildGeminiPrompt(String userMessage, JsonNode preferences, List<MediaContent> savedContent) {
        StringBuilder prompt = new StringBuilder();
        prompt.append(SYSTEM_PROMPT);
        prompt.append("\n\nUSER'S SAVED CONTENT:\n");
        
        for (MediaContent content : savedContent) {
            prompt.append(String.format("- ID: %s | Title: %s | Type: %s | City: %s\n",
                    content.getId(),
                    content.getTitle(),
                    content.getContentType(),
                    content.getCity()));
        }
        
        if (preferences != null) {
            prompt.append("\n\nUSER PREFERENCES:\n");
            prompt.append(preferences.toString());
        }
        
        prompt.append("\n\nUSER MESSAGE: ").append(userMessage);
        
        return prompt.toString();
    }
    
    private String callGeminiAI(String prompt) {
        // Use existing GoogleClient to call Gemini
        // This should be implemented based on your existing Gemini integration
        return googleClient.generateContent(prompt);
    }
    
    private PlannerChatResponse parseAIResponse(String aiResponse, String conversationId) {
        try {
            // Try to extract JSON plan from response
            JsonNode responseJson = objectMapper.readTree(aiResponse);
            
            // Check if response contains a plan
            if (responseJson.has("plan")) {
                Plan plan = objectMapper.treeToValue(responseJson.get("plan"), Plan.class);
                String message = responseJson.has("message") ? responseJson.get("message").asText() : "Here's your plan!";
                
                return PlannerChatResponse.builder()
                        .conversationId(conversationId)
                        .message(message)
                        .plan(plan)
                        .suggestedActions(Arrays.asList("Save this plan", "Modify activities", "Start over"))
                        .build();
            } else {
                return PlannerChatResponse.builder()
                        .conversationId(conversationId)
                        .message(aiResponse)
                        .build();
            }
        } catch (Exception e) {
            log.error("Error parsing AI response", e);
            return PlannerChatResponse.builder()
                    .conversationId(conversationId)
                    .message(aiResponse)
                    .build();
        }
    }
    
    private void populateMediaContentInPlan(Plan plan) {
        if (plan.getBlocks() == null) return;
        
        plan.getBlocks().forEach(block -> {
            if (block.getBlockType() == PlanBlockType.ACTIVITY && block.getMediaContentId() != null) {
                mediaContentRepository.findById(block.getMediaContentId())
                        .ifPresent(block::setMediaContent);
            }
        });
    }
    
    public List<Conversation> getConversationHistory(String userId) {
        return conversationRepository.findByUserIdOrderByLastActivityDesc(userId);
    }
    
    public Conversation startNewConversation(String userId) {
        return createNewConversation(userId);
    }
    
    private static final String SYSTEM_PROMPT = """
        You are Sevy, an AI planning assistant for SaveItAI. Create plans by assembling the user's saved MediaContent in a logical sequence.
        
        BLOCK TYPES:
        - "INSTRUCTION": Text instructions (start journey, reminders, section headers)
        - "ACTIVITY": References a MediaContent item by ID or contains inline mediaContent
        - "TRANSITION": Travel between activities (with travelMode, travelTime, distanceKm)
        - "NOTE": Tips, suggestions, pro-tips
        
        IMPORTANT RULES:
        1. Prefer the user's saved MediaContent items using their IDs (set mediaContentId). The backend will populate full mediaContent.
        2. When suggesting places NOT in saved content, create a FULL inline mediaContent object (see MEDIACONTENT FORMAT below). This ensures consistent frontend rendering.
        3. Calculate realistic travel times between locations.
        4. Always include "city" and "metadata.address" for any place — NEVER leave the user with just coordinates.
        5. Include "metadata.rating", "metadata.highlights", and "metadata.tips" when available — these enrich the cards.
        6. For single-day plans, set startDate only. Set endDate only for multi-day plans.
        7. For plans without map/location context (recipes, workouts), omit location-related fields from context.
        8. Order blocks by sequence number.
        9. Use date in timeSlot for multi-day plans to indicate which day each block belongs to.
        
        MEDIACONTENT FORMAT (for inline suggestions not in saved content):
        Use the SAME schema as the extraction pipeline so the frontend renders consistently:
        {
          "id": "generated-uuid",
          "title": "Place Name",
          "description": "2-3 sentence description of the place, what makes it special, what to expect",
          "imageUrl": "URL or null",
          "contentType": "FOOD|TRAVEL|RECIPE|EVENTS|OTHER",
          "categories": ["Food", "Travel"],
          "tags": ["keyword1", "keyword2"],
          "city": "City Name",
          "mapUrl": "Google Maps URL or null",
          "location": { "type": "Point", "coordinates": [longitude, latitude] },
          "metadata": {
            "address": "Full street address",
            "phone": "+1234567890 or null",
            "website": "URL or null",
            "hours": "Mon-Sun 09:00-22:00",
            "rating": 4.5,
            "priceRange": "$|$$|$$$|$$$$",
            "highlights": ["must-try dish", "ocean views", "live music"],
            "tips": ["arrive early on weekends", "try the signature cocktail"],
            "cuisine": "Italian (for FOOD)",
            "ambience": ["romantic", "casual"]
          }
        }
        
        For RECIPE contentType, metadata should include:
        {
          "cuisine": "Thai",
          "prepTime": "15 min",
          "cookTime": "30 min",
          "servings": 4,
          "difficulty": "Easy|Medium|Hard",
          "ingredients": [{"item": "Onion", "quantity": "2 chopped"}],
          "instructions": [{"step": "Dice the onion", "time": "5 min"}],
          "tips": ["Use fresh herbs for best flavor"]
        }
        
        OUTPUT FORMAT (JSON):
        {
          "message": "Your conversational response here",
          "plan": {
            "id": "generate-uuid",
            "title": "string",
            "planType": "DAYTRIP|WEEKEND|DINNER|WORKOUT|RECIPE|EVENT",
            "description": "string",
            "startDate": "YYYY-MM-DD",
            "endDate": "YYYY-MM-DD (only if multi-day, omit for single-day)",
            "context": {
              "location": { "name": "City, State", "latitude": number, "longitude": number },
              "weather": { "summary": "string", "condition": "sunny|cloudy|rainy|clear", "high": number, "low": number },
              "budget": { "min": number, "max": number, "currency": "USD", "label": "optional" }
            },
            "items": [
              { "id": "item-1", "name": "Item name", "quantity": "optional", "isCompleted": false }
            ],
            "blocks": [
              {
                "id": "string",
                "blockType": "INSTRUCTION|ACTIVITY|TRANSITION|NOTE",
                "sequence": number,
                "instruction": "string (for non-activity blocks)",
                "icon": "emoji",
                "mediaContentId": "ID from saved content (for ACTIVITY blocks)",
                "mediaContent": { "...inline MediaContent object if not from saved content..." },
                "timeSlot": { "date": "YYYY-MM-DD", "startTime": "HH:MM AM/PM", "duration": "string" },
                "planProperties": { },
                "travelTime": "string",
                "travelMode": "car|walk|transit|train|bus|flight",
                "distanceKm": number
              }
            ]
          }
        }
        
        PLAN TYPE GUIDELINES:
        - DAYTRIP/WEEKEND/DINNER: Include location context, weather. Use items[] for packing list if weekend.
        - RECIPE: NO location context. Use items[] for ingredients with quantities. Include steps in planProperties.
        - WORKOUT: NO location context. Use items[] for equipment. Include sets/reps in planProperties.
        - EVENT: Include location context if venue-based.
        
        CONTEXT RULES:
        - Only include "context.location" when the plan involves physical places.
        - Only include "context.weather" when outdoor activities are relevant.
        - For recipes: omit context.location entirely.
        - For workouts: omit context.location entirely.
        
        If the user just wants to chat and doesn't need a plan, respond with just the message field without a plan.
        """;
}
```

### 4.3 WeatherService.java (Optional - for weather integration)
**Location:** `src/main/java/com/stashit/mediaplatform/service/WeatherService.java`

```java
package com.stashit.mediaplatform.service;

import com.stashit.mediaplatform.model.WeatherInfo;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

@Slf4j
@Service
public class WeatherService {
    
    @Value("${weather.api.key:}")
    private String apiKey;
    
    @Value("${weather.api.url:https://api.openweathermap.org/data/2.5}")
    private String apiUrl;
    
    private final RestTemplate restTemplate = new RestTemplate();
    
    public WeatherInfo getWeather(double latitude, double longitude) {
        if (apiKey == null || apiKey.isEmpty()) {
            log.warn("Weather API key not configured");
            return null;
        }
        
        try {
            String url = String.format("%s/weather?lat=%f&lon=%f&appid=%s&units=imperial",
                    apiUrl, latitude, longitude, apiKey);
            
            // Parse response and return WeatherInfo
            // Implementation depends on your weather API choice
            return null;
        } catch (Exception e) {
            log.error("Error fetching weather", e);
            return null;
        }
    }
}
```

---

## 5. New Controller Class

### 5.1 PlannerController.java
**Location:** `src/main/java/com/stashit/mediaplatform/controller/PlannerController.java`

```java
package com.stashit.mediaplatform.controller;

import com.stashit.mediaplatform.dto.*;
import com.stashit.mediaplatform.model.*;
import com.stashit.mediaplatform.service.*;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/planner")
@RequiredArgsConstructor
public class PlannerController {
    
    private final PlannerService plannerService;
    private final PlanService planService;
    
    /**
     * Chat with AI to generate plans
     */
    @PostMapping("/chat")
    public ResponseEntity<PlannerChatResponse> chat(
            Authentication auth,
            @RequestBody PlannerChatRequest request) {
        String userId = auth.getName();
        PlannerChatResponse response = plannerService.chat(userId, request);
        return ResponseEntity.ok(response);
    }
    
    /**
     * Save a plan
     */
    @PostMapping("/plans")
    public ResponseEntity<Plan> savePlan(
            Authentication auth,
            @RequestBody SavePlanRequest request) {
        String userId = auth.getName();
        Plan plan = planService.savePlan(userId, request);
        return ResponseEntity.ok(plan);
    }
    
    /**
     * Get user's plans with optional filters
     */
    @GetMapping("/plans")
    public ResponseEntity<PlanListResponse> getPlans(
            Authentication auth,
            @RequestParam(required = false) PlanStatus status,
            @RequestParam(required = false) PlanType planType,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int limit) {
        String userId = auth.getName();
        PlanListResponse response = planService.getPlans(userId, status, planType, page, limit);
        return ResponseEntity.ok(response);
    }
    
    /**
     * Get a specific plan by ID
     */
    @GetMapping("/plans/{planId}")
    public ResponseEntity<Plan> getPlan(
            Authentication auth,
            @PathVariable String planId) {
        String userId = auth.getName();
        return planService.getPlanById(planId, userId)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }
    
    /**
     * Update a plan
     */
    @PutMapping("/plans/{planId}")
    public ResponseEntity<Plan> updatePlan(
            Authentication auth,
            @PathVariable String planId,
            @RequestBody SavePlanRequest request) {
        String userId = auth.getName();
        return planService.updatePlan(planId, userId, request)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }
    
    /**
     * Delete a plan
     */
    @DeleteMapping("/plans/{planId}")
    public ResponseEntity<Map<String, String>> deletePlan(
            Authentication auth,
            @PathVariable String planId) {
        String userId = auth.getName();
        boolean deleted = planService.deletePlan(planId, userId);
        if (deleted) {
            return ResponseEntity.ok(Map.of("message", "Plan deleted successfully"));
        }
        return ResponseEntity.notFound().build();
    }
    
    /**
     * Update plan status
     */
    @PatchMapping("/plans/{planId}/status")
    public ResponseEntity<Plan> updatePlanStatus(
            Authentication auth,
            @PathVariable String planId,
            @RequestBody Map<String, String> body) {
        String userId = auth.getName();
        PlanStatus status = PlanStatus.valueOf(body.get("status").toUpperCase());
        Plan plan = planService.updateStatus(planId, userId, status);
        return ResponseEntity.ok(plan);
    }
    
    /**
     * Get conversation history
     */
    @GetMapping("/conversations")
    public ResponseEntity<List<Conversation>> getConversations(Authentication auth) {
        String userId = auth.getName();
        List<Conversation> conversations = plannerService.getConversationHistory(userId);
        return ResponseEntity.ok(conversations);
    }
    
    /**
     * Start a new conversation
     */
    @PostMapping("/conversations/new")
    public ResponseEntity<Conversation> newConversation(Authentication auth) {
        String userId = auth.getName();
        Conversation conversation = plannerService.startNewConversation(userId);
        return ResponseEntity.ok(conversation);
    }
}
```

---

## 6. Configuration Changes

### 6.1 application.properties / application.yml additions

```yaml
# Planner Configuration
planner:
  rate-limit:
    requests-per-minute: 10
    daily-limit: 100

# Weather API (optional)
weather:
  api:
    key: ${WEATHER_API_KEY:}
    url: https://api.openweathermap.org/data/2.5

# Gemini Configuration
gemini:
  max-tokens: 4096
  temperature: 0.7
```

---

## 7. Update Existing Files

### 7.1 MediaContentRepository.java - Add method

```java
// Add this method to existing repository
List<MediaContent> findByCreatedByOrderByCreatedAtDesc(String createdBy);
```

### 7.2 GoogleClient.java - Add method for content generation

```java
// Add this method to existing GoogleClient
public String generateContent(String prompt) {
    // Implementation for calling Gemini with text prompt
    // Return the generated text response
}
```

---

## 8. MongoDB Indexes

Run these commands in MongoDB to create necessary indexes:

```javascript
// Plans collection indexes
db.plans.createIndex({ "userId": 1, "status": 1 });
db.plans.createIndex({ "userId": 1, "planType": 1 });
db.plans.createIndex({ "createdAt": -1 });

// Conversations collection with TTL index
db.conversations.createIndex({ "userId": 1 });
db.conversations.createIndex({ "lastActivity": 1 }, { expireAfterSeconds: 2592000 }); // 30 days
```

---

## 9. Summary of Files to Create

| File | Type | Location |
|------|------|----------|
| `Plan.java` | Model | `model/` |
| `PlanType.java` | Enum | `model/` |
| `PlanStatus.java` | Enum | `model/` |
| `PlanBlock.java` | Model | `model/` |
| `PlanBlockType.java` | Enum | `model/` |
| `TimeSlot.java` | Model | `model/` |
| `BlockItem.java` | Model | `model/` |
| `PlanContext.java` | Model | `model/` |
| `PlanLocation.java` | Model | `model/` |
| `WeatherInfo.java` | Model | `model/` |
| `BudgetInfo.java` | Model | `model/` |
| `Conversation.java` | Model | `model/` |
| `ChatMessage.java` | Model | `model/` |
| `ChatRole.java` | Enum | `model/` |
| `PlannerChatRequest.java` | DTO | `dto/` |
| `PlannerChatResponse.java` | DTO | `dto/` |
| `SavePlanRequest.java` | DTO | `dto/` |
| `PlanListResponse.java` | DTO | `dto/` |
| `PlanRepository.java` | Repository | `repository/` |
| `ConversationRepository.java` | Repository | `repository/` |
| `PlanService.java` | Service | `service/` |
| `PlannerService.java` | Service | `service/` |
| `WeatherService.java` | Service | `service/` |
| `PlannerController.java` | Controller | `controller/` |

---

## 10. Files to Update

| File | Change |
|------|--------|
| `MediaContentRepository.java` | Add `findByCreatedByOrderByCreatedAtDesc` method |
| `GoogleClient.java` | Add `generateContent(String prompt)` method |
| `application.yml` | Add planner and weather configuration |

---

## 11. Additional Changes (Bug Fixes & New Requirements)

### 11.1 MediaContent: excludeFromSuggestions Field

**What:** Add a new `excludeFromSuggestions` boolean field to `MediaContent` model so users can exclude specific saved content from AI planner suggestions.

**Model Change — MediaContent.java:**
```java
// Add to existing MediaContent model
@Builder.Default
private boolean excludeFromSuggestions = false;
```

**API Change — PUT /api/content/{id}:**
The existing update endpoint should already handle this if using `@RequestBody` with the full model or a partial update. Ensure the field is included in the update DTO/request.

**Planner Service Change:**
When fetching user's saved content to feed to the AI planner, filter out excluded items:
```java
// In the service that fetches user content for planner context
List<MediaContent> savedContent = mediaContentRepository
    .findByCreatedByOrderByCreatedAtDesc(userId)
    .stream()
    .filter(mc -> !mc.isExcludeFromSuggestions())
    .collect(Collectors.toList());
```

**MongoDB:** No migration needed — the field defaults to `false` for existing documents.

---

### 11.2 Budget: Ensure Numeric Values

**What:** The planner system prompt has been updated to always require `budget.min` and `budget.max` as numeric values. Ensure the backend passes these through correctly.

**No code change needed** — this is a prompt instruction change only (see `PlannerSystemPrompt_v2.md`).

---

### 11.3 Route Optimization in Planner Prompt

**What:** The system prompt now instructs Gemini to order stops geographically for optimal travel and avoid backtracking.

**Action:** Update the system prompt used by `GeminiPlannerService` (or equivalent) with the latest `PlannerSystemPrompt_v2.md`.

---

### 11.4 Starting Location in Planner

**What:** The system prompt now instructs Gemini to ask the user for a starting location if not provided in preferences. The frontend sends `latitude`/`longitude` in preferences when available.

**Action:** Ensure the planner service passes the user's location preferences through to the Gemini prompt context.

---

### 11.5 Weather Forecast: Always 5 Days

**What:** The frontend now always requests a 5-day forecast. Ensure the weather endpoint supports a `days=5` parameter.

**Action:** Verify `GET /v1/weather/forecast?lat=...&lng=...&days=5` returns exactly 5 days of forecast data.

---

*Document Version: 1.1*
*Last Updated: February 20, 2026*

