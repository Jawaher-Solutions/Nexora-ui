# Nexora Flutter App — Execution Plan

> Based on: `İmplementation.md` | Target: iOS + Android | Stack: Flutter 3.x + Riverpod + Signal Protocol

---

## Phase 1 — Project Initialization

**Goal:** Bootstrap the Flutter project with all dependencies and folder structure.

### Steps
1. Run `flutter create nexora_app` inside `Nexora-ui/`
2. Replace `pubspec.yaml` with all packages from Section 2.1 + 2.2
3. Create `analysis_options.yaml` using `very_good_analysis`
4. Create `build.yaml` for `build_runner` config
5. Create folder skeleton under `lib/`:
   - `core/config/`, `core/network/`, `core/storage/`, `core/error/`, `core/router/`, `core/theme/`, `core/utils/`
   - `features/auth/`, `features/feed/`, `features/video/`, `features/social/`, `features/profile/`, `features/messaging/`, `features/notifications/`, `features/search/`
   - `shared/widgets/`, `shared/providers/`
6. Create `assets/fonts/`, `assets/images/`, `assets/env/`
7. Create `.env` with `NEXORA_API_URL`, `NEXORA_ENV`, `NEXORA_APP_VERSION`, `FIREBASE_PROJECT_ID`
8. Create `core/config/env.dart` — reads `.env` via `flutter_dotenv`, fails fast if any key missing
9. Create `core/config/constants.dart` — `API_BASE_URL`, pagination defaults, video size limit (500MB)

### Validation
- `flutter pub get` — no errors
- `flutter analyze` — no lint errors
- App launches on emulator

---

## Phase 2 — Network Layer (Dio + Retrofit + JWT)

**Goal:** All API communication infrastructure ready before any feature code.

### Steps
1. Create `core/network/api_exception.dart` — `ApiException(message, statusCode)`
2. Create `core/network/dio_client.dart`:
   - Dio singleton with `BaseOptions` (baseUrl from env, timeouts)
   - `JwtInterceptor`: attaches `Authorization: Bearer` on every request
   - On 401: calls refresh endpoint → saves new tokens → retries original request
   - On refresh failure: clears secure storage → redirects to `/login`
   - Certificate pinning via `SecurityContext` + `IOHttpClientAdapter`
3. Create `core/network/api_client.dart` — Retrofit abstract class with ALL endpoints:
   - Auth: `register`, `login`, `refresh`, `logout`, `me`
   - Videos: `requestUpload`, `confirmUpload`, `getFeed`, `like`, `dislike`, `share`, `flag`, `delete`
   - Social: `follow`, `unfollow`, `getComments`, `postComment`, `postReply`, `getNotifications`
   - Messages: `sendMessage`, `getConversations`, `getConversation`, `lookupPublicKey`
   - E2EE: `uploadIdentityKey`, `uploadSignedPreKey`, `uploadPreKeys`, `getPreKeyBundle`, `rotateSignedPreKey`, `getKeyStatus`
4. Run `flutter pub run build_runner build` to generate Retrofit client

### Validation
- Build runner produces no errors
- `flutter analyze` clean
- `DioClient` initializes without crash

---

## Phase 3 — Auth Feature + E2EE Key Generation + Routing

**Goal:** Users can register (with key gen), login, and the app redirects correctly.

### Steps
1. Create `core/storage/secure_storage.dart` — wrapper around `flutter_secure_storage`
2. Create `core/storage/hive_storage.dart` — initialize Hive boxes
3. Create `features/auth/domain/entities/user.dart` — pure Dart `User` entity
4. Create `features/auth/domain/repositories/auth_repository.dart` — abstract class
5. Create `features/auth/data/models/user_model.dart` + `auth_response.dart` — freezed + json
6. Create `features/auth/data/repositories/auth_repository_impl.dart`
7. Create `features/messaging/data/crypto/e2ee_service.dart`:
   - `generateKeyPair()` — X25519 via `cryptography` package
   - `saveIdentityKeyPair()` / `loadIdentityKeyPair()` — to secure storage
   - `generateSignedPreKey()` + `generateOneTimePreKeys(10)`
   - `rotateSignedPreKey()`, `getPreKeyCount()`
   - Stubs for `deriveSessionKey`, `encryptMessage`, `decryptMessage` (completed Phase 10)
8. Create `features/auth/presentation/providers/auth_notifier.dart`:
   - `AuthNotifier extends AsyncNotifier<User?>`
   - `login()`, `register()` (calls E2eeService during register), `logout()`, `checkSession()`
9. Create screens:
   - `splash_screen.dart` — 2s logo → token check → redirect
   - `login_screen.dart` — form + validation
   - `register_screen.dart` — 3-step progress (keys → account → upload keys)
10. Create `core/router/routes.dart` — all `AppRoutes` constants
11. Create `core/router/router.dart` — GoRouter with auth redirect, all routes declared

### Validation
- Register flow works end-to-end with backend
- Login → redirected to `/feed`
- Unauthenticated user → redirected to `/login`

---

## Phase 4 — Theme + Shared Widgets + Bottom Navigation

**Goal:** Design system and reusable components ready for all features.

### Steps
1. Create `core/theme/app_colors.dart` — brand palette (dark theme primary)
2. Create `core/theme/app_text_styles.dart` — typography scale (Inter font)
3. Create `core/theme/app_theme.dart` — light + dark `ThemeData`
4. Create shared widgets:
   - `shared/widgets/app_avatar.dart` — avatar with initials fallback
   - `shared/widgets/app_button.dart` — primary, secondary, text variants
   - `shared/widgets/app_text_field.dart` — styled input with validation
   - `shared/widgets/loading_overlay.dart`
   - `shared/widgets/error_widget.dart` — error + retry button
   - `shared/widgets/empty_state.dart`
5. Create `shared/providers/connectivity_provider.dart` — `isOnlineProvider`
6. Update `app.dart` — `MaterialApp.router` with GoRouter + ProviderScope + theme
7. Add `ShellRoute` in router for bottom navigation (Feed, Search, Upload, Notifications, Profile)

### Validation
- App shows branded splash screen with dark theme
- Bottom navigation bar visible
- All shared widgets render correctly

---

## Phase 5 — Feed Feature (Short + Long Form)

**Goal:** Users can scroll through video feeds.

### Steps
1. Create `features/feed/data/models/video_model.dart` — freezed + json
2. Create `features/feed/domain/entities/video.dart`
3. Create `features/feed/domain/repositories/feed_repository.dart` — abstract
4. Create `features/feed/data/repositories/feed_repository_impl.dart` — calls `GET /videos/feed`
5. Create providers:
   - `shortFeedProvider` — paginated `AsyncNotifierProvider`
   - `longFeedProvider` — paginated list
6. Create widgets:
   - `feed_skeleton.dart` — shimmer loading
   - `video_card.dart` — card for long feed
7. Create `short_feed_screen.dart`:
   - `PageView.builder` vertical
   - Preloads next 2 videos
   - `infinite_scroll_pagination` integration
8. Create `long_feed_screen.dart` — ListView with `VideoTile`

### Validation
- Short feed shows vertical scroll with real videos
- Long feed shows list
- Skeleton shown during loading
- Empty state shown when no videos

---

## Phase 6 — Video Player + Engagement Actions

**Goal:** Full-screen video playback with like/dislike/share/flag/comment.

### Steps
1. Create `features/video/domain/repositories/video_repository.dart` — abstract
2. Create `features/video/data/repositories/video_repository_impl.dart` — like, dislike, share, flag, delete
3. Create providers:
   - `videoDetailProvider(videoId)` — `FutureProvider`
   - `engagementProvider(videoId)` — `NotifierProvider` with optimistic updates
4. Create widgets:
   - `like_button.dart` — animated heart
   - `share_button.dart`, `flag_button.dart`, `dislike_button.dart`
5. Create `video_player_screen.dart`:
   - `video_player` with custom controls
   - Right-side engagement buttons
   - Bottom creator info + expandable description
   - `CommentsBottomSheet` trigger (stub, completed Phase 8)

### Validation
- Video plays on tap
- Like toggles with animation and optimistic count update
- Share opens system share sheet
- Flag shows confirmation dialog

---

## Phase 7 — Upload Feature

**Goal:** Users can record or pick a video and upload it.

### Steps
1. Create `features/video/data/models/upload_models.dart`:
   - `UploadState` sealed class: requesting, uploading(progress), confirming, done, error
2. Create `upload_notifier.dart`:
   - `UploadNotifier extends AsyncNotifier<UploadState>`
   - 4-step state machine with `onProgress` callback
3. Create `upload_screen.dart`:
   - Step 1: Camera or Gallery picker
   - Step 2: Preview + title + description + type selector
   - Step 3: Progress bar during upload
   - Step 4: "Under Review" confirmation
4. Handle permissions: camera + microphone via `permission_handler`
5. Integrate `connectivity_provider` — show offline snackbar if no network
6. Direct-to-R2 upload: `Dio.put(presignedUrl, data: file.readAsBytesSync())`

### Validation
- Permission dialog appears on first upload
- Gallery pick → preview shown
- Progress bar animates during upload
- "Under Review" screen shown after confirm

---

## Phase 8 — Profile + Social Features

**Goal:** Own profile, other profiles, follow/unfollow, comments.

### Steps
1. Create `features/profile/domain/repositories/profile_repository.dart`
2. Create `features/profile/data/repositories/profile_repository_impl.dart`
3. Create providers: `myProfileProvider`, `profileProvider(userId)`
4. Create screens: `my_profile_screen.dart`, `user_profile_screen.dart`, `edit_profile_screen.dart`
5. Create widgets: `video_grid.dart`, `profile_stats.dart`
6. Create `features/social/domain/repositories/social_repository.dart`
7. Create `features/social/data/repositories/social_repository_impl.dart` — follow, unfollow, comments, replies
8. Create providers: `commentsProvider`, `followProvider`
9. Create `comments_screen.dart` — `DraggableScrollableSheet` with threaded replies
10. Create `follow_button.dart` — optimistic update
11. Create `FollowersScreen` + `FollowingScreen`

### Validation
- Own profile shows video grid with counts
- Follow button changes to "Following" optimistically
- Comments bottom sheet opens with threaded replies
- Edit profile saves and updates UI

---

## Phase 9 — Notifications + FCM Push

**Goal:** In-app notifications list + FCM push for background alerts.

### Steps
1. Create `features/notifications/data/models/notification_model.dart` — freezed, type enum (LIKE, COMMENT, FOLLOW, MODERATION)
2. Create `features/notifications/domain/repositories/notification_repository.dart`
3. Create `features/notifications/data/repositories/notification_repository_impl.dart`
4. Create providers: `notificationsProvider`, `unreadCountProvider` (drives badge)
5. Create `notifications_screen.dart` + `notification_tile.dart` + `notification_badge.dart`
6. Integrate `firebase_core` + `firebase_messaging`:
   - Initialize in `main.dart`
   - Request notification permission
   - Background handler: `FirebaseMessaging.onBackgroundMessage`
   - Foreground handler: `flutter_local_notifications` to show in-app banner
   - On tap: navigate via GoRouter

### Validation
- Notifications list loads from backend
- Unread badge shows correct count
- FCM push arrives when app is backgrounded
- Tapping push navigates correctly

---

## Phase 10 — E2EE Messaging (Complete)

**Goal:** Fully encrypted chat using Signal Protocol (X3DH + AES-256-GCM).

### Steps
1. Complete `e2ee_service.dart`:
   - `deriveSessionKey(bundle)` — X3DH: EphemeralKey + IdentityKey + SignedPreKey + OneTimePreKey → HKDF → AES-256-GCM key
   - `encryptMessage(plaintext, recipientId)` — AES-256-GCM, returns `base64(iv + ciphertext + tag)`
   - `decryptMessage(ciphertext, senderId)` — throws `CryptoException` on bad key
   - Session key in Hive encrypted box keyed by `recipientId`
2. Create `features/messaging/data/models/conversation_model.dart` + `message_model.dart` — freezed
3. Create `features/messaging/domain/repositories/message_repository.dart`
4. Create `features/messaging/data/repositories/message_repository_impl.dart`
5. Create providers: `conversationsProvider`, `messagesProvider(userId)`
6. Create `conversations_screen.dart`
7. Create `chat_screen.dart`:
   - `ListView.builder` with `MessageBubble`
   - Decrypted content in memory only — never persisted
   - Send: encrypt → POST → append optimistically
   - Poll every 5s for new messages
8. Create widgets: `message_bubble.dart`, `e2ee_indicator.dart`, `send_input.dart`
9. Apply screenshot prevention:
   - Android: `FLAG_SECURE` via platform channel
   - iOS: `UITextField.isSecureTextEntry` workaround
10. Pre-key rotation: on app launch, check count → if < 3, generate + upload new batch

### Validation
- Send message → appears as encrypted bubble with lock icon
- Receive message → decrypted and shown correctly
- Wrong key → graceful error, not crash
- Screenshot blocked on chat screen (Android)
- Pre-key refill triggers when count < 3

---

## Phase 11 — Search Feature

**Goal:** Users can search for other users by username.

### Steps
1. Create `features/search/domain/repositories/search_repository.dart`
2. Create `features/search/data/repositories/search_repository_impl.dart` — calls `GET /admin/users?search=`
3. Create `search_provider.dart`:
   - 300ms debounce via `core/utils/debouncer.dart`
   - `AsyncNotifierProvider` fires on query change
4. Create `search_screen.dart` — search bar + results list
5. Create `user_search_result.dart` — avatar + username + follow button
6. Wire into bottom navigation tab

### Validation
- Typing triggers debounced search
- Results show matching users
- Tapping result navigates to `UserProfileScreen`

---

## Phase 12 — Unit + Widget Tests

**Goal:** 80%+ test coverage.

### Steps
1. Run `flutter pub run build_runner build` to generate mockito mocks
2. Write unit tests (`test/`):
   - `validators_test.dart` — email, password, username edge cases
   - `user_model_test.dart` — `fromJson` valid + invalid
   - `auth_response_test.dart` — tokens parsed
   - `e2ee_service_test.dart` — keygen, roundtrip encrypt/decrypt, wrong key throws
   - `auth_notifier_test.dart` — login success, 401, 403, logout, register
3. Write widget tests:
   - `login_screen_test.dart` — error shown on wrong password
   - `register_screen_test.dart` — progress steps shown
   - `video_player_screen_test.dart` — like button toggles
   - `chat_screen_test.dart` — bubble appears after send
   - `upload_screen_test.dart` — progress shown during upload
4. Run `flutter test --coverage`
5. Verify lcov coverage ≥ 80%

### Validation
- All ~100 tests pass
- Coverage ≥ 80%
- `flutter analyze` — zero warnings

---

## Phase 13 — Integration Tests + CI/CD

**Goal:** Automated pipeline: test → build → deploy to stores.

### Integration Tests (Patrol) — 9 Critical Flows
1. `register_test.dart` — full register → feed visible
2. `login_test.dart` — login → bottom nav → profile username
3. `upload_test.dart` — pick video → fill title → post → "under review"
4. `like_test.dart` — like → count increments → unlike → decrements
5. `message_test.dart` — open chat → type → send → bubble + lock icon
6. `follow_test.dart` — user profile → follow → button changes
7. `notification_test.dart` — tab loads → tap → navigates
8. `offline_test.dart` — disable network → upload error → enable → retry
9. `token_refresh_test.dart` — expire token (mock) → call succeeds transparently

### GitHub Actions (`.github/workflows/flutter.yml`)
- `lint`: `flutter analyze` + `dart format --check`
- `test`: `flutter test --coverage` — must pass 80%
- `integration`: Android emulator API 34 → `flutter test integration_test/`
- `build-android`: `flutter build appbundle --release` → `fastlane supply` (Play Store internal)
- `build-ios`: `flutter build ipa --release` → `fastlane pilot` (TestFlight)

### Fastlane Setup
- `android/fastlane/Fastfile` — `supply` lane for Play Store internal track
- `ios/fastlane/Fastfile` — `pilot` lane for TestFlight
- Secrets in GitHub Actions: `GOOGLE_PLAY_JSON`, `APP_STORE_CONNECT_API_KEY`

### Validation
- All 9 patrol flows pass on emulator
- GitHub Actions pipeline green on `main` push
- `.aab` uploaded to Play Store internal track
- `.ipa` uploaded to TestFlight

---

## Summary Table

| Phase | Focus | Key Deliverable |
|-------|-------|-----------------|
| 1 | Project Init | Flutter project + folder structure + env |
| 2 | Network Layer | Dio + Retrofit + JWT interceptor |
| 3 | Auth + Routing | Login, Register, E2EE keygen, GoRouter |
| 4 | Theme + Shared UI | Design system + bottom nav |
| 5 | Feed | Short + long form infinite scroll |
| 6 | Video Player | Playback + engagement actions |
| 7 | Upload | Camera/gallery + R2 upload + progress |
| 8 | Profile + Social | Profiles + follow + comments |
| 9 | Notifications | FCM push + in-app list |
| 10 | E2EE Messaging | Full Signal Protocol chat |
| 11 | Search | Debounced user search |
| 12 | Tests | 80%+ unit + widget coverage |
| 13 | CI/CD | GitHub Actions + Store deployment |

> **Rule:** Each phase builds on the previous. Never start Phase N+1 until Phase N passes its validation checklist.