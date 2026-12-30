# Servora

**Servora** (*Simplified Public Services*) is a Flutter Android application that provides a clean, modern government-services portal for citizens. It includes local authentication with hashed passwords, persistent session restoration, service discovery, step-by-step application guides, application submission with unique reference numbers, demo status tracking, application history, a community forum, editable user profiles, in-app notifications, and global service search.

---

## Features

- **Splash & Welcome Flow**
  - Branded Civic Navy `SplashScreen` with emblem logo, app name, and tagline.
  - Automatically restores active, non-expired sessions directly to `HomeScreen` or routes to `WelcomeScreen`.
  - `WelcomeScreen` with Servora branding, feature highlights, **Login**, **Register**, and **Continue to Home** actions.
- **Authentication & Persistent Sessions**
  - **Registration (`RegisterScreen`)**: full name, username, email, phone, password, and confirm password with live inline validation and password visibility toggles (with accessibility tooltips).
  - **Login (`LoginScreen`)**: username and password validation, password visibility toggle, forgot password feedback, and navigation to `HomeScreen` or `RegisterScreen`.
  - **Duplicate Prevention**: case-insensitive username/email checks and normalized phone checks enforced in both service logic and SQLite `UNIQUE` constraints.
  - **Password Hashing**: salted **PBKDF2-HMAC-SHA256** (10,000 iterations, random 16-byte salt via `Random.secure()`, constant-time comparison).
  - **Session Management**: 7-day persistent sessions storing only a SHA-256 hash of a random token; automatic cleanup on expiration, missing user record, or explicit **Logout**.
- **Modern Government-Services Theme**
  - Consistent Material 3 palette (`AppColors`: Civic Navy `#1B365D`, Dark Navy `#10243E`, Civic Teal `#006B6B`, light neutral canvas `#F4F6F9`, and semantic status colors).
  - Unified typography hierarchy, flat bordered cards, 48dp accessible button heights, input decoration theme, and pill chips.
- **Home Dashboard (`HomeScreen`)**
  - Personalized `WelcomeCard` (`Welcome back, <name>`).
  - Responsive `AppBar` with **Search**, **Notifications**, and a **More options** overflow menu (**Community**, **History**, **Profile**, **Logout**).
  - **Quick Actions** (**Apply Service**, **Track Status**, **Community**).
  - Horizontal **Service Categories** filter chips (`All`, **Identity Services**, **Certificates**, **Welfare Schemes**, **Public Services**).
  - Reusable `ServiceCard` list covering Aadhaar Services, PAN Card Services, Voter ID Services, Birth Certificate, Income Certificate, Family Support Grant, Senior Citizen Pension, Property Tax Payment, and Water & Utility Connection.
- **Service Details & Step-by-Step Guide**
  - `ServiceDetailScreen` displays overview, department, processing time, **Eligibility**, **Required Documents**, numbered **Procedure**, **Official Link** (tap to copy), and **Apply Now**.
  - `ApplicationGuideScreen` provides an interactive 3-step `Stepper` with eligibility and document checklists before proceeding to the form.
- **Application Forms, Submission, Tracking & History**
  - Reusable `ApplicationForm` with personal details pre-filled from the signed-in user and inline validation.
  - `ApplicationService` generates unique `SRV-YYYYMMDD-XXXXXX` reference numbers and persists applications in SQLite.
  - `ApplicationTrackingScreen` supports searching by reference number and displays a clear **Demo Status** banner and `(Demo)` badges.
  - `ApplicationHistoryScreen` lists all saved applications with dates, selectable reference numbers, statuses, and optional notes.
- **Community Forum**
  - `CommunityScreen` displays discussions with reusable `CommunityPostCard` widgets (author avatar, name, role, date, category badge, reply count).
  - `CreatePostScreen` validates title and description and persists new posts locally in SQLite ahead of seeded discussions.
- **Profile, Notifications & Search**
  - `ProfileScreen` lets users edit and save name, email, and phone (with duplicate checks and live refresh on `HomeScreen`) or log out.
  - `NotificationsScreen` lists in-app notifications with tap-to-toggle read state and **Mark all read**.
  - `ServiceSearchScreen` performs live global search across title, department, description, and category, navigating directly to `ServiceDetailScreen`.

---

## Technologies

| Layer | Technology |
| --- | --- |
| Framework | Flutter (`3.50.4`, stable) / Dart (`^3.14.4`) |
| UI Library | Material 3 (`material_ui`) |
| Local Database | SQLite via `sqflite` (`^2.4.8`) and `path` (`^1.9.1`) |
| Cryptography | `crypto` (`^3.0.8`) — PBKDF2-HMAC-SHA256 & SHA-256 |
| Testing | `flutter_test` (unit & widget tests with in-memory storage fakes) |
| Linting & Formatting | `flutter_lints` (`^6.0.0`) & `dart format` |
| Platform | Android (`com.servora.app`) |

---

## Setup & Common Commands

### Prerequisites

- Flutter SDK (`3.47+`, tested on `3.50.4`)
- Dart SDK (`3.14.4+`)
- Android SDK / Emulator or physical Android device

### Installation & Running

```bash
cd Common-Template/Source-Code
flutter pub get
flutter run
```

### Quality Checks

```bash
dart format lib test
flutter analyze
flutter test
```

### Build Android APK

```bash
flutter build apk --debug
```

---

## Architecture & Folder Structure

Servora follows a clean layered structure inside `lib/`:

```text
lib/
├── main.dart                                # App entry point
├── app.dart                                 # Root MaterialApp with AppTheme & SplashScreen
├── core/
│   ├── constants/
│   │   └── app_constants.dart               # App name, tagline, spacing, radii
│   └── theme/
│       ├── app_colors.dart                  # Government-services color palette
│       └── app_theme.dart                   # Material 3 typography, buttons, cards, inputs
├── models/
│   ├── app_notification.dart                # In-app notification model
│   ├── community_post.dart                  # Community discussion post model
│   ├── gov_service.dart                     # ServiceCategory & GovService models
│   ├── service_application.dart             # Submitted application model
│   └── user_account.dart                    # Citizen account model
├── providers/                               # Reserved for state-management providers
├── repositories/
│   ├── community_repository.dart            # Seeded community discussions
│   ├── notification_repository.dart         # Initial in-app notifications
│   └── service_repository.dart              # Government services & categories catalog
├── screens/
│   ├── application_form_screen.dart         # Application submission form & ref dialog
│   ├── application_guide_screen.dart        # Interactive 3-step application guide
│   ├── application_history_screen.dart      # Saved applications history list
│   ├── application_tracking_screen.dart     # Reference search & demo status tracker
│   ├── community_screen.dart                # Community discussions feed
│   ├── create_post_screen.dart              # Validated new community post form
│   ├── home_screen.dart                     # Personalized dashboard & navigation hub
│   ├── login_screen.dart                    # Sign-in form
│   ├── notifications_screen.dart            # In-app notifications center
│   ├── profile_screen.dart                  # Editable citizen profile & logout
│   ├── register_screen.dart                 # Account creation form
│   ├── service_detail_screen.dart           # Eligibility, documents, steps, official link
│   ├── service_search_screen.dart           # Global live service search
│   ├── splash_screen.dart                   # Branding splash & session restoration
│   └── welcome_screen.dart                  # Intro screen with Login / Register
├── services/
│   ├── application_service.dart             # Reference generation & submission logic
│   ├── auth_service.dart                    # Validation, auth, duplicate & session logic
│   └── community_service.dart               # Post validation & feed aggregation
├── storage/
│   ├── application_storage.dart             # SqliteApplicationStorage & InMemory fake
│   ├── community_storage.dart               # SqliteCommunityStorage & InMemory fake
│   ├── password_hasher.dart                 # PBKDF2-HMAC-SHA256 hashing & verification
│   ├── session_storage.dart                 # SqliteSessionStorage & InMemory fake
│   └── user_storage.dart                    # SqliteUserStorage & InMemory fake
└── widgets/
    ├── app_section_header.dart              # Reusable section title & subtitle
    ├── application_form.dart                # Reusable validated personal details form
    ├── community_post_card.dart             # Reusable discussion post card
    ├── service_card.dart                    # Reusable government service card
    └── welcome_card.dart                    # Personalized dashboard banner card
```

---

## Database Schema

All persistence is local on-device using `sqflite`. Each domain uses an isolated SQLite database behind an abstract storage interface (`UserStorage`, `SessionStorage`, `ApplicationStorage`, `CommunityStorage`) with matching in-memory implementations for tests.

### 1. Users (`servora.db` — table `users`)

| Column | Type | Constraints |
| --- | --- | --- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` |
| `name` | `TEXT` | `NOT NULL` |
| `username` | `TEXT` | `NOT NULL` |
| `username_normalized` | `TEXT` | `NOT NULL UNIQUE` |
| `email` | `TEXT` | `NOT NULL` |
| `email_normalized` | `TEXT` | `NOT NULL UNIQUE` |
| `phone` | `TEXT` | `NOT NULL` |
| `phone_normalized` | `TEXT` | `NOT NULL UNIQUE` |
| `password_hash` | `TEXT` | `NOT NULL` (`pbkdf2_sha256$<iter>$<salt>$<hash>`) |
| `created_at` | `INTEGER` | `NOT NULL` (epoch ms) |

### 2. Sessions (`servora_session.db` — table `active_session`)

| Column | Type | Constraints |
| --- | --- | --- |
| `id` | `INTEGER` | `PRIMARY KEY CHECK (id = 1)` |
| `username_normalized` | `TEXT` | `NOT NULL` |
| `token_hash` | `TEXT` | `NOT NULL` (SHA-256 of random 32-byte token) |
| `created_at` | `INTEGER` | `NOT NULL` (epoch ms) |
| `expires_at` | `INTEGER` | `NOT NULL` (epoch ms, +7 days) |

### 3. Applications (`servora_applications.db` — table `applications`)

| Column | Type | Constraints |
| --- | --- | --- |
| `reference_number` | `TEXT` | `PRIMARY KEY` (`SRV-YYYYMMDD-XXXXXX`) |
| `service_id` | `TEXT` | `NOT NULL` |
| `service_title` | `TEXT` | `NOT NULL` |
| `applicant_name` | `TEXT` | `NOT NULL` |
| `date_of_birth` | `TEXT` | `NOT NULL` |
| `email` | `TEXT` | `NOT NULL` |
| `phone` | `TEXT` | `NOT NULL` |
| `address` | `TEXT` | `NOT NULL` |
| `notes` | `TEXT` | Nullable |
| `status` | `TEXT` | `NOT NULL` (`Submitted`) |
| `submitted_at` | `INTEGER` | `NOT NULL` (epoch ms) |

### 4. Community Posts (`servora_community.db` — table `community_posts`)

| Column | Type | Constraints |
| --- | --- | --- |
| `id` | `TEXT` | `PRIMARY KEY` |
| `title` | `TEXT` | `NOT NULL` |
| `content` | `TEXT` | `NOT NULL` |
| `author_name` | `TEXT` | `NOT NULL` |
| `author_role` | `TEXT` | `NOT NULL` |
| `category` | `TEXT` | `NOT NULL` |
| `posted_date` | `TEXT` | `NOT NULL` (`YYYY-MM-DD`) |
| `replies_count` | `INTEGER` | `NOT NULL` |
| `created_at` | `INTEGER` | `NOT NULL` (epoch ms) |

---

## Technical Flow

```mermaid
flowchart TD
    A["SplashScreen"] --> B{"restoreSession()"}
    B -- "Valid session" --> H["HomeScreen Dashboard"]
    B -- "No / expired session" --> W["WelcomeScreen"]
    W --> L["LoginScreen"]
    W --> R["RegisterScreen"]
    W --> H
    L -- "AuthService.login()" --> H
    R -- "AuthService.register()" --> UDB["SQLite (servora.db)"]

    H --> S["ServiceSearchScreen"]
    H --> N["NotificationsScreen"]
    H --> D["ServiceDetailScreen"]
    S --> D
    D --> G["ApplicationGuideScreen"]
    G --> F["ApplicationFormScreen"]
    F -- "ApplicationService.submit()" --> DB["SQLite (servora_applications.db)"]
    DB --> T["ApplicationTrackingScreen (Demo Status)"]
    DB --> AH["ApplicationHistoryScreen"]

    H --> C["CommunityScreen"]
    C --> CP["CreatePostScreen"]
    CP -- "CommunityService.createPost()" --> CDB["SQLite (servora_community.db)"]

    H --> P["ProfileScreen"]
    P -- "AuthService.updateProfile()" --> UDB["SQLite (servora.db)"]
    P -- "AuthService.logout()" --> W
```

### Runtime Layer Responsibilities

1. **Screens (`lib/screens/`)** handle UI rendering, form interaction, navigation, and user feedback.
2. **Services (`lib/services/`)** enforce validation rules, duplicate account checks, password hashing/verification, session lifecycle, reference number generation, and post aggregation.
3. **Repositories (`lib/repositories/`)** supply static catalogs (services, categories, seeded discussions, and initial notifications).
4. **Storage (`lib/storage/`)** abstracts SQLite persistence behind interfaces so unit and widget tests run deterministically with in-memory fakes.
5. **Models (`lib/models/`)** define immutable data structures passed cleanly between layers.

---

## Security & Testing Notes

- Passwords are **never** stored in plaintext; only salted PBKDF2-HMAC-SHA256 hashes are written to `servora.db`.
- Session tokens are generated with `Random.secure()` and stored hashed with SHA-256 alongside an expiration timestamp.
- Demo tracking statuses are **simulated locally** and explicitly labeled as `(Demo)` in the UI.
- Automated tests live in `test/`:
  - `test/auth_service_test.dart` — hashing, registration, login, duplicate prevention, session restore/expiration/logout, and profile updates.
  - `test/application_service_test.dart` — unique reference number generation and persistence.
  - `test/community_service_test.dart` — post validation and persistence.
  - `test/widget_test.dart` — end-to-end widget flows, navigation, form validation, theme checks, and compact `360×640` Android viewport checks.
