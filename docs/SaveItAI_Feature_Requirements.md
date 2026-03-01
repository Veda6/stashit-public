# SaveIt AI — Feature Requirements & User Stories

**Version:** 1.0  
**Date:** March 1, 2026  
**Document Type:** Functional Requirements Specification  
**Platform:** Mobile (Android / iOS) + Backend API

---

## Application Overview

**SaveIt AI** is a mobile content curation platform that lets users save links and files from any source, have them automatically processed and categorized by AI, and rediscover saved content through multiple consumption surfaces. The platform bridges the gap between "saving for later" and actually using saved content.

Users can save content at varying levels of AI involvement — from a simple bookmark to deep AI extraction of structured data (restaurant details, event info, recipes, travel itineraries). Content is surfaced intelligently through location-aware notifications, a video feed, geographic exploration, and an AI planning assistant that builds personalized plans exclusively from the user's saved library.

**Core Surfaces:**
- **Content Feed** — Browsable, filterable feed of all saved content
- **Video Reels** — Short-form video player for saved video links
- **Favorites** — Curated collection of favorited content
- **Explore Map** — Geographic view of location-based content
- **AI Planner** — Conversational AI that plans using saved content only
- **Content Ingestion** — Save from any app with multi-tier AI processing

---

## 1. App Launch & Session Management

The system should handle app initialization, authenticate the user's session, and route them to the appropriate starting point.

### Feature 1.1: App Initialization

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-1.1.1 | As a user, I want to see visual feedback that the app is loading when I open it. | A branded loading screen is displayed during initialization with progress indication. |
| FR-1.1.2 | As a user, I want the app to remember my login session so I don't have to sign in every time. | If the user has a valid session, they are taken directly to the main content feed. If not, they are taken to the login screen. |
| FR-1.1.3 | As a user, I want to be able to recover if the app fails to start properly. | If initialization fails, an error message is shown with an option to retry. |

### Feature 1.2: Session & Token Management

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-1.2.1 | As a user, I want my session to persist across app restarts. | Authentication credentials are stored securely on-device and validated on each launch. |
| FR-1.2.2 | As a user, I want my session to be seamlessly renewed when it expires. | When the access token expires, the system automatically refreshes it without interrupting the user. |
| FR-1.2.3 | As a user, I want to be prompted to log in again only when my session is fully expired. | If both access and refresh tokens are expired or invalid, the user is redirected to the login screen. |

---

## 2. Onboarding

First-time users should be introduced to the app's value proposition and guided to enable essential permissions.

### Feature 2.1: Feature Introduction

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-2.1.1 | As a new user, I want to understand what the app does before I start using it. | A series of introductory pages explain the core value propositions: saving from anywhere, AI processing, and content rediscovery. |
| FR-2.1.2 | As a new user, I want to skip the introduction if I want to get started immediately. | A skip option is available that takes the user directly to the permissions step or the main app. |

### Feature 2.2: Permission Setup

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-2.2.1 | As a new user, I want to be guided to enable essential permissions (notifications, location, share extension). | The app presents each required permission with a clear explanation and an action to enable it. |
| FR-2.2.2 | As a new user, I want to be able to use the app even if I decline some permissions. | All permissions are optional. Features dependent on ungranted permissions degrade gracefully. |
| FR-2.2.3 | As a new user, I want to see confirmation when a permission is successfully granted. | Each permission visually transitions to a "granted" state. |

---

## 3. Authentication

The system should support multiple authentication methods and allow seamless account creation and login.

### Feature 3.1: Account Registration

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-3.1.1 | As a new user, I want to create an account using my email and a password. | The user provides first name, last name, email, and password. On success, the user is logged in and taken to the main app. |
| FR-3.1.2 | As a new user, I want to create an account using my Google identity. | Google authentication creates an account using the Google profile data. The user is logged in and taken to the main app. |
| FR-3.1.3 | As a new user, I want clear feedback if registration fails. | Descriptive error messages are shown for validation failures and server-side errors. |

### Feature 3.2: Login

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-3.2.1 | As a returning user, I want to log in with my email and password. | On success, they are taken to the main app. On failure, a descriptive error is shown. |
| FR-3.2.2 | As a returning user, I want to log in using my Google account. | Authenticates against the existing account. Error shown if the email was registered with a different auth method. |
| FR-3.2.3 | As a user, I want to recover my password if I forget it. | A password recovery flow is available from the login screen. |
| FR-3.2.4 | As a user, I want to navigate between login and registration easily. | Links are provided to switch between the login and registration screens. |

---

## 4. Saving & Ingesting Content

Users should be able to save content (URLs and files) from external apps and from within the app itself, with varying levels of AI processing.

### Feature 4.1: Content Capture

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-4.1.1 | As a user, I want to share a URL from any external app (browser, YouTube, Instagram, etc.) to SaveIt AI. | SaveIt AI appears in the device's share sheet. Selecting it opens the content saving interface with the shared URL pre-populated. |
| FR-4.1.2 | As a user, I want to share a file (image, video, document) from any external app to SaveIt AI. | The content saving interface opens with the file attached. |
| FR-4.1.3 | As a user, I want to manually enter a URL within the app to save content. | An entry point from the main screens opens the content saving interface where I can type or paste a URL. |
| FR-4.1.4 | As a user, I want to upload a file from my device's storage within the app. | A file picker allows selecting any supported file type. |
| FR-4.1.5 | As a user, I want the content saving interface to be accessible regardless of which app screen I'm currently on. | External shares are captured from any screen. The in-app save entry point is accessible from all main sections. |

### Feature 4.2: AI Processing Tiers

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-4.2.1 | As a user, I want to choose how much AI processing is applied to my content. | Four processing levels: **Save Only** (no AI, instant bookmark), **Categorize** (title + tags), **Full Extract** (deep AI with full structured data), **Summarize** (key points summary for documents). |
| FR-4.2.2 | As a user, I want the system to recommend the best processing level based on what I'm saving. | The system detects content type and pre-selects an appropriate tier. Video links → Full Extract. Documents → Save Only. The auto-detected tier is visually indicated. |
| FR-4.2.3 | As a user, I want to override the system's recommendation and select any processing level. | All available tiers are selectable regardless of auto-detection. |

### Feature 4.3: User Categories (Personal Collections)

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-4.3.1 | As a user, I want to assign my own collection labels when saving content. | Previously used collection labels are shown as selectable options. Multiple can be assigned. |
| FR-4.3.2 | As a user, I want to create a new collection label on the fly while saving. | A new label can be created inline and is immediately usable and persisted. |
| FR-4.3.3 | As a user, I want my personal collection labels to be independent from AI-generated categories. | User-assigned collections and AI-assigned categories are stored and displayed as separate taxonomies. |

### Feature 4.4: Personal Notes

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-4.4.1 | As a user, I want to add a personal note when saving content so I can capture context about why I saved it. | A text input is available during the save flow. The note is stored alongside the content. |

### Feature 4.5: Asynchronous Processing & Feedback

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-4.5.1 | As a user, I want content processing to happen in the background so I can continue using the app. | After submitting, the save interface closes immediately. Processing happens server-side asynchronously. |
| FR-4.5.2 | As a user, I want to be notified when my content has been successfully processed. | A push notification lists the content titles that were processed and saved. |
| FR-4.5.3 | As a user, I want to be notified if content processing fails so I can retry. | A push notification indicates the failure with the source URL. |

### Feature 4.6: Content Processing Logic (System)

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-4.6.1 | As a system, I must extract structured data from video, image, and text content using AI. | The AI classifies content into types (Food, Events, Travel, Recipe, Other) and extracts schema-specific metadata. |
| FR-4.6.2 | As a system, I must handle platform-specific restrictions when downloading content for analysis. | YouTube processed natively. TikTok uses specialized tools. Other platforms use extracted CDN URLs with headers. |
| FR-4.6.3 | As a system, I must support extracting multiple content items from a single source. | A single video may yield multiple items (e.g., 3 restaurants). Each is separate, linked by shared source URL. |
| FR-4.6.4 | As a system, I must clean up temporary files after processing. | Temporary cloud storage files are deleted after AI processing completes. |
| FR-4.6.5 | As a system, I must propagate user-provided data to all content items from a single submission. | Personal notes, collection labels, and processing level are applied to all items from one source. |

---

## 5. Content Feed

The primary content consumption surface.

### Feature 5.1: Browsing Content

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-5.1.1 | As a user, I want to browse all my saved content in a scrollable list. | Content displayed as cards with: title, description, AI categories, user collections, metadata, date, favorite status. |
| FR-5.1.2 | As a user, I want visual loading placeholders while content is fetched. | Placeholder cards with shimmer effects during loading. |
| FR-5.1.3 | As a user, I want a helpful message when I have no saved content. | Empty state with message and action to start saving. |
| FR-5.1.4 | As a user, I want an error message with retry if loading fails. | Error state with descriptive message and retry action. |

### Feature 5.2: Filtering

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-5.2.1 | As a user, I want to filter my content feed by category. | Category filters with item counts. Selecting a category refreshes the feed. |
| FR-5.2.2 | As a user, I want all content shown by default. | "All" is the default, showing all content sorted by newest. |

### Feature 5.3: Pagination & Refresh

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-5.3.1 | As a user, I want more content to load automatically as I scroll. | Infinite scroll loads subsequent pages. |
| FR-5.3.2 | As a user, I want to refresh the feed to see newly saved content. | Pull-to-refresh reloads from the beginning. |

### Feature 5.4: Content Card Actions

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-5.4.1 | As a user, I want to open a content item to view its full details. | Selecting a card navigates to the detail view. |
| FR-5.4.2 | As a user, I want the ability to share a content item externally. | A share action allows sharing to other apps. |
| FR-5.4.3 | As a user, I want the ability to delete a content item. | Delete action with confirmation before permanent deletion. |
| FR-5.4.4 | As a user, I want to mark or unmark a content item as favorite. | Favorite toggle persists immediately. |

### Feature 5.5: Header Navigation

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-5.5.1 | As a user, I want to access search from the content feed. | Search entry point navigates to search screen. |
| FR-5.5.2 | As a user, I want to access my profile from the content feed. | Profile entry point navigates to profile & settings. |

---

## 6. Content Detail & Management

Users should be able to view full details of saved content and manage it.

### Feature 6.1: Content Display

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-6.1.1 | As a user, I want to see all details of a saved content item. | Detail page: media, title, description, source URL, AI categories, user categories, all metadata. |
| FR-6.1.2 | As a user, I want to see content-type specific information. | Food: address, phone, price, cuisine, rating, hours, menu. Events: date, venue, tickets. Travel: attractions, packing list. Recipes: ingredients, instructions. |
| FR-6.1.3 | As a user, I want to see related content from my library. | Related items shown for cross-discovery. |
| FR-6.1.4 | As a user, I want broken or missing images handled gracefully. | Image section hidden if no valid image. |

### Feature 6.2: AI Reprocessing

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-6.2.1 | As a user, I want to process a previously-saved-only item with AI. | For "Save Only" content, an AI processing option is prominently available. |
| FR-6.2.2 | As a user, I want to choose reprocessing level. | Options: Quick Categorize, Full Extraction, Summarize. |
| FR-6.2.3 | As a user, I want my personal data preserved when reprocessing. | Notes, collection labels, favorite status are never overwritten. |
| FR-6.2.4 | As a user, I want notification when reprocessing completes. | Push notification on completion. |

### Feature 6.3: Content Editing & Actions

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-6.3.1 | As a user, I want to view and edit my personal notes on a content item. | Notes displayed and editable; changes persisted. |
| FR-6.3.2 | As a user, I want to view and edit tags on a content item. | Tags displayed as editable items; add/remove saved. |
| FR-6.3.3 | As a user, I want to open the original source of the content. | Opens source URL externally. |
| FR-6.3.4 | As a user, I want to open map directions for location-based content. | Opens location in a maps application. |
| FR-6.3.5 | As a user, I want to call a business directly from its content detail. | Initiates a phone call for food content with phone numbers. |
| FR-6.3.6 | As a user, I want to delete a content item from its detail page. | Delete with confirmation; navigates back. |
| FR-6.3.7 | As a user, I want to exclude specific content from AI planning suggestions. | Toggle marks content as excluded from the AI Planner. |

---

## 7. Search & Discovery

Users should find specific saved content through text, voice, and filters.

### Feature 7.1: Text & Voice Search

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-7.1.1 | As a user, I want to search my saved content by keywords. | Queries across titles, descriptions, tags, metadata. Results with highlighted matches. |
| FR-7.1.2 | As a user, I want to search using voice input. | Voice converts to text query and executes search. |
| FR-7.1.3 | As a user, I want to see my recent searches. | Up to 10 recent searches stored and accessible. |

### Feature 7.2: Filtering & Sorting

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-7.2.1 | As a user, I want to filter search results by category. | Category filters narrow results. |
| FR-7.2.2 | As a user, I want to filter by date range. | Date range filter by save date. |
| FR-7.2.3 | As a user, I want to filter by city/location. | Location filter by city. |
| FR-7.2.4 | As a user, I want to filter by tags. | Tag selection from current results. |
| FR-7.2.5 | As a user, I want a visual indicator when filters are active. | Indicator shown when filters applied. |
| FR-7.2.6 | As a user, I want to reset all filters at once. | Reset clears all active filters. |
| FR-7.2.7 | As a user, I want to sort results by relevance, date, or location. | Sort options with relevance as default. |

---

## 8. Favorites

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-8.1.1 | As a user, I want a dedicated section for favorited content. | Separate feed of favorited items. |
| FR-8.1.2 | As a user, I want to filter favorites by category. | Same category filtering as main feed. |
| FR-8.1.3 | As a user, I want to open a favorite to view details. | Navigates to content detail. |
| FR-8.1.4 | As a user, I want to remove an item from favorites. | Unfavoriting removes from collection (not deleted). |
| FR-8.1.5 | As a user, I want infinite scroll and pull-to-refresh. | Same pagination and refresh as main feed. |

---

## 9. Video Reels

Users consume saved video content in a short-form vertical video feed. Videos stream from the original platform — nothing is hosted by SaveIt AI.

### Feature 9.1: Video Feed

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-9.1.1 | As a user, I want a vertical, full-screen, scrollable video feed from my saved videos. | Only video platform content included. One video at a time; scroll to advance. |
| FR-9.1.2 | As a user, I want videos to auto-play when I scroll to them. | Active video plays; previous pauses. |
| FR-9.1.3 | As a user, I want only unique videos (no duplicates). | Deduplicated server-side. |
| FR-9.1.4 | As a user, I want loading feedback while a video prepares. | Branded loading animation. |
| FR-9.1.5 | As a user, I want clear indication when a video is unavailable. | Error message with option to open in original platform. |

### Feature 9.2: Video Playback

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-9.2.1 | As a user, I want YouTube videos to play in high quality. | Embedded player with autoplay and controls. |
| FR-9.2.2 | As a user, I want non-YouTube videos to play within the app. | System resolves CDN stream URL; fallback to embedded player. |
| FR-9.2.3 | As a user, I want to mute and unmute video audio. | Mute toggle on each video. |
| FR-9.2.4 | As a user, I want to play/pause the video. | Tap toggles play/pause. |

### Feature 9.3: Performance

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-9.3.1 | As a user, I want the first several videos ready with minimal wait. | Initial batch pre-resolved for immediate playback. |
| FR-9.3.2 | As a user, I want additional videos to load as I scroll. | Next batch fetched and pre-resolved as user nears the end. |

### Feature 9.4: Content Discovery from Videos

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-9.4.1 | As a user, I want to see all content items extracted from the current video. | Links to sibling content displayed on the video. |
| FR-9.4.2 | As a user, I want to navigate to any extracted content's detail page. | Selecting a link opens the detail page. |
| FR-9.4.3 | As a user, I want to see which platform a video comes from. | Source platform indicated on each video. |

### Feature 9.5: Personal Notes on Videos

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-9.5.1 | As a user, I want to add personal notes to a video. | Notes action opens text input. Notes saved to server. |
| FR-9.5.2 | As a user, I want an indicator if notes already exist for a video. | Visual indicator when notes are present. |

---

## 10. Explore Map

Users explore saved content geographically on an interactive map.

### Feature 10.1: Map & Location

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-10.1.1 | As a user, I want my saved content plotted on an interactive map. | All content with geolocation shown as markers. |
| FR-10.1.2 | As a user, I want to see my current location on the map. | User position indicated (requires permission). |
| FR-10.1.3 | As a user, I want to center the map on my location. | "My location" action re-centers and zooms. |

### Feature 10.2: Markers & Preview

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-10.2.1 | As a user, I want markers visually distinguished by content type. | Different colors/icons by category. Favorites additionally distinguished. |
| FR-10.2.2 | As a user, I want a content preview when I select a marker. | Preview with image, title, category, distance, timestamp. |
| FR-10.2.3 | As a user, I want to navigate from the preview to full content detail. | Selecting preview opens detail page. |
| FR-10.2.4 | As a user, I want to dismiss the preview. | Tapping elsewhere closes it. |

### Feature 10.3: Map Filtering

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-10.3.1 | As a user, I want to filter map markers by category. | Category filters limit visible markers. |

---

## 11. AI Planner

A conversational AI that creates personalized plans using exclusively the user's saved content.

### Feature 11.1: Conversational Interface

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-11.1.1 | As a user, I want to request plans through a chat interface. | Natural language requests; AI responds with text and/or structured plans. |
| FR-11.1.2 | As a user, I want quick-start prompts. | Pre-defined options: weekend trip, dinner night, day trip, workout, recipe plan, surprise me. |
| FR-11.1.3 | As a user, I want the AI to plan using only my saved content. | Plans reference specific saved items. No fabricated or external recommendations. |
| FR-11.1.4 | As a user, I want the AI to inform me when my content is insufficient. | Clear message explaining what's missing; suggests what to save. |
| FR-11.1.5 | As a user, I want partial plans with identified gaps. | AI uses available content and explicitly identifies unfillable parts. |

### Feature 11.2: Plan Structure

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-11.2.1 | As a user, I want structured plans with timed, ordered activities. | Blocks: Instruction (guidance), Activity (saved content reference), Transition (travel/breaks), Note (tips). Each can have time slots. |
| FR-11.2.2 | As a user, I want the plan displayed as a readable timeline. | Structured display with title, date range, ordered blocks with icons, times, content previews. |
| FR-11.2.3 | As a user, I want activity blocks to show the actual saved content details. | Activities display image, title, description, category from the referenced saved content. |

### Feature 11.3: Plan Actions

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-11.3.1 | As a user, I want to save a generated plan. | Save action persists the plan. |
| FR-11.3.2 | As a user, I want to view the planned route on a map. | Map action shows plan locations. |
| FR-11.3.3 | As a user, I want to navigate from a plan activity to its content detail. | Selecting an activity opens the content detail. |

### Feature 11.4: Conversation Persistence

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-11.4.1 | As a user, I want conversation history preserved across sessions. | Messages saved locally and restored. |
| FR-11.4.2 | As a user, I want to start a fresh conversation. | New conversation action with confirmation. |
| FR-11.4.3 | As a user, I want auto-save when the app goes to background. | Messages persisted on app suspend/close. |

### Feature 11.5: Usage Limits

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-11.5.1 | As the platform, I want to limit daily AI planner usage per user. | Configurable rate limit enforced server-side. User informed when exceeded. |

---

## 12. Notifications & Alerts

Proactive surfacing of relevant saved content through push notifications.

### Feature 12.1: Processing Notifications

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-12.1.1 | As a user, I want notification when content is processed. | Push notification with content titles on success. |
| FR-12.1.2 | As a user, I want notification if processing fails. | Push notification with source URL on failure. |

### Feature 12.2: Location-Based Notifications

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-12.2.1 | As a user, I want alerts when near a saved restaurant. | Proximity notification with place name and distance. |
| FR-12.2.2 | As a user, I want alerts when near a saved travel attraction. | Proximity notification with attraction name. |
| FR-12.2.3 | As a user, I want alerts when near a saved event venue. | Proximity notification with event name. |

### Feature 12.3: Time-Based Notifications

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-12.3.1 | As a user, I want a morning digest with content suggestions. | Configurable morning notification with curated suggestions. |
| FR-12.3.2 | As a user, I want weekend activity suggestions. | Weekend notifications with saved content suggestions. |

### Feature 12.4: In-App Notifications

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-12.4.1 | As a user, I want in-app banners when the app is in foreground. | Non-intrusive banner; auto-dismisses. |
| FR-12.4.2 | As a user, I want to tap notifications to navigate to content. | Tapping navigates to content detail. |

### Feature 12.5: Notification Preferences

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-12.5.1 | As a user, I want to configure location-based alerts and proximity radius. | Toggle on/off, radius slider (0.5–5 km), sub-type toggles. |
| FR-12.5.2 | As a user, I want to configure time-based notifications. | Morning digest, weekend suggestions, event reminders — each toggleable with time config. |
| FR-12.5.3 | As a user, I want Do Not Disturb controls. | System DND respect, custom quiet hours. |
| FR-12.5.4 | As a user, I want to choose notification sound and vibration. | Sound selector and vibration toggle. |
| FR-12.5.5 | As a user, I want to manage permissions from within the app. | Permission status with enable actions. |
| FR-12.5.6 | As a user, I want unsaved changes warning when leaving settings. | Prompt to save or discard. |
| FR-12.5.7 | As a user, I want to reset notification settings to defaults. | Reset action restores factory defaults. |

---

## 13. Profile & Account Management

### Feature 13.1: Profile

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-13.1.1 | As a user, I want to view my profile (name, email, picture). | Profile screen with personal info. |
| FR-13.1.2 | As a user, I want to see usage statistics. | Saved items count, categories count. |
| FR-13.2.1 | As a user, I want to edit my personal details. | Edit name, phone, country, pincode with save. |
| FR-13.2.2 | As a user, I want to update my profile picture. | Picture changeable and persisted. |
| FR-13.3.1 | As a user, I want to manage permissions from settings. | Permission status with enable/system settings redirect. |
| FR-13.4.1 | As a user, I want to sign out. | Confirmation; session invalidated; credentials cleared; returns to login. |
| FR-13.4.2 | As a user, I want to see app version and about info. | Version, terms, privacy policy links. |

---

## 14. Categories & Tags Management

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-14.1.1 | As a user, I want to see all categories with statistics. | Each category with item count and recent item titles. |
| FR-14.1.2 | As a user, I want different view layouts for categories. | Grid and list views with toggle. |
| FR-14.1.3 | As a user, I want to sort categories. | By count, name, or recent activity. |
| FR-14.1.4 | As a user, I want to search categories. | Real-time filtering by name. |
| FR-14.2.1 | As a user, I want to create custom tags with name and color. | Tag creation with name and color picker. |

---

## 15. Navigation

| ID | User Story | Expected Behavior |
|----|-----------|-------------------|
| FR-15.1.1 | As a user, I want to navigate between Feed, Reels, Favorites, Explore, and AI Planner. | Persistent navigation on all main screens with icons and labels. Active section highlighted. |
| FR-15.1.2 | As a user, I want fast navigation without excessive history accumulation. | Section switching replaces current view. |

---

## Appendix A: Content Types

| Content Type | Category | Key Metadata |
|-------------|----------|--------------|
| FOOD | Food | Address, phone, price range, cuisine, rating, hours, menu URL |
| EVENTS | Events | Event date, venue, ticket URL, organizer, price |
| TRAVEL | Travel | Attractions, packing list, best time to visit, budget |
| RECIPE | Recipes | Ingredients, instructions, prep/cook time, servings, difficulty |
| OTHER | Other | Flexible AI-extracted key-value pairs |

## Appendix B: Processing Tiers

| Tier | Speed | What It Does | AI |
|------|-------|-------------|-----|
| Save Only | Instant | Bookmark with basic URL metadata | None |
| Categorize | Fast | Title, categories, tags | Light AI |
| Full Extract | Moderate | Full schema extraction per content type | Full AI |
| Summarize | Moderate | Key-point summaries for documents | Full AI + Summary |

## Appendix C: Supported Video Platforms

| Platform | Notes |
|----------|-------|
| YouTube | Embedded player |
| Instagram | CDN stream URL |
| TikTok | Special CDN handling required |
| Facebook | CDN stream URL |
| Twitter / X | CDN stream URL |
| Vimeo | CDN stream URL |

---

*SaveIt AI — Feature Requirements & User Stories v1.0 — March 1, 2026*

