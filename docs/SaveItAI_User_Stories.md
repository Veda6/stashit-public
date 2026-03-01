# SaveIt AI — Complete User Stories Document

**Version:** 1.0  
**Date:** March 1, 2026  
**Product:** SaveIt AI (Mobile App — Android/iOS)  
**Backend:** stashit-service (Spring Boot + MongoDB)

---

## Application Overview

**SaveIt AI** is a mobile bookmarking and content curation platform that enables users to save links and files from any app (YouTube, Instagram, TikTok, Facebook, Chrome, etc.), have them automatically processed and categorized by Google Gemini AI, and rediscover their saved content through multiple consumption surfaces:

- **Home Feed** — Scrollable card-based content feed with category filtering
- **Reels** — TikTok/Shorts-style vertical video player sourced from saved video links
- **Favorites** — Dedicated feed for favorited content
- **Explore Map** — Geographic map view showing content with location data
- **AI Planner** — Chat-based AI assistant that creates personalized plans using only saved content

The app supports **4 processing tiers** (Save Only, Categorize, Full Extract, Summarize) and **5 content types** (Food, Events, Travel, Recipes, Other). Users can organize content with AI-detected categories and their own personal collections (user categories). Smart push notifications surface relevant content based on location proximity and user preferences.

### Tech Stack
- **Frontend:** Flutter (Dart), Android/iOS
- **Backend:** Java 17, Spring Boot, MongoDB, Google Cloud Platform
- **AI:** Google Gemini (content extraction + planning)
- **Auth:** JWT (access + refresh tokens), Google Sign-In
- **Notifications:** Firebase Cloud Messaging (FCM)
- **Video Processing:** yt-dlp (stream URL extraction)
- **Maps:** OpenStreetMap via flutter_map

---

## User Journey 1: Onboarding & Authentication

**Description:** A new user discovers the app, goes through onboarding to understand its value, registers an account, and lands on the home feed. A returning user logs in and is routed directly to the home feed.

**Screens Involved:**
- Splash Screen (`/splash-screen`)
- Onboarding Flow (`/onboarding-flow`)
- Login Screen (`/login`)
- Register Screen (`/register`)
- Forgot Password (`/forgot-password`)
- Auth Wrapper (`/auth-wrapper`)
- Home Feed (`/home-feed`)

---

### Feature 1.1: Splash Screen

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-1.1.1 | As a user, I want to see a branded splash screen when I open the app so I know the app is loading. | Animated logo scales in with opacity transition; progress bar fills; loading text updates through stages ("Initializing…", "Checking authentication…", "Ready to go!"). |
| US-1.1.2 | As a user, I want the app to automatically check my authentication status at startup so I'm routed to the correct screen. | If valid JWT tokens exist → navigate to Auth Wrapper → Home Feed. If no tokens → navigate to Auth Wrapper → Login Screen. |
| US-1.1.3 | As a user, I want to see a retry option if initialization fails so I can recover from errors. | Error state displays "Something went wrong" message with a "Retry" button that restarts the initialization sequence. |

---

### Feature 1.2: Onboarding Flow

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-1.2.1 | As a new user, I want to see feature showcase slides so I understand what the app does before signing up. | 3 horizontally swipeable pages with illustrations: "Save from anywhere", "AI does the work", "Rediscover your saves" — each with title, description, and image. |
| US-1.2.2 | As a new user, I want to skip the feature showcase and jump to permissions so I can get started faster. | "Skip" text button on each showcase slide jumps to the permissions page. |
| US-1.2.3 | As a new user, I want to grant notification, location, and share extension permissions during onboarding. | Permissions page shows 3 permission cards (Notifications, Location, Share Extension) each with "Allow" button that transitions to a "Granted" checkmark state. |
| US-1.2.4 | As a new user, I want to skip permissions and proceed to the app so I'm not blocked from using it. | "Skip for now" text button at the bottom navigates to Home Feed regardless of permission state. "Get Started" button is enabled only when all permissions are granted. |
| US-1.2.5 | As a new user, I want to see a page indicator so I know which onboarding step I'm on. | Dot indicators at the bottom show current page position. Tapping a dot navigates to that page. |

---

### Feature 1.3: Registration

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-1.3.1 | As a new user, I want to register with first name, last name, email, and password so I can create an account. | Form with 4 fields; validation for empty fields and email format; loading indicator during submission; navigates to Home Feed on success; error snackbar on failure. |
| US-1.3.2 | As a new user, I want to register using my Google account so I can sign up without filling a form. | Tapping "Sign up with Google" triggers Google Sign-In flow; backend verifies Google ID token, creates user with Google profile data (name, email, picture), returns JWT tokens; navigates to Home Feed on success. |
| US-1.3.3 | As a new user on the Register screen, I want to navigate to the Login screen if I already have an account. | "Already have an account? Login" link at the bottom navigates to Login Screen. |

---

### Feature 1.4: Login

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-1.4.1 | As a returning user, I want to log in with email and password so I can access my saved content. | Email + password form; loading indicator; JWT access + refresh tokens stored securely (FlutterSecureStorage) on success; navigates to Home Feed. |
| US-1.4.2 | As a returning user, I want to log in with Google so I can access my account quickly. | Google Sign-In flow; backend validates against existing Google-registered account; returns JWT tokens; error if email is registered with password (non-Google). |
| US-1.4.3 | As a user, I want to navigate to Forgot Password if I can't remember my credentials. | "Forgot Password?" link navigates to the Forgot Password screen (placeholder). |
| US-1.4.4 | As a user on the Login screen, I want to navigate to the Register screen if I don't have an account. | "Don't have an account? Register" link navigates to Register Screen. |

---

### Feature 1.5: Token Management & Session

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-1.5.1 | As a user, I want my session to persist across app restarts so I don't have to log in every time. | Access token and refresh token stored in FlutterSecureStorage; checked on app startup by AuthService. |
| US-1.5.2 | As a user, I want my access token to be automatically refreshed when it expires so my session isn't interrupted. | When API returns 401, the app automatically calls `/api/auth/refresh` with the refresh token; if successful, retries the original request with the new access token. |
| US-1.5.3 | As a user, I want to be redirected to Login if my refresh token is also expired. | If refresh fails (invalid/expired refresh token), clear stored tokens and navigate to Login Screen. |

---

## User Journey 2: Saving Content

**Description:** User saves content from external apps (via share intent) or directly within the app (via the + FAB button). They can choose a processing tier, assign personal categories, and add notes. The content is processed asynchronously on the backend.

**Screens Involved:**
- Any screen with share intent listener (Home Feed, Reels, Favorites, Explore, AI Planner)
- Share Extension Interface (`/share-extension-interface`)
- Home Feed (`/home-feed`) — for the + FAB button

---

### Feature 2.1: External Share (Share Intent)

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-2.1.1 | As a user, I want to share a link from any app (YouTube, Instagram, Chrome, etc.) to SaveIt AI so I can save it. | Android share sheet shows SaveIt AI; tapping it opens the Share Extension Interface with the URL pre-filled in the URL field. |
| US-2.1.2 | As a user, I want to share an image or file from any app to SaveIt AI so I can save non-URL content. | Sharing an image/video/file opens the Share Extension Interface with the file path set; URL field is hidden; file info is displayed. |
| US-2.1.3 | As a user, I want the share extension to be available from any screen in the app so I'm never blocked. | All main screens (Home Feed, Reels, Favorites, Explore Map, AI Planner) listen for `ReceiveSharingIntent` stream and navigate to Share Extension Interface when content is shared. |

---

### Feature 2.2: In-App Content Saving (+ Button)

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-2.2.1 | As a user, I want to tap a floating + button on the Home Feed to manually save a URL or file. | Round FAB button on Home Feed opens Share Extension Interface with empty fields. |
| US-2.2.2 | As a user, I want to paste or type a URL into the URL field to save a link. | Text input field accepts URL; clears file selection when URL is entered. |
| US-2.2.3 | As a user, I want to pick a file from my device to upload and save. | "Choose file" button opens system file picker (any file type); clears URL field when file is selected. |

---

### Feature 2.3: Processing Tier Selection

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-2.3.1 | As a user, I want to choose how deeply AI processes my content so I can control speed vs. detail. | 3–4 processing tier cards: **Save Only** (no AI, instant), **Categorize** (title + tags), **Full Extract** (deep AI analysis), **Summarize** (key points — shown only for documents/files). |
| US-2.3.2 | As a user, I want the app to auto-detect and recommend the best processing tier based on my URL/file type. | Video URLs (YouTube, Instagram, TikTok, Facebook) → Full Extract. Document URLs (Medium, GitHub, PDFs) → Save Only. News URLs → Categorize. Files → Full Extract + show Summarize option. Auto-detected tier shows "AUTO" badge. |
| US-2.3.3 | As a user, I want to override the auto-detected tier and select a different one. | Tapping any tier card selects it, regardless of auto-detection. Selected tier determines the CTA button label ("Save", "Save & Categorize", "Save & Extract", "Save & Summarize"). |

---

### Feature 2.4: User Categories (Personal Collections)

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-2.4.1 | As a user, I want to assign my own category/collection tags to content so I can organize it my way. | "Your Collections" section shows previously used user categories as chips. Tapping a chip toggles it on/off. |
| US-2.4.2 | As a user, I want to create a new collection tag while saving content. | "+ New" chip opens an inline text input; pressing enter or checkmark adds the new category to the selected list and the chip set. |
| US-2.4.3 | As a user, I want my user categories to be separate from AI-detected categories. | User categories stored in `userCategories` field on MediaContent; AI categories stored in `categories` field. Both displayed independently on content cards and detail view. |

---

### Feature 2.5: Personal Notes

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-2.5.1 | As a user, I want to add personal notes when saving content so I can remember context. | Multi-line text input field labeled "Personal Notes" with character count. Saved as `personalMessage` on the MediaContent. |

---

### Feature 2.6: Content Submission & Processing

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-2.6.1 | As a user, I want to tap the save button to submit my content for processing. | Button label changes based on tier. Tapping triggers submission; loading spinner shown during API call. |
| US-2.6.2 | As a user, I want content processing to happen in the background so I'm not blocked. | Backend receives the request via `POST /api/content/process`, returns 202 Accepted immediately, processes asynchronously. |
| US-2.6.3 | As a user, I want to be notified when my content is processed so I know when it's ready. | Backend sends FCM push notification on completion: success → "Your content has been processed! Check it out!" with content titles; failure → "Content Processing Failed. Please try again." |
| US-2.6.4 | As a user, I want the share extension to close after successful submission. | On success, slide-down animation closes the bottom sheet; underlying screen is visible. |

---

### Feature 2.7: Backend Processing Logic

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-2.7.1 | As a system, when a URL is submitted with "Save Only" tier, I save it as a bookmark with basic OG metadata (title from URL). | No AI processing; `processingLevel = NONE`; content saved with sourceUrl, personalMessage, userCategories, and minimal metadata. |
| US-2.7.2 | As a system, when a URL is submitted with "Categorize" tier, I use AI to extract title, categories, and tags only. | `processingLevel = QUICK`; Gemini processes with lighter prompt; returns title, categories, tags. |
| US-2.7.3 | As a system, when a URL is submitted with "Full Extract" tier, I use AI to deeply analyze and extract all structured data. | `processingLevel = FULL`; Gemini analyzes video/image/text content; extracts full schema (metadata, location, images, etc.) based on contentType (FOOD, TRAVEL, EVENTS, RECIPE, OTHER). |
| US-2.7.4 | As a system, when a YouTube URL is submitted, I pass the URL directly to Gemini (no download needed). | YouTube URLs identified by UrlAccessibilityService; Gemini can process YouTube URLs natively. |
| US-2.7.5 | As a system, when a non-YouTube URL is submitted, I download the media, upload to GCS temporarily, process with Gemini, then delete the GCS file. | UrlAccessibilityService extracts download URL + headers; GoogleClient streams to GCS; Gemini processes; GCS file deleted after processing. |
| US-2.7.6 | As a system, when a TikTok URL is submitted, I use yt-dlp to download the video with proper headers (TLS fingerprinting workaround). | TikTok CDN blocks Java HttpURLConnection; yt-dlp handles TikTok's anti-bot; downloads lowest quality for processing; uploads to GCS. |
| US-2.7.7 | As a system, when a single source URL yields multiple content items (e.g., a video showcasing 3 restaurants), I create multiple MediaContent entries all linked by the same sourceUrl. | Gemini returns a JSON array; each item creates a separate MediaContent; all share the same sourceUrl for sibling linking. |

---

## User Journey 3: Browsing the Home Feed

**Description:** User lands on the home feed, browses their saved content cards, filters by category, scrolls through infinite content, and interacts with cards (tap, favorite, swipe to share/delete).

**Screens Involved:**
- Home Feed (`/home-feed`)
- Content Detail View (`/content-detail-view`)
- Share Extension Interface (`/share-extension-interface`)

---

### Feature 3.1: Content Feed Display

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-3.1.1 | As a user, I want to see my saved content as a scrollable list of cards so I can browse my collection. | Cards display: category badge(s), user category badge(s) (if present), title, description (truncated), content-type specific metadata, timestamp, favorite icon, share icon. |
| US-3.1.2 | As a user, I want content cards to show both AI-detected categories and my personal categories. | AI category shown as colored badge; user categories shown as separate styled badges with a divider between them. |
| US-3.1.3 | As a user, I want to see a loading skeleton while content is being fetched. | Skeleton card placeholders (shimmer effect) shown while API call is in progress. |
| US-3.1.4 | As a user, I want to see an empty state message if I have no saved content. | Illustration with message "No content saved yet" and CTA to save content. |
| US-3.1.5 | As a user, I want to see an error state with retry option if content loading fails. | Error message displayed with "Try again" button. |

---

### Feature 3.2: Category Filtering

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-3.2.1 | As a user, I want to filter my feed by category so I can find specific types of content. | Horizontally scrollable category chips at the top: "All", "Food", "Travel", "Events", "Recipes", "Other", etc. with count badges. |
| US-3.2.2 | As a user, I want "All" to be selected by default showing all my content. | "All" chip is pre-selected on screen load; shows all content sorted by newest first. |
| US-3.2.3 | As a user, I want the feed to refresh when I select a different category. | Tapping a category chip fetches content filtered by that category from the backend (`GET /api/content/category/{category}`). |

---

### Feature 3.3: Infinite Scroll & Pull-to-Refresh

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-3.3.1 | As a user, I want more content to load automatically as I scroll down. | When scroll position reaches 200px from bottom, next page is fetched (page + 1, size = 10). Skeleton card shown at bottom during loading. |
| US-3.3.2 | As a user, I want to pull down to refresh the feed to see newly saved content. | Pull-to-refresh gesture resets to page 0 and fetches fresh content. |

---

### Feature 3.4: Content Card Actions

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-3.4.1 | As a user, I want to tap a content card to view its full details. | Navigates to Content Detail View with the MediaContent object passed as argument. |
| US-3.4.2 | As a user, I want to swipe a card right to share it. | Slidable action pane reveals a blue "Share" button on right swipe. |
| US-3.4.3 | As a user, I want to swipe a card left to delete it. | Slidable action pane reveals a red "Delete" button on left swipe; confirmation dialog before deletion. |
| US-3.4.4 | As a user, I want to tap the heart icon on a card to toggle its favorite status. | Heart icon toggles between outlined (not favorite) and filled red (favorite); calls `POST /api/content/{id}/favorite/toggle`; haptic feedback on tap. |
| US-3.4.5 | As a user, I want to tap the share icon on a card to share it externally. | Share icon triggers sharing functionality. |

---

### Feature 3.5: App Header

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-3.5.1 | As a user, I want to see the app title "Saveit AI" in the header. | Common header widget displays "Saveit AI" title. |
| US-3.5.2 | As a user, I want to access search from the header. | Search icon in header navigates to Search & Filter screen. |
| US-3.5.3 | As a user, I want to access my profile from the header. | Profile avatar/icon in header navigates to Profile & Settings. |

---

## User Journey 4: Content Detail & Management

**Description:** User taps a content card to view its full details, including AI-extracted metadata, enriched information, tags, personal notes, related content, and action buttons. For unprocessed content ("Save Only"), user can trigger AI processing.

**Screens Involved:**
- Content Detail View (`/content-detail-view`)

---

### Feature 4.1: Content Detail Display

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-4.1.1 | As a user, I want to see the full content details on a scrollable page. | Displays: hero image/video section, content info (title, description, source URL, categories, user categories), enriched metadata, recipe details (if recipe), action buttons, tags, personal notes, AI suggestion toggle. |
| US-4.1.2 | As a user, I want to see the hero media section with the content image or embedded video. | If YouTube URL → embedded YouTube player. If image URL → full-width image. If no valid media → section hidden (broken images not shown). |
| US-4.1.3 | As a user, I want to see content-type specific metadata. | FOOD: address, phone, price range, cuisine, rating, opening hours, menu URL. EVENTS: event date, venue, ticket URL, organizer. TRAVEL: attractions, packing list. RECIPE: ingredients list, step-by-step instructions. OTHER: basic info. |

---

### Feature 4.2: Process with AI (Reprocessing)

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-4.2.1 | As a user, I want to see a "Process with AI" button if my content was saved without AI processing. | Button visible only when `processingLevel == NONE`; styled as prominent CTA with auto_awesome icon. |
| US-4.2.2 | As a user, I want to choose a processing level when reprocessing (Quick Categorize, Full Extraction, Summarize). | Bottom sheet opens with 3 options, each with icon, title, and description. |
| US-4.2.3 | As a user, I want reprocessing to happen in the background with a progress indicator. | After selecting a level, loading spinner shown on detail page; `POST /api/content/{id}/reprocess` called; success snackbar: "AI is processing your content. You'll be notified when ready." |
| US-4.2.4 | As a system, when reprocessing content, I preserve the user's personal notes, user categories, and favorite status. | Backend `reprocessContent()` merges new AI data with existing user data (personalMessage, userCategories, isFavorite). |

---

### Feature 4.3: Tags Management

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-4.3.1 | As a user, I want to see AI-generated tags on my content. | Tags displayed as chips below the content info section. |
| US-4.3.2 | As a user, I want to edit tags on my content (add/remove). | Tags section allows modification; changes saved via `PUT /api/content/{id}`. |

---

### Feature 4.4: Personal Notes (Detail View)

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-4.4.1 | As a user, I want to view and edit my personal notes on the content detail page. | Notes section displays existing note (if any) with edit capability; changes saved via `PUT /api/content/{id}` with `personalMessage` field. |

---

### Feature 4.5: Content Actions

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-4.5.1 | As a user, I want to open the source URL in an external browser/app. | Primary action button for content types opens the source URL via `launchUrl`. |
| US-4.5.2 | As a user, I want to open the map location for food/travel/event content. | Map URL opened in Google Maps app or browser. |
| US-4.5.3 | As a user, I want to call the phone number for a restaurant. | Phone number opened via `tel:` URI scheme. |
| US-4.5.4 | As a user, I want to share this content externally. | Share button triggers share functionality. |
| US-4.5.5 | As a user, I want to delete content from the detail view. | Delete option in overflow menu; confirmation dialog; `DELETE /api/content/{id}` called; navigates back to feed on success. |

---

### Feature 4.6: AI Suggestions Toggle

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-4.6.1 | As a user, I want to exclude specific content from AI suggestions/plans so irrelevant items aren't recommended. | Toggle switch "Exclude from AI suggestions"; calls `PUT /api/content/{id}` with `excludeFromSuggestions: true/false`. |

---

### Feature 4.7: Related Content

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-4.7.1 | As a user, I want to see related content so I can discover similar items in my collection. | Related content section fetches from `GET /api/content/{id}/related?limit=5` and displays as tappable cards that navigate to their own detail views. |

---

## User Journey 5: Search & Discovery

**Description:** User searches their saved content by text, applies filters (date, location, tags, category), sorts results, and uses voice search.

**Screens Involved:**
- Search & Filter (`/search-and-filter`)

---

### Feature 5.1: Text Search

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-5.1.1 | As a user, I want to search my saved content by typing keywords. | Search bar at top with magnifying glass icon; typing triggers search via `POST /api/search` with text query; results displayed as content cards. |
| US-5.1.2 | As a user, I want to see search terms highlighted in results. | Matching text highlighted in title and description using RichText with custom spans. |
| US-5.1.3 | As a user, I want to see recent searches so I can quickly repeat a previous search. | Up to 10 recent searches stored locally; displayed as chips below search bar; tapping a chip re-executes the search. |

---

### Feature 5.2: Voice Search

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-5.2.1 | As a user, I want to search using voice input so I can search hands-free. | Microphone icon in search bar; tapping requests microphone permission; records audio and converts to text; populates search field. |

---

### Feature 5.3: Filters

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-5.3.1 | As a user, I want to filter search results by category. | Category chips displayed below search bar; tapping toggles filter on/off; results update immediately. |
| US-5.3.2 | As a user, I want to filter by date range. | Filter bottom sheet with date range picker; filters results by `createdAt` date. |
| US-5.3.3 | As a user, I want to filter by location/city. | Filter bottom sheet with location input; filters by `city` field on content. |
| US-5.3.4 | As a user, I want to filter by tags. | Filter bottom sheet shows unique tags extracted from current results; multi-select; results filtered to items containing any selected tag. |
| US-5.3.5 | As a user, I want to see a red indicator on the filter button when filters are active. | Filter icon shows dot/badge when any non-category filter is active. |
| US-5.3.6 | As a user, I want to reset all filters at once. | "Reset Filters" button in filter bottom sheet clears all filter selections. |

---

### Feature 5.4: Sort Options

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-5.4.1 | As a user, I want to sort results by relevance (default), date saved, or location. | Sort dropdown/chips with options: Relevance, Date Saved, Location. Sorting applied client-side to current results. |

---

### Feature 5.5: Infinite Scroll in Search

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-5.5.1 | As a user, I want more search results to load as I scroll down. | Pagination support with loading indicator at bottom; next page fetched when scrolling near bottom. |

---

## User Journey 6: Favorites

**Description:** User views and manages their favorited content in a dedicated feed.

**Screens Involved:**
- Favorites Feed (`/favorites`)

---

### Feature 6.1: Favorites Feed

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-6.1.1 | As a user, I want to see a dedicated feed of all my favorited content. | Favorites feed shows only items where `isFavorite == true`; fetched from `GET /api/content/favorites/{category}`. |
| US-6.1.2 | As a user, I want to filter my favorites by category. | Same category filter chips as Home Feed; filters favorites by category. |
| US-6.1.3 | As a user, I want to tap a favorite card to view its details. | Navigates to Content Detail View. |
| US-6.1.4 | As a user, I want infinite scroll and pull-to-refresh in favorites. | Same infinite scroll and pull-to-refresh behavior as Home Feed. |
| US-6.1.5 | As a user, I want to unfavorite content from the favorites feed. | Swiping or toggling favorite removes item from favorites list. |

---

## User Journey 7: Reels (Video Feed)

**Description:** User consumes their saved video content in a TikTok/Shorts-style vertical scrolling player. Videos auto-play, can be muted, and show content links extracted from the same source video.

**Screens Involved:**
- Reels Feed (`/reels`)
- Content Detail View (`/content-detail-view`) — navigated from content pills

---

### Feature 7.1: Video Feed Display

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-7.1.1 | As a user, I want to see my saved videos in a vertical scrolling feed like TikTok/YouTube Shorts. | Full-screen vertical `PageView` showing one video at a time; swipe up/down to navigate between videos. |
| US-7.1.2 | As a user, I want videos to auto-play when I scroll to them. | Active video plays automatically; previous video pauses when scrolled away. |
| US-7.1.3 | As a user, I want to see only unique videos (deduplicated). | Backend deduplicates by sourceUrl; YouTube URLs normalized by video ID; one entry per unique video. |
| US-7.1.4 | As a user, I want to see a loading animation while videos are loading. | Custom "S" logo fill animation (brand logo filling from bottom) centered on black background. |
| US-7.1.5 | As a user, I want to see a "Video Currently Unavailable" message if a video fails to load. | Error state with message, source platform icon, and "Open in [Platform]" link to open source URL externally. |

---

### Feature 7.2: Video Playback

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-7.2.1 | As a user, I want YouTube videos to play via an embedded iframe player. | YouTube URLs rendered in InAppWebView with `youtube-nocookie.com` embed URL, proper referrer policy, and autoplay enabled. |
| US-7.2.2 | As a user, I want non-YouTube videos (Facebook, Instagram, TikTok) to play via native video player with streaming. | Backend extracts CDN stream URL via yt-dlp (`GET /api/content/{id}/stream-url`); native `video_player` renders the stream; fallback to WebView embed if streaming fails. |
| US-7.2.3 | As a user, I want a mute/unmute button on the video. | Mute button (volume icon) positioned on right side above notes button; toggles audio for both native and WebView players. |
| US-7.2.4 | As a user, I want to tap the video to play/pause (native player). | Tap gesture toggles play/pause for native video player. |

---

### Feature 7.3: Video Pre-loading & Performance

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-7.3.1 | As a user, I want the first 3 videos to be pre-loaded so I don't wait. | Backend pre-warms stream URLs for first 3 non-YouTube reels asynchronously when reels endpoint is called. |
| US-7.3.2 | As a user, I want the next batch of videos to load as I scroll near the end. | When scrolled to last 2 reels, next page fetched (`page + 1`); new reels appended to the list. |

---

### Feature 7.4: Content Link Pills (Overlay)

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-7.4.1 | As a user, I want to see which content items were extracted from this video. | Overlay at bottom shows scrollable pills for each sibling MediaContent (items sharing the same sourceUrl); fetched from `GET /api/content/{id}/siblings`. |
| US-7.4.2 | As a user, I want to tap a content pill to navigate to that content's detail view. | Tapping a pill navigates to Content Detail View for that MediaContent. |
| US-7.4.3 | As a user, I want to see the source platform badge on the video. | Badge at bottom-left shows platform name (YouTube, Instagram, TikTok, Facebook) with platform-appropriate icon/color. |

---

### Feature 7.5: Personal Notes (Reels)

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-7.5.1 | As a user, I want to add personal notes to a video, like comments on Shorts. | Notes button (sticky note icon) on right side; tapping opens a half-screen bottom sheet drawer with text input. |
| US-7.5.2 | As a user, I want to see a dot indicator on the notes button if notes already exist. | Dot indicator shown on notes icon when `personalMessage` is not empty. |
| US-7.5.3 | As a user, I want the notes drawer to not cover the video completely. | Drawer opens to 50% screen height; keyboard should not push the drawer off-screen. |
| US-7.5.4 | As a user, I want to save my notes and see a confirmation. | Save button in notes sheet; calls `PUT /api/content/{id}` with `personalMessage`; success confirmation. |

---

## User Journey 8: Explore Map

**Description:** User explores their saved content geographically on an interactive map, filtering by category and viewing content previews at pinned locations.

**Screens Involved:**
- Explore Map (`/explore-map`)
- Content Detail View (`/content-detail-view`)

---

### Feature 8.1: Map Display

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-8.1.1 | As a user, I want to see an interactive map showing my saved content that has location data. | OpenStreetMap rendered via flutter_map; content items with valid location (latitude != 0, longitude != 0) shown as colored markers. |
| US-8.1.2 | As a user, I want to see my current location on the map. | Blue pulsing dot shows current position; uses Geolocator to get device location; default to San Francisco if location unavailable. |
| US-8.1.3 | As a user, I want to center the map on my current location. | "My Location" button re-centers and zooms the map to user's position. |

---

### Feature 8.2: Content Markers

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-8.2.1 | As a user, I want to see colored pins for each saved content with location. | Markers colored by content type: Food → orange, Travel → blue, Events → purple, etc. Favorite items shown in red. |
| US-8.2.2 | As a user, I want to see content-type icons on the markers. | Category-specific icons on pins: restaurant, flight, event, school, music_note, etc. |
| US-8.2.3 | As a user, I want to tap a marker to see a content preview. | Tapping a marker shows a preview card at the bottom of the map with image, title, category, distance, and timestamp. |

---

### Feature 8.3: Map Content Preview

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-8.3.1 | As a user, I want to see distance from my location to a pinned content item. | Preview card shows calculated distance (e.g., "2.3 km", "450 m") using Haversine formula. |
| US-8.3.2 | As a user, I want to tap the preview card to navigate to the full content detail. | Tapping the card navigates to Content Detail View. |
| US-8.3.3 | As a user, I want to dismiss the preview card by tapping elsewhere on the map. | Tapping empty map area closes the preview card. |

---

### Feature 8.4: Map Category Filter

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-8.4.1 | As a user, I want to filter map pins by category. | Horizontally scrollable category chips overlaid on the map: All, Food, Travel, Events. Selecting a category shows only matching pins. |

---

## User Journey 9: AI Planner

**Description:** User interacts with an AI chat assistant (Sevy) to create personalized plans (day trips, dinner nights, workout routines, recipe plans) using only their saved content.

**Screens Involved:**
- AI Planner Chat (`/ai-planner`)
- Content Detail View (`/content-detail-view`) — from plan activity blocks

---

### Feature 9.1: Chat Interface

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-9.1.1 | As a user, I want to interact with an AI assistant via a chat interface. | Chat screen with message bubbles: user messages on right, AI messages on left; auto-scroll to latest message; text input at bottom with send button. |
| US-9.1.2 | As a user, I want to see quick action prompts to get started. | 6 quick action chips: "Weekend trip", "Dinner night", "Day trip", "Workout plan", "Recipe plan", "Surprise me" — each with emoji and pre-written prompt. |
| US-9.1.3 | As a user, I want the AI to use only my saved content for planning. | System prompt enforces: "You ONLY create plans using the user's saved MediaContent. You do NOT generate or suggest new content." Backend fetches up to 50 recent MediaContent items for context. |
| US-9.1.4 | As a user, I want the AI to inform me if my saved content doesn't cover my request. | If no relevant saved content exists, AI responds with helpful message (e.g., "Your saved content doesn't include any recipes. Save some recipes and I'll help you plan your meals!"). |

---

### Feature 9.2: Plan Generation

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-9.2.1 | As a user, I want the AI to generate a structured plan with timed activities. | Plan contains ordered blocks: INSTRUCTION (headers/guidance), ACTIVITY (references saved MediaContent by ID), TRANSITION (travel between stops), NOTE (tips). Each block can have a timeSlot. |
| US-9.2.2 | As a user, I want to see the plan rendered as a visual timeline in the chat. | Plan displayed as a styled card within the chat: title, description, date range, blocks rendered with icons, times, and content previews. |
| US-9.2.3 | As a user, I want activity blocks to show the actual MediaContent details (image, title, description). | Backend populates `mediaContent` field on activity blocks by looking up `mediaContentId`; frontend renders image thumbnail, title, and category for each activity. |

---

### Feature 9.3: Plan Actions

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-9.3.1 | As a user, I want to save a generated plan for later reference. | "Save Plan" button calls `POST /api/planner/plans` with plan data; success snackbar shown. |
| US-9.3.2 | As a user, I want to view the plan route on the Explore Map. | "View on Map" button navigates to Explore Map (future: with plan route highlighted). |
| US-9.3.3 | As a user, I want to tap an activity in the plan to see its full content detail. | Tapping an activity block navigates to Content Detail View for that MediaContent. |

---

### Feature 9.4: Conversation Management

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-9.4.1 | As a user, I want my chat conversation to persist across app restarts. | Messages saved locally (SharedPreferences) and associated with a `conversationId`. Restored on screen init. |
| US-9.4.2 | As a user, I want to start a new conversation. | "New Conversation" button shows confirmation dialog; clears messages and resets `conversationId`. |
| US-9.4.3 | As a user, I want messages to be saved automatically when the app goes to background. | `didChangeAppLifecycleState` listener saves messages on `paused`, `inactive`, and `detached` states. |

---

### Feature 9.5: Rate Limiting

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-9.5.1 | As a system, I want to limit AI planner usage to prevent abuse. | Daily rate limit (configurable, default 100 requests/day) enforced per user on the backend. |

---

## User Journey 10: Notifications

**Description:** User receives push notifications for content processing results, location-based suggestions, and timed digests. User configures notification preferences in Smart Notification Settings.

**Screens Involved:**
- Smart Notifications Settings (`/smart-notifications-settings`)
- Home Feed (notification tap target)

---

### Feature 10.1: Content Processing Notifications

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-10.1.1 | As a user, I want to be notified when my shared content has been processed successfully. | FCM push notification with title "Hey {firstName}, Content Saved!" and body listing processed content titles. Data payload includes content IDs for deep linking. |
| US-10.1.2 | As a user, I want to be notified if content processing fails. | FCM push notification with title "Content Processing Failed" and body "We're sorry, there was an error processing your content. Please try again." |

---

### Feature 10.2: Location-Based Notifications

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-10.2.1 | As a user, I want to receive notifications when I'm near my saved content locations. | Background location tracking (foreground service) checks user proximity against saved content with geofence radius (configurable, default 1km). |
| US-10.2.2 | As a user, I want location-based alerts for food recommendations when near saved restaurants. | Notification: "🍽 Nearby Restaurant: {title} is just {distance}m away!" |
| US-10.2.3 | As a user, I want location-based alerts for travel attractions when near saved places. | Notification: "📍 Nearby Attraction: {title}" |
| US-10.2.4 | As a user, I want location-based alerts for upcoming events near me. | Notification: "🎉 Event Nearby: {title}" |

---

### Feature 10.3: Time-Based Notifications

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-10.3.1 | As a user, I want a morning digest notification with content suggestions. | Configurable morning digest time (default 8:00 AM); notification with curated content suggestions. |
| US-10.3.2 | As a user, I want weekend suggestion notifications. | Saturday/Sunday notifications with weekend activity suggestions from saved content. |

---

### Feature 10.4: In-App Notifications

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-10.4.1 | As a user, I want to see in-app notification banners when I receive a notification while the app is open. | Banner appears at top of screen when FCM message received in foreground; shows title and body; auto-dismisses. |
| US-10.4.2 | As a user, I want to tap in-app notifications to navigate to the relevant content. | Tapping banner navigates to Content Detail View for the notified content. |

---

### Feature 10.5: Smart Notification Settings

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-10.5.1 | As a user, I want to configure location-based alerts (enable/disable, geofence radius, type filters). | Toggles for: Location alerts ON/OFF, geofence radius slider (0.5–5 km), sub-toggles for Travel proximity, Food recommendations, Event reminders. |
| US-10.5.2 | As a user, I want to configure time-based notifications (morning digest, weekend suggestions). | Toggles for: Morning digest ON/OFF with time picker, Weekend suggestions ON/OFF, Event reminders ON/OFF. |
| US-10.5.3 | As a user, I want to configure Do Not Disturb preferences. | Toggles for: Respect system DND, Custom quiet hours with start/end time pickers. |
| US-10.5.4 | As a user, I want to configure notification sound and vibration. | Sound selector (dropdown), Vibration toggle. |
| US-10.5.5 | As a user, I want to check and request notification/location permissions from settings. | Permission status cards showing Granted/Not Granted; "Enable" button to request permission or open system settings. |
| US-10.5.6 | As a user, I want unsaved changes to be warned about before leaving. | Back button shows "Save & Exit" / "Discard" dialog if there are unsaved changes. |
| US-10.5.7 | As a user, I want to reset notification settings to defaults. | "Reset to Defaults" option restores all settings to factory defaults. |

---

## User Journey 11: Profile & Settings

**Description:** User views their profile information, edits personal details, manages privacy/permissions, and signs out.

**Screens Involved:**
- Profile & Settings (`/profile-and-settings`)
- Edit Profile Page (pushed from Profile)
- Smart Notifications Settings (`/smart-notifications-settings`)

---

### Feature 11.1: Profile Overview

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-11.1.1 | As a user, I want to see my profile information (name, email, profile picture). | User header widget shows profile picture (or placeholder), full name, email. |
| US-11.1.2 | As a user, I want to see my usage stats (saved items count, category count). | Stats displayed below profile header; fetched from `GET /api/user/profile/stats`. |

---

### Feature 11.2: Edit Profile

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-11.2.1 | As a user, I want to edit my first name, last name, phone, country, and pincode. | Edit Profile page with form fields; pre-populated with current data; "Save" button calls `PUT /api/user` with UpdateUserRequest. |
| US-11.2.2 | As a user, I want to update my profile picture. | Profile picture URL editable; changes saved to backend. |

---

### Feature 11.3: Privacy & Permissions

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-11.3.1 | As a user, I want to manage location permission from settings. | Location toggle; if disabled, prompts to enable via system dialog or opens app settings if permanently denied. |
| US-11.3.2 | As a user, I want to manage notification permission from settings. | Notification link navigates to Smart Notifications Settings. |

---

### Feature 11.4: About Section

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-11.4.1 | As a user, I want to see app version and about information. | About section displays app version, links to terms/privacy policy. |

---

### Feature 11.5: Sign Out

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-11.5.1 | As a user, I want to sign out of my account. | "Sign Out" button shows confirmation dialog ("Are you sure?"); on confirm: calls `POST /api/user/sign-out` (blacklists JWT), clears local tokens, navigates to Login Screen with all routes cleared from stack. |

---

## User Journey 12: Categories Management

**Description:** User views all content categories with statistics, searches categories, creates custom tags, and navigates to filtered content views.

**Screens Involved:**
- Content Categories (`/content-categories`)

---

### Feature 12.1: Category Statistics

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-12.1.1 | As a user, I want to see all my content categories with item counts. | Fetched from `GET /api/metadata/category-stats`; each category shows name, item count, and 2 recent content titles. |
| US-12.1.2 | As a user, I want to toggle between grid and list view. | View toggle button in header switches between grid cards and list rows. |
| US-12.1.3 | As a user, I want to sort categories by count, name, or recent activity. | Sort button opens sort options; applied client-side. |
| US-12.1.4 | As a user, I want to search within my categories. | Search bar filters categories by name in real-time. |

---

### Feature 12.2: Custom Tags

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-12.2.1 | As a user, I want to create custom tags with a name and color. | "+" button opens tag creation dialog with name input and color picker; tag saved locally. |

---

## User Journey 13: Bottom Navigation

**Description:** User navigates between the 5 main sections of the app using the persistent bottom navigation bar.

**Screens Involved:**
- All main screens (Home Feed, Reels, Favorites, Explore Map, AI Planner)

---

### Feature 13.1: Tab Navigation

| ID | User Story | Acceptance Criteria |
|----|-----------|---------------------|
| US-13.1.1 | As a user, I want to navigate between Home, Reels, Favorites, Explore, and AI Plan using bottom tabs. | 5 tabs with icons and labels: Home (🏠), Reels (▶️), Favs (❤️), Explore (🗺️), AI Plan (✨). Active tab highlighted with primary color. |
| US-13.1.2 | As a user, I want the current tab to be visually highlighted. | Active tab icon and label use primary color; inactive tabs use muted color. |
| US-13.1.3 | As a user, I want navigation to use `pushReplacementNamed` to avoid deep back stacks. | Each tab navigation replaces the current route; back button exits app from any main tab. |

---

## Appendix A: Content Types & Schemas

| Content Type | Category | Metadata Fields |
|-------------|----------|-----------------|
| **FOOD** | Food | address, phone, priceRange, cuisine, rating, openingHours, menuUrl, websiteUrl |
| **EVENTS** | Events | eventDate, venue, ticketUrl, organizer, price, eventType |
| **TRAVEL** | Travel | attractions (list), packingList, bestTimeToVisit, estimatedBudget |
| **RECIPE** | Recipes | ingredients (list), instructions (list), prepTime, cookTime, servings, difficulty, cuisine |
| **OTHER** | Other/Custom | Flexible — any key-value pairs extracted by Gemini |

---

## Appendix B: Processing Tiers

| Tier | API Value | Description | AI Involvement |
|------|-----------|-------------|----------------|
| **Save Only** | `NONE` | Bookmark with basic metadata from URL | None — instant save |
| **Categorize** | `QUICK` | Title, categories, tags extracted | Light AI processing |
| **Full Extract** | `FULL` | Deep analysis — full schema extraction | Full Gemini analysis |
| **Summarize** | `SUMMARIZE` | Key points summary (documents/files) | Full Gemini analysis + summary |

---

## Appendix C: Supported Video Platforms (Reels)

| Platform | URL Patterns | Playback Method |
|----------|-------------|-----------------|
| YouTube | youtube.com, youtu.be | WebView iframe embed (youtube-nocookie.com) |
| Instagram | instagram.com/reel/, instagram.com/p/ | Native player via CDN stream URL |
| TikTok | tiktok.com, vt.tiktok.com | WebView embed / Piped proxy streaming |
| Facebook | facebook.com/watch, /reel, /share, /videos, fb.watch | Native player via CDN stream URL |
| Twitter/X | twitter.com/status, x.com/status | Native player via CDN stream URL |
| Vimeo | vimeo.com | Native player via CDN stream URL |

---

## Appendix D: API Endpoints Summary

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/auth/register` | Register with email/password |
| POST | `/api/auth/login` | Login with email/password |
| POST | `/api/auth/google` | Login/Register with Google |
| POST | `/api/auth/refresh` | Refresh access token |
| POST | `/api/auth/validate` | Validate token |
| GET | `/api/user/me` | Get current user profile |
| PUT | `/api/user` | Update user profile |
| POST | `/api/user/sign-out` | Sign out (blacklist token) |
| POST | `/api/user/fcm-token` | Update FCM device token |
| GET | `/api/user/profile/stats` | Get profile statistics |
| POST | `/api/content/process` | Submit content for AI processing |
| POST | `/api/content/create` | Create content directly |
| GET | `/api/content/{id}` | Get content by ID |
| GET | `/api/content/category/{category}` | List content by category |
| PUT | `/api/content/{id}` | Update content |
| DELETE | `/api/content/{id}` | Delete content |
| POST | `/api/content/{id}/reprocess` | Reprocess with different AI level |
| POST | `/api/content/{id}/favorite/toggle` | Toggle favorite status |
| GET | `/api/content/favorites/{category}` | Get favorites by category |
| GET | `/api/content/{id}/siblings` | Get sibling content (same source) |
| GET | `/api/content/{id}/related` | Get related content |
| GET | `/api/content/reels` | Get deduplicated video reels |
| GET | `/api/content/{id}/stream-url` | Get CDN stream URL for video |
| GET | `/api/content/cities` | Get distinct cities |
| POST | `/api/content/check-url` | Check URL accessibility |
| POST | `/api/search` | Search content |
| GET | `/api/metadata/categories` | Get all categories |
| GET | `/api/metadata/category-stats` | Get category statistics |
| POST | `/api/planner/chat` | Send message to AI planner |
| POST | `/api/planner/plans` | Save a plan |

---

*Document generated on March 1, 2026 — SaveIt AI v1.0*

