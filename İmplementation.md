**JAWAHER SOLUTIONS**

Nexora Platform

**User Mobile App**

Flutter Frontend - Architecture & Build Plan

Flutter 3.x + Dart 3 + Riverpod + Signal Protocol (E2EE)

| **Version** | **Date**   | **Platform**  |
| ----------- | ---------- | ------------- |
| **1.0**     | April 2026 | iOS + Android |

_Confidential - Engineering Team_

# **1\. Project Overview**

The Nexora mobile app is the primary user-facing client for the Nexora video platform. Built with Flutter 3.x for a single codebase targeting both iOS and Android, it provides the complete social video experience: short-form and long-form video upload and playback, social interactions, Signal Protocol end-to-end encrypted messaging, and real-time notifications.

| **SCOPE** | This document covers the complete plan for building the Flutter user app - architecture decisions, state management, security, E2EE implementation, testing strategy, deployment to App Store and Play Store, and scalability. Every decision aligns with and complements the completed nexora-backend. |
| --------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |

## **1.1 Backend API Available**

The nexora-backend is 100% complete. The following endpoints are available:

- POST/GET /api/v1/auth/\* - Register, login, refresh, logout, /me
- POST/GET/DELETE /api/v1/videos/\* - Upload, feed, like, dislike, share, flag, delete
- POST/GET/DELETE /api/v1/social/\* - Follow, unfollow, comments, replies, notifications
- GET/POST /api/v1/messages/\* - E2EE send, conversation list, getConversation, publicKey lookup
- GET/POST /api/v1/e2ee/\* - Signal Protocol: uploadIdentityKey, uploadSignedPreKey, uploadPreKeys, getPreKeyBundle, rotateSignedPreKey, getKeyStatus

## **1.2 App Screens**

- Onboarding - splash, login, register (with public key generation)
- Feed - short-form vertical TikTok-style feed + long-form YouTube-style list
- Upload - camera capture or gallery pick, title, description, type selection
- Profile - own profile, follower/following counts, video grid, edit profile
- User Profile - other users' profiles, follow/unfollow button
- Video Player - full-screen player with like, dislike, share, comment, flag
- Comments - bottom sheet with threaded comments and replies
- Notifications - list with type badges (LIKE, COMMENT, FOLLOW, MODERATION)
- Messages - conversation list + individual conversation with E2EE indicator
- Search - user search by username

# **2\. Technology Stack**

## **2.1 Core Packages**

| **Package**                     | **Version** | **Role**             | **Why chosen**                                                       |
| ------------------------------- | ----------- | -------------------- | -------------------------------------------------------------------- |
| **flutter_riverpod**            | 2.x         | State management     | Compile-time safe, testable, replaces Provider + BLoC complexity     |
| **go_router**                   | 13.x        | Navigation           | Declarative, deep link support, auth redirect guards built-in        |
| **dio**                         | 5.x         | HTTP client          | Interceptors for JWT refresh, form-data upload, response typing      |
| **flutter_secure_storage**      | 9.x         | Token storage        | Keychain (iOS) + Keystore (Android) - hardware-backed secure storage |
| **video_player**                | 2.x         | Video playback       | Native AVPlayer/ExoPlayer integration, HLS streaming support         |
| **camera**                      | 0.11.x      | Video recording      | In-app camera for short-form capture                                 |
| **image_picker**                | 1.x         | Media picker         | Gallery access for video/image selection                             |
| **cached_network_image**        | 3.x         | Image caching        | Avatar + thumbnail caching, placeholder + error states               |
| **infinite_scroll_pagination**  | 4.x         | Pagination           | TikTok/YouTube-style infinite scroll, built-in loading/error         |
| **firebase_messaging**          | 15.x        | Push notifications   | FCM integration for LIKE/COMMENT/FOLLOW/MODERATION alerts            |
| **firebase_core**               | 3.x         | Firebase base        | Required by firebase_messaging                                       |
| **cryptography**                | 2.x         | E2EE crypto          | X25519 key generation, AES-256-GCM encryption (Signal Protocol)      |
| **hive_flutter**                | 1.x         | Local DB             | Fast key-value store for E2EE keys, draft messages, cached feed      |
| **freezed**                     | 2.x         | Immutable models     | Code-gen for data classes with copyWith, == , toString               |
| **json_annotation**             | 4.x         | JSON serialization   | Works with freezed, generates fromJson/toJson                        |
| **retrofit**                    | 4.x         | Type-safe HTTP       | Generates API client from abstract class + dio                       |
| **intl**                        | 0.19.x      | Internationalization | Date/number formatting, prepared for i18n                            |
| **flutter_local_notifications** | 17.x        | Local notifications  | Foreground notification display when app is open                     |
| **permission_handler**          | 11.x        | Permissions          | Camera, microphone, notification permissions with rationale          |
| **connectivity_plus**           | 6.x         | Network state        | Offline detection, retry logic trigger                               |
| **flutter_dotenv**              | 5.x         | Env config           | Loads .env file, validates required keys at startup                  |

## **2.2 Dev & Testing Packages**

| **Package**                     | **Role**                                                             | **Scope**             |
| ------------------------------- | -------------------------------------------------------------------- | --------------------- |
| **flutter_test (built-in)**     | Models, providers, widgets, navigation                               | Unit + widget testing |
| **mockito**                     | Mock generation - Mock Dio, secure storage, camera in tests          | Unit + Widget         |
| **build_runner**                | Code generation - Generates freezed models, retrofit clients, mocks  | All                   |
| **integration_test (built-in)** | Real device/emulator flows                                           | Full app E2E testing  |
| **patrol**                      | Enhanced E2E - Native interaction (permissions dialogs, deep links)  | E2E                   |
| **very_good_analysis**          | Lint rules - Strictest Dart lint config, enforces architecture rules | All                   |

# **3\. Folder Structure (Annotated)**

The structure follows Feature-First organization inside a clean architecture skeleton. Each feature owns its data, domain, and presentation layers - making features independently testable and removable.

## **3.1 Root**

nexora_app/

├── lib/ ← ALL Dart source code

├── test/ ← Unit + widget tests (mirrors lib/)

├── integration_test/ ← E2E integration tests

├── assets/

│ ├── fonts/ ← Custom fonts (Inter)

│ ├── images/ ← Static images (logo, placeholders)

│ └── env/ ← .env files (gitignored)

├── android/ ← Android native config

├── ios/ ← iOS native config

├── pubspec.yaml ← Dependencies + asset declarations

├── analysis_options.yaml ← very_good_analysis lint rules

└── build.yaml ← build_runner config

## **3.2 lib/ Deep Dive**

lib/

├── main.dart ← App entry - loads .env, initializes Hive, runs app

├── app.dart ← MaterialApp.router with GoRouter, Riverpod, theme

│

├── core/ ← Shared infrastructure. No feature logic here.

│ ├── config/

│ │ ├── env.dart ← Reads + validates .env variables (fail-fast on startup)

│ │ └── constants.dart ← API_BASE_URL, pagination defaults, video limits

│ ├── network/

│ │ ├── dio_client.dart ← Dio singleton with JWT interceptor + refresh logic

│ │ ├── api_client.dart ← Retrofit abstract class (all API endpoints)

│ │ └── api_exception.dart ← ApiException with statusCode + message

│ ├── storage/

│ │ ├── secure_storage.dart ← flutter_secure_storage wrapper (tokens)

│ │ └── hive_storage.dart ← Hive boxes (E2EE keys, feed cache, drafts)

│ ├── error/

│ │ ├── failures.dart ← Failure sealed class hierarchy

│ │ └── error_handler.dart ← Maps ApiException → Failure → user message

│ ├── router/

│ │ ├── router.dart ← GoRouter instance with all routes + redirects

│ │ └── routes.dart ← Route name constants (AppRoutes.feed, etc.)

│ ├── theme/

│ │ ├── app_theme.dart ← Light + dark ThemeData

│ │ ├── app_colors.dart ← Color palette constants

│ │ └── app_text_styles.dart ← Typography scale

│ └── utils/

│ ├── extensions.dart ← String, DateTime, int extension methods

│ ├── validators.dart ← Form field validators (email, password, username)

│ └── debouncer.dart ← Search debounce utility

│

├── features/ ← ONE folder per feature. Self-contained.

│ ├── auth/

│ │ ├── data/

│ │ │ ├── models/ ← AuthResponse, UserModel (freezed + json)

│ │ │ └── repositories/ ← AuthRepositoryImpl (calls api_client)

│ │ ├── domain/

│ │ │ ├── entities/ ← User entity (pure Dart, no Flutter deps)

│ │ │ └── repositories/ ← AuthRepository abstract class

│ │ └── presentation/

│ │ ├── providers/ ← authProvider, currentUserProvider (Riverpod)

│ │ ├── screens/ ← SplashScreen, LoginScreen, RegisterScreen

│ │ └── widgets/ ← LoginForm, RegisterForm, PasswordField

│ │

│ ├── feed/

│ │ ├── data/ ← VideoModel, FeedRepositoryImpl

│ │ ├── domain/ ← Video entity, FeedRepository abstract

│ │ └── presentation/

│ │ ├── providers/ ← shortFeedProvider, longFeedProvider (paginated)

│ │ ├── screens/ ← ShortFeedScreen, LongFeedScreen

│ │ └── widgets/ ← VideoCard, VideoTile, FeedSkeleton

│ │

│ ├── video/

│ │ ├── data/ ← VideoRepositoryImpl (upload, like, dislike, flag)

│ │ ├── domain/ ← VideoRepository abstract

│ │ └── presentation/

│ │ ├── providers/ ← videoDetailProvider, uploadProvider

│ │ ├── screens/ ← VideoPlayerScreen, UploadScreen, VideoReviewScreen

│ │ └── widgets/ ← VideoControls, LikeButton, ShareButton, FlagButton

│ │

│ ├── social/

│ │ ├── data/ ← CommentModel, SocialRepositoryImpl

│ │ ├── domain/ ← Comment entity, SocialRepository abstract

│ │ └── presentation/

│ │ ├── providers/ ← commentsProvider, followProvider

│ │ ├── screens/ ← CommentsScreen, FollowersScreen

│ │ └── widgets/ ← CommentTile, ReplyForm, FollowButton

│ │

│ ├── profile/

│ │ ├── data/ ← ProfileRepositoryImpl

│ │ ├── domain/ ← ProfileRepository abstract

│ │ └── presentation/

│ │ ├── providers/ ← profileProvider, myProfileProvider

│ │ ├── screens/ ← MyProfileScreen, UserProfileScreen, EditProfileScreen

│ │ └── widgets/ ← VideoGrid, ProfileStats, AvatarWidget

│ │

│ ├── messaging/

│ │ ├── data/

│ │ │ ├── models/ ← ConversationModel, MessageModel (freezed)

│ │ │ ├── crypto/ ← E2eeService (key gen, encrypt, decrypt)

│ │ │ └── repositories/ ← MessageRepositoryImpl

│ │ ├── domain/

│ │ │ ├── entities/ ← Conversation, Message, DecryptedMessage

│ │ │ └── repositories/ ← MessageRepository abstract

│ │ └── presentation/

│ │ ├── providers/ ← conversationsProvider, messagesProvider

│ │ ├── screens/ ← ConversationsScreen, ChatScreen

│ │ └── widgets/ ← MessageBubble, E2eeIndicator, SendInput

│ │

│ ├── notifications/

│ │ ├── data/ ← NotificationModel, NotificationRepositoryImpl

│ │ ├── domain/ ← Notification entity, repository abstract

│ │ └── presentation/

│ │ ├── providers/ ← notificationsProvider, unreadCountProvider

│ │ ├── screens/ ← NotificationsScreen

│ │ └── widgets/ ← NotificationTile, NotificationBadge

│ │

│ └── search/

│ ├── data/ ← SearchRepositoryImpl

│ ├── domain/ ← SearchRepository abstract

│ └── presentation/

│ ├── providers/ ← searchProvider (debounced)

│ ├── screens/ ← SearchScreen

│ └── widgets/ ← UserSearchResult, SearchBar

│

└── shared/ ← UI components shared across multiple features

├── widgets/

│ ├── app_avatar.dart ← Avatar with initials fallback

│ ├── app_button.dart ← Primary, secondary, text button variants

│ ├── app_text_field.dart ← Styled input with validation display

│ ├── loading_overlay.dart ← Full-screen loading indicator

│ ├── error_widget.dart ← Error state with retry button

│ └── empty_state.dart ← Empty list placeholder

└── providers/

└── connectivity_provider.dart ← isOnlineProvider (Riverpod)

| **RULE** | features/ folders never import from other features/ folders directly. Shared data (like the current user) is accessed via shared providers in core/ - never via cross-feature imports. This keeps features independently removable. |
| -------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |

# **4\. Architecture Decision Records (ADR)**

## **ADR-M001: Feature-First Clean Architecture**

| **DECISION** | The app uses Feature-First organization with three layers inside each feature: data (API models + repository implementations), domain (entities + repository abstractions), and presentation (Riverpod providers + screens + widgets). Dependencies flow inward - presentation depends on domain, domain never depends on presentation or data. |
| ------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |

Dependency flow:

presentation/providers → domain/repositories (abstract) ← data/repositories (impl)

↓

core/network/api_client

Why this matters: swapping the backend (e.g., from REST to GraphQL) only changes data/repositories. All screens and providers remain untouched.

## **ADR-M002: Riverpod 2.x for ALL state**

| **DECISION** | Riverpod is the single state management solution. No BLoC, no Provider, no setState for anything that crosses widget boundaries. Riverpod providers are compile-time safe, auto-disposed when no longer needed, and fully testable by overriding providers in tests. |
| ------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |

Provider types used and when:

| **Provider type**         | **When to use**                               | **Example**                            |
| ------------------------- | --------------------------------------------- | -------------------------------------- |
| **Provider**              | Synchronous computed value, never changes     | currentRouteProvider                   |
| **StateProvider**         | Simple value that changes (bool, int, String) | isLoadingProvider, selectedTabProvider |
| **FutureProvider**        | Single async fetch, no manual refresh         | userProfileProvider(userId)            |
| **StreamProvider**        | Real-time stream (WebSocket, Firestore)       | connectionStatusProvider               |
| **NotifierProvider**      | Complex state with multiple actions           | authNotifier, uploadNotifier           |
| **AsyncNotifierProvider** | Async state with actions (replaces BLoC)      | feedNotifier, chatNotifier             |

## **ADR-M003: GoRouter with auth redirect**

| **DECISION** | GoRouter handles all navigation. A redirect callback checks the auth state on every navigation attempt. Unauthenticated users are always redirected to /login. After login, they are redirected to their intended destination. Deep links are handled automatically. |
| ------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |

Auth redirect logic:

redirect: (context, state) {

final isLoggedIn = ref.read(authNotifierProvider).value != null;

final isOnAuth = state.matchedLocation.startsWith('/login') ||

state.matchedLocation.startsWith('/register');

if (!isLoggedIn && !isOnAuth) return '/login?from=\${state.uri}';

if (isLoggedIn && isOnAuth) return '/feed';

return null;

}

## **ADR-M004: Dio with JWT refresh interceptor**

| **DECISION** | Dio handles all HTTP. A custom interceptor attaches the Authorization: Bearer header from secure storage on every request. On 401 response, it calls POST /auth/refresh once, saves the new tokens, and retries the original request - fully transparent to all callers. |
| ------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |

class JwtInterceptor extends Interceptor {

@override

void onRequest(options, handler) async {

final token = await \_storage.read(key: 'access_token');

if (token != null) options.headers\['Authorization'\] = 'Bearer \\\$token';

handler.next(options);

}

@override

void onError(err, handler) async {

if (err.response?.statusCode != 401) return handler.next(err);

try {

final newTokens = await \_authRepo.refreshToken();

await \_storage.write(key: 'access_token', value: newTokens.accessToken);

handler.resolve(await \_dio.fetch(err.requestOptions));

} catch (\_) {

await \_storage.deleteAll();

AppRouter.router.go('/login');

handler.next(err);

}

}

}

## **ADR-M005: Freezed for ALL data models**

| **DECISION** | Every model class uses freezed for code generation. This gives immutability, value equality, copyWith, pattern matching, and JSON serialization with zero boilerplate. No model class is written by hand. |
| ------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |

@freezed

class VideoModel with \_\\\$VideoModel {

const factory VideoModel({

required String id,

required String userId,

String? title,

required String storageKey,

String? streamUrl,

required VideoStatus status,

required VideoType type,

@Default(0) int likesCount,

@Default(0) int dislikesCount,

@Default(0) int sharesCount,

@Default(0) int flagsCount,

required DateTime createdAt,

}) = \_VideoModel;

factory VideoModel.fromJson(Map&lt;String, dynamic&gt; json) =>

\_\\\$VideoModelFromJson(json);

}

## **ADR-M006: Repository pattern for testability**

| **DECISION** | Every feature has an abstract repository in domain/ and a concrete implementation in data/. Providers depend on the abstract repository. In tests, the abstract is replaced with a mock - no real network calls. This is the same pattern as the backend's service layer. |
| ------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |

// domain/repositories/auth_repository.dart

abstract class AuthRepository {

Future&lt;AuthResult&gt; login(String email, String password);

Future&lt;AuthResult&gt; register(RegisterParams params);

Future&lt;void&gt; logout();

}

// In tests:

final mockAuthRepo = MockAuthRepository();

final container = ProviderContainer(overrides: \[

authRepositoryProvider.overrideWithValue(mockAuthRepo),

\]);

# **5\. End-to-End Encryption (E2EE) Implementation**

The E2EE system is built on the Signal Protocol, matching the backend's e2ee.service.ts and Prisma schema exactly. The Flutter app is the only place where private keys exist - they never leave the device.

## **5.1 Key Types & Storage**

| **Key Type**              | **Stored in**          | **Description**                                                                 |
| ------------------------- | ---------------------- | ------------------------------------------------------------------------------- |
| **Identity Key Pair**     | flutter_secure_storage | Long-term key. Generated once at registration. Private key NEVER leaves device. |
| **Signed PreKey Pair**    | flutter_secure_storage | Medium-term key. Rotated every 7 days. Private key NEVER leaves device.         |
| **One-Time PreKeys (10)** | flutter_secure_storage | Short-term keys. Consumed per conversation. Private keys NEVER leave device.    |
| **Session Keys**          | Hive (encrypted box)   | Per-conversation derived keys. AES-256-GCM. Stored per recipientId.             |
| **Public keys (all)**     | Nexora backend         | Uploaded during registration and rotation. Backend stores only public keys.     |

## **5.2 Registration Flow (Key Generation)**

- 1\. User submits registration form
- 2\. App generates Identity Key Pair using X25519 (cryptography package)
- 3\. App generates Signed PreKey Pair (X25519), signs it with Identity private key
- 4\. App generates 10 One-Time PreKeys (X25519)
- 5\. App calls POST /auth/register with { username, email, password, publicKey: identityPublicKey }
- 6\. On success, app calls POST /api/v1/e2ee/identity-key to upload public identity key
- 7\. App calls POST /api/v1/e2ee/signed-pre-key to upload signed pre-key
- 8\. App calls POST /api/v1/e2ee/pre-keys to upload 10 one-time public pre-keys
- 9\. All PRIVATE keys saved to flutter_secure_storage - never sent to server

## **5.3 Sending a Message (X3DH + AES-GCM)**

- 1\. User opens chat with recipient
- 2\. App checks Hive for existing session key for this recipientId
- 3\. If no session: App calls GET /api/v1/e2ee/pre-key-bundle/:userId to fetch recipient's public key bundle
- 4\. App performs X3DH key agreement using recipient's identity + signed pre-key + one-time pre-key
- 5\. Derived shared secret → AES-256-GCM session key
- 6\. Session key saved to Hive encrypted box keyed by recipientId
- 7\. Message content encrypted with AES-256-GCM: ciphertext + IV + auth tag
- 8\. App calls POST /api/v1/messages/send with { recipientId, encryptedContent: base64(ciphertext+iv+tag) }
- 9\. Server stores ONLY the ciphertext blob - cannot decrypt

## **5.4 Receiving a Message (Decryption)**

- 1\. App calls GET /api/v1/messages/conversations/:userId to fetch messages
- 2\. For each message, app looks up session key in Hive for that senderId
- 3\. If no session: perform X3DH with stored pre-key (if one-time key was used, it is consumed)
- 4\. Decrypts encryptedContent with AES-256-GCM session key
- 5\. Decrypted plaintext displayed in UI - never persisted to server

## **5.5 E2eeService class (features/messaging/data/crypto/e2ee_service.dart)**

class E2eeService {

final FlutterSecureStorage \_storage;

final Box \_sessionBox; // Hive encrypted box

Future&lt;KeyPair&gt; generateKeyPair() async { ... } // X25519

Future&lt;void&gt; saveIdentityKeyPair(KeyPair pair) async { ... }

Future&lt;KeyPair?&gt; loadIdentityKeyPair() async { ... }

Future&lt;Uint8List&gt; deriveSessionKey(PreKeyBundle bundle) async { ... } // X3DH

Future&lt;String&gt; encryptMessage(String plaintext, String recipientId) async { ... }

Future&lt;String&gt; decryptMessage(String ciphertext, String senderId) async { ... }

Future&lt;void&gt; rotateSignedPreKey() async { ... } // called every 7 days

Future&lt;int&gt; getPreKeyCount() async { ... } // triggers refill if < 3

}

| **RULE** | NEVER log plaintext message content. NEVER store decrypted messages in Hive or any persistent store. Decrypted content lives only in memory for the duration of the screen render. On app background, in-memory decrypted content is cleared. |
| -------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |

# **6\. Security Architecture**

## **6.1 Token Storage**

| **Data**                 | **Storage**            | **Security mechanism**                                                                          |
| ------------------------ | ---------------------- | ----------------------------------------------------------------------------------------------- |
| **Access Token (15min)** | flutter_secure_storage | Keychain (iOS) / Keystore (Android) - hardware-backed. AES-256 encrypted at OS level.           |
| **Refresh Token (30d)**  | flutter_secure_storage | Same as above. Deleted on logout and on 401 from refresh endpoint.                              |
| **E2EE Private Keys**    | flutter_secure_storage | Same. Generated once, never transmitted, never logged.                                          |
| **Session Keys (E2EE)**  | Hive encrypted box     | AES-256-GCM, key derived from device fingerprint + secure random. Box locked on app background. |
| **User preferences**     | Hive plain box         | Theme, language - no sensitive data. Safe to be unencrypted.                                    |

## **6.2 Certificate Pinning**

| **DECISION** | The app pins the TLS certificate for the Nexora backend API domain. Man-in-the-middle attacks with a rogue certificate will cause all requests to fail. This is implemented via Dio's badCertificateCallback and a custom SecurityContext with the backend's certificate SHA-256 hash. |
| ------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |

// core/network/dio_client.dart

final securityContext = SecurityContext.defaultContext;

securityContext.setTrustedCertificatesBytes(pinnedCertBytes);

final httpClient = HttpClient(context: securityContext);

final adapter = IOHttpClientAdapter(createHttpClient: () => httpClient);

dio.httpClientAdapter = adapter;

## **6.3 Jailbreak / Root Detection**

- flutter_jailbreak_detection package checks for jailbroken iOS / rooted Android at startup
- If detected: show warning dialog informing user that E2EE keys may be at risk
- App continues to function - warning only (not blocked) to avoid false positives

## **6.4 Screenshot Prevention (Chat Screens)**

- FLAG_SECURE (Android) and UIScreen.main.isCaptured (iOS) applied on ChatScreen and ConversationsScreen
- Prevents screenshots and screen recordings from capturing message content
- Implemented via native channel code in android/ios directories

## **6.5 Input Validation**

- All form inputs validated client-side with core/utils/validators.dart before submission
- Same rules as backend Zod schemas: email format, password min 8 chars, username 3-50 alphanumeric
- Video uploads validated: file must be video/\* MIME type, max size 500MB enforced before upload request

## **6.6 Offline Security**

- On app background or device lock: Hive encrypted session box is locked immediately
- On app termination: in-memory decrypted messages cleared by Dart garbage collector
- Refresh token in secure storage remains - silent re-auth on next launch
- If app is uninstalled: Keychain entries persist on iOS (by design). flutter_secure_storage deleteAll() called on logout explicitly.

# **7\. Screens & Navigation**

## **7.1 Route Map**

| **Route**          | **Screen**              | **Auth required**                  |
| ------------------ | ----------------------- | ---------------------------------- |
| /                  | **SplashScreen**        | No - redirects based on auth state |
| /login             | **LoginScreen**         | No                                 |
| /register          | **RegisterScreen**      | No                                 |
| /feed              | **ShortFeedScreen**     | Yes                                |
| /feed/long         | **LongFeedScreen**      | Yes                                |
| /video/:id         | **VideoPlayerScreen**   | Yes                                |
| /upload            | **UploadScreen**        | Yes                                |
| /profile           | **MyProfileScreen**     | Yes                                |
| /profile/edit      | **EditProfileScreen**   | Yes                                |
| /user/:id          | **UserProfileScreen**   | Yes                                |
| /notifications     | **NotificationsScreen** | Yes                                |
| /messages          | **ConversationsScreen** | Yes                                |
| /messages/:userId  | **ChatScreen**          | Yes                                |
| /search            | **SearchScreen**        | Yes                                |
| /followers/:userId | **FollowersScreen**     | Yes                                |
| /following/:userId | **FollowingScreen**     | Yes                                |

## **7.2 Bottom Navigation**

Persistent bottom navigation bar with 5 tabs (ShellRoute in GoRouter):

- Feed (home icon) - default tab, ShortFeedScreen
- Search (search icon) - SearchScreen
- Upload (+ icon) - navigates to /upload (no shell, full screen)
- Notifications (bell icon) - NotificationsScreen + unread count badge
- Profile (avatar icon) - MyProfileScreen

## **7.3 Screen Specifications**

**SplashScreen**

- Displays logo for 2 seconds while checking secure_storage for tokens
- If tokens found: attempts silent refresh → navigates to /feed on success, /login on failure
- If no tokens: navigates to /login

**LoginScreen**

- Email + password form validated with validators.dart
- On submit: authNotifier.login() → on success navigates to /feed or intended destination (from query param)
- 'Create account' link → /register

**RegisterScreen**

- Username, email, password, confirm password fields
- On submit: generates E2EE key pairs (progress indicator shown), calls authNotifier.register()
- Progress steps shown: Generating keys (1/3), Creating account (2/3), Uploading public keys (3/3)

**ShortFeedScreen**

- PageView.builder with vertical scroll (TikTok style)
- Each page: full-screen VideoPlayerWidget with overlay controls
- Preloads next 2 videos for smooth scrolling
- On scroll past last item: triggers next page fetch (infinite_scroll_pagination)

**VideoPlayerScreen**

- Full-screen video_player with custom controls (play/pause, seek bar, mute)
- Right side: LikeButton (animated heart), DislikeButton, ShareButton, CommentButton, FlagButton
- Bottom: creator username, video title/description (expandable)
- Comment button opens CommentsBottomSheet (DraggableScrollableSheet)

**UploadScreen**

- Step 1: Source selection - Camera (opens CameraScreen) or Gallery (image_picker)
- Step 2: Preview + metadata - title, description, type (SHORT/LONG), thumbnail selection
- Step 3: Upload - calls video service requestUpload() for pre-signed URL, uploads directly to R2
- Step 4: Confirmation - 'Your video is being reviewed' with expected review time

**ChatScreen**

- ListView.builder displaying MessageBubble widgets
- Each bubble shows: decrypted content (in-memory only), timestamp, read status
- E2eeIndicator lock icon in app bar - tapping shows 'Messages are end-to-end encrypted' info sheet
- Send input: TextField + send button. On send: encrypt → POST /messages/send → append to list
- Screenshot prevention active on this screen

# **8\. Video Upload Flow (Detail)**

The upload flow is the most complex user flow. It involves camera/gallery access, direct-to-R2 upload, and UI feedback during AI moderation.

## **8.1 Upload Sequence**

- 1\. User taps Upload tab
- 2\. PermissionHandler checks CAMERA + MICROPHONE permissions - requests if not granted
- 3\. User selects source: Camera (CameraScreen) or Gallery (image_picker)
- 4\. Video is recorded or selected - stored as temporary file
- 5\. UploadScreen shows preview with metadata form (title, description, type)
- 6\. User taps 'Post' → uploadNotifier.upload() called
- 7\. POST /videos/upload/request → receives { videoId, uploadUrl, storageKey }
- 8\. Dio PUT to uploadUrl (Cloudflare R2 presigned URL) with video file bytes
- 9\. On R2 upload success: POST /videos/upload/confirm with { videoId }
- 10\. Backend adds moderation job to BullMQ queue
- 11\. App shows 'Under Review' state - push notification sent when approved or rejected

## **8.2 Upload Progress UI**

class UploadNotifier extends AsyncNotifier&lt;UploadState&gt; {

Future&lt;void&gt; upload(File video, UploadMetadata metadata) async {

state = AsyncData(UploadState.requesting());

final request = await \_videoRepo.requestUpload(metadata);

state = AsyncData(UploadState.uploading(progress: 0));

await \_videoRepo.uploadToR2(

url: request.uploadUrl,

file: video,

onProgress: (sent, total) =>

state = AsyncData(UploadState.uploading(progress: sent/total)),

);

state = AsyncData(UploadState.confirming());

await \_videoRepo.confirmUpload(request.videoId);

state = AsyncData(UploadState.done(videoId: request.videoId));

}

}

## **8.3 Offline Handling**

- connectivity_plus monitors network state via isOnlineProvider
- If offline when Upload tapped: show Snackbar 'No internet connection. Please try again.'
- If connection drops during upload: Dio throws DioException → uploadNotifier catches → sets UploadState.error
- Retry button shown - re-attempts from Step 7 (request new presigned URL)

# **9\. Testing Plan**

Flutter testing follows the same pyramid as the backend. Unit tests for pure logic, widget tests for UI, integration tests for full flows.

## **9.1 Testing Pyramid**

| **Layer**       | **Tool**                       | **Count** | **What is tested**                                                   |
| --------------- | ------------------------------ | --------- | -------------------------------------------------------------------- |
| **Unit**        | flutter_test                   | ~60       | Models, repositories, E2eeService, providers, validators, extensions |
| **Widget**      | flutter_test + testing library | ~40       | Every screen + shared widget with mocked providers                   |
| **Integration** | integration_test + patrol      | ~20       | Full user flows on real device/emulator                              |

## **9.2 Unit Test Coverage**

**core/utils/validators.dart**

- validateEmail: valid, missing @, missing domain, empty
- validatePassword: 8+ chars passes, 7 chars fails, empty fails
- validateUsername: alphanumeric passes, special chars fail, too short/long

**features/auth/data/models/**

- UserModel.fromJson: valid JSON parses correctly
- UserModel.fromJson: missing required field throws
- AuthResponse.fromJson: tokens + user parsed

**features/messaging/data/crypto/e2ee_service.dart**

- generateKeyPair: returns non-null KeyPair with 32-byte keys
- generateKeyPair: two calls produce different keys
- encryptMessage then decryptMessage: roundtrip returns original plaintext
- decryptMessage with wrong key: throws CryptoException
- encryptMessage: ciphertext differs from plaintext
- getPreKeyCount: returns correct count from storage

**features/auth/presentation/providers/auth_notifier.dart**

- login success: state becomes AsyncData(user)
- login failure (401): state becomes AsyncError with correct message
- login failure (403 banned): state has 'banned' error message
- logout: clears secure storage, state becomes AsyncData(null)
- register success: generates keys then calls repository

## **9.3 Widget Test Pattern**

testWidgets('LoginScreen shows error on wrong password', (tester) async {

final container = ProviderContainer(overrides: \[

authRepositoryProvider.overrideWithValue(MockAuthRepository()),

\]);

when(mockRepo.login(any, any)).thenThrow(

ApiException('Wrong password', 401));

await tester.pumpWidget(UncontrolledProviderScope(

container: container,

child: MaterialApp(home: LoginScreen()),

));

await tester.enterText(find.byKey(Key('email')), '<a@b.com>');

await tester.enterText(find.byKey(Key('password')), 'wrongpass');

await tester.tap(find.byKey(Key('login_button')));

await tester.pump();

expect(find.text('Wrong password'), findsOneWidget);

});

## **9.4 Integration Test Flows (Patrol)**

- Full register flow: open app → tap register → fill form → submit → verify feed screen shown
- Full login flow: login → verify bottom nav visible → tap profile → verify username shown
- Upload flow: login → tap upload → pick gallery video → fill title → post → verify 'under review' state
- Like flow: login → scroll feed → tap like on video → verify like count increments → tap again → verify decrements
- Message flow: login → open messages → open conversation → type message → send → verify bubble appears with lock icon
- Follow flow: login → open user profile → tap follow → verify button changes to 'Following'
- Notification flow: login → tap notifications tab → verify list loads → tap notification → verify navigation
- Offline flow: login → disable network → tap upload → verify offline error shown → enable network → verify retry works
- Token refresh flow: login → expire access token (mock) → make API call → verify transparent refresh → call succeeds

# **10\. Build Prompts - Ordered Execution Plan**

13 prompts, each self-contained. Execute in order. Each prompt references the existing nexora-backend API.

## **Prompt 1 - Project Initialization**

| **SCOPE** | flutter create nexora_app, add all pubspec.yaml dependencies, configure analysis_options.yaml with very_good_analysis, set up folder structure, create .env with NEXORA_API_URL, implement core/config/env.dart with fail-fast validation. |
| --------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |

## **Prompt 2 - Network Layer (Dio + Retrofit + JWT)**

| **SCOPE** | Create core/network/dio_client.dart with JwtInterceptor (attaches token + handles 401 refresh). Create core/network/api_client.dart as Retrofit abstract class with all API endpoints declared. Create core/network/api_exception.dart. Run build_runner. |
| --------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |

## **Prompt 3 - Auth Feature (Register + Login + E2EE Key Generation)**

| **SCOPE** | Create E2eeService with X25519 key generation. Create AuthRepository + AuthRepositoryImpl. Create AuthNotifier (Riverpod AsyncNotifier). Create SplashScreen, LoginScreen, RegisterScreen with full E2EE key generation flow on register. Configure GoRouter with auth redirect. |
| --------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |

## **Prompt 4 - Core Theme + Shared Widgets**

| **SCOPE** | Create app_theme.dart (light + dark), app_colors.dart, app_text_styles.dart. Create all shared widgets: AppAvatar, AppButton, AppTextField, LoadingOverlay, ErrorWidget, EmptyState. Create bottom navigation ShellRoute. |
| --------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |

## **Prompt 5 - Feed Feature (Short + Long form)**

| **SCOPE** | Create VideoModel (freezed). Create FeedRepository + FeedRepositoryImpl calling GET /videos/feed. Create shortFeedProvider + longFeedProvider (paginated). Create ShortFeedScreen (PageView vertical) + LongFeedScreen (ListView). Create FeedSkeleton loading state. |
| --------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |

## **Prompt 6 - Video Player + Engagement Actions**

| **SCOPE** | Create VideoPlayerScreen with video_player package. Create VideoRepository + impl for like, dislike, share, flag, delete. Create engagement providers. Create LikeButton (animated), DislikeButton, ShareButton, FlagButton, CommentsBottomSheet trigger. |
| --------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |

## **Prompt 7 - Upload Feature**

| **SCOPE** | Create UploadScreen with source selection (camera/gallery), metadata form, progress indicator. Create UploadNotifier with 4-step state machine (requesting, uploading with progress, confirming, done). Implement direct-to-R2 upload via presigned URL. Handle permission requests. |
| --------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |

## **Prompt 8 - Profile + Social Features**

| **SCOPE** | Create ProfileRepository + impl. Create MyProfileScreen, UserProfileScreen, EditProfileScreen. Create SocialRepository + impl for follow/unfollow/comments. Create CommentsScreen with threaded replies. Create FollowButton widget with optimistic update. |
| --------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |

## **Prompt 9 - Notifications**

| **SCOPE** | Create NotificationModel (freezed). Create NotificationRepository + impl calling GET /social/notifications. Create notificationsProvider + unreadCountProvider. Create NotificationsScreen + NotificationTile. Integrate firebase_messaging for FCM push notifications. Handle foreground + background notifications. |
| --------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |

## **Prompt 10 - E2EE Messaging (Complete)**

| **SCOPE** | Complete E2eeService with X3DH key agreement, AES-256-GCM encrypt/decrypt, session key storage in Hive encrypted box. Create MessageRepository + impl. Create ConversationsScreen, ChatScreen with MessageBubble. Implement E2eeIndicator. Apply screenshot prevention. Implement pre-key rotation check and refill. |
| --------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |

## **Prompt 11 - Search Feature**

| **SCOPE** | Create SearchRepository + impl calling GET /admin/users with search param. Create searchProvider with 300ms debounce. Create SearchScreen + UserSearchResult widget. Wire into bottom navigation. |
| --------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |

## **Prompt 12 - Unit + Widget Tests**

| **SCOPE** | Set up mockito mock generation (build_runner). Write all unit tests for validators, models, E2eeService, AuthNotifier. Write widget tests for LoginScreen, RegisterScreen, VideoPlayerScreen, ChatScreen, UploadScreen using ProviderContainer overrides. |
| --------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |

## **Prompt 13 - Integration Tests + CI/CD**

| **SCOPE** | Write Patrol integration tests for all 9 critical flows. Configure GitHub Actions: flutter test → flutter test integration_test (on Android emulator) → flutter build appbundle → upload to Play Store internal track. Configure iOS signing with Fastlane for App Store TestFlight. |
| --------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |

# **11\. Deployment & CI/CD**

## **11.1 App Distribution**

| **Platform**       | **Distribution**          | **Process**                                                             |
| ------------------ | ------------------------- | ----------------------------------------------------------------------- |
| **Android**        | Google Play Store         | Build release .aab → Upload to Internal Testing → Promote to Production |
| **iOS**            | Apple App Store           | Fastlane + Xcode Cloud → TestFlight internal → App Review → Production  |
| **Android (fast)** | Firebase App Distribution | Direct APK for team testing - no Play Store review needed               |

## **11.2 GitHub Actions Pipeline**

name: Flutter CI/CD

on: push (branches: main, develop) + pull_request

jobs:

lint-and-analyze:

\- flutter analyze ← Dart analyzer + very_good_analysis rules

\- dart format --check ← Formatting check

unit-and-widget-tests:

\- flutter test --coverage ← Must pass 80% coverage threshold

\- Upload coverage to Codecov

integration-tests:

\- Start Android emulator (API 34)

\- flutter test integration_test/ -d emulator

build-android: (main branch only)

\- flutter build appbundle --release

\- Upload to Play Store internal track via fastlane supply

build-ios: (main branch only)

\- flutter build ipa --release

\- Upload to TestFlight via fastlane pilot

## **11.3 Version Management**

- pubspec.yaml version: 1.0.0+1 - format is semver+buildNumber
- Build number auto-incremented by GitHub Actions using GITHUB_RUN_NUMBER
- Git tags trigger production releases: git tag v1.0.0 → Play Store production + App Store review submission

## **11.4 Environment Configuration**

| **Variable**            | **Value**                                                         |
| ----------------------- | ----------------------------------------------------------------- |
| **NEXORA_API_URL**      | <https://nexora-backend.onrender.com> (production Render.com URL) |
| **NEXORA_APP_VERSION**  | 1.0.0 (injected from pubspec.yaml in CI)                          |
| **NEXORA_ENV**          | production / development / staging                                |
| **FIREBASE_PROJECT_ID** | nexora-prod (for FCM push notifications)                          |

# **12\. Scalability Decisions**

## **12.1 What Never Changes**

- Feature-First folder structure - adding a feature means adding a new features/\[name\]/ folder. Never restructuring existing code.
- Repository pattern - all network calls go through abstract repositories. Swapping backend URL or protocol only changes data/ implementations.
- Riverpod providers - state management pattern is permanent. New features add new providers.
- E2EE architecture - private keys stay on device forever. Server never sees plaintext.
- GoRouter auth redirect - all new routes added to router.dart with the same auth guard pattern.

## **12.2 What Changes at Scale**

| **Concern**            | **Phase 1**                       | **Phase 2+**                                                            |
| ---------------------- | --------------------------------- | ----------------------------------------------------------------------- |
| **Video playback**     | video_player package              | Switch to better_player or VLC for adaptive bitrate (HLS/DASH)          |
| **Real-time messages** | Polling every 5s on ChatScreen    | WebSocket connection - only change MessageRepositoryImpl                |
| **Offline messages**   | No offline support                | Hive queue for outgoing messages when offline - only change E2eeService |
| **Video feed caching** | No local cache                    | Hive cache for first 20 feed items - only change FeedRepositoryImpl     |
| **i18n**               | English only (intl package ready) | Add ARB translation files + AppLocalizations - zero structural change   |
| **Analytics**          | None                              | Add firebase_analytics events - additive only                           |
| **Crash reporting**    | None                              | Add firebase_crashlytics - additive only                                |
| **A/B testing**        | None                              | Add firebase_remote_config for feature flags                            |

## **12.3 Adding a New Feature - The Process**

- 1\. Create features/\[name\]/data/models/ - freezed model + fromJson
- 2\. Create features/\[name\]/domain/repositories/ - abstract repository
- 3\. Create features/\[name\]/data/repositories/ - implementation calling api_client
- 4\. Add new Retrofit method to core/network/api_client.dart
- 5\. Create features/\[name\]/presentation/providers/ - Riverpod provider(s)
- 6\. Create features/\[name\]/presentation/screens/ - screen widget(s)
- 7\. Add route to core/router/router.dart
- 8\. Add menu item to bottom navigation or Sidebar if needed
- 9\. Write unit tests for repository + provider
- 10\. Write widget tests for screen
- 11\. Run build_runner to regenerate freezed + retrofit code

## **12.4 Performance Budget**

| **Metric**                        | **Target**     | **How enforced**                                   |
| --------------------------------- | -------------- | -------------------------------------------------- |
| **App startup to feed visible**   | < 3 seconds    | SplashScreen async token check, lazy provider init |
| **Video start to first frame**    | < 1.5 seconds  | Preload next 2 videos, R2 CDN edge delivery        |
| **Message send to bubble appear** | < 200ms        | Optimistic UI update before API call returns       |
| **Feed scroll frame rate**        | 60fps constant | RepaintBoundary on VideoCard, const constructors   |
| **APK / IPA size**                | < 30MB         | Split ABI builds for Android, bitcode for iOS      |
| **Test suite runtime**            | < 90 seconds   | flutter test --concurrency=4                       |