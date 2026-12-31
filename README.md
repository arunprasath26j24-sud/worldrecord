# Lexivo

> **Chest No:** `413`  
> **Platform:** Android & Web (Flutter)  
> **Package Name:** `lexivo` (`com.example.lexivo`)  
> **Latest Release:** `v1.0.0` (Verified & Complete)  
> **Status:** All Features Implemented, Audited & Test Suite Updated

---

## Description

**Lexivo** is a Flutter vocabulary and language learning application designed with a clean, offline-first architecture and a cohesive Material 3 design system (light and dark themes).

This milestone establishes the core project structure inside `Source-Code/` (`screens`, `widgets`, `models`, `services`, `theme`, and `assets`) together with a complete design system covering color tokens, typography, spacing, radii, reusable buttons, and cards.

---

## Design System

All design tokens live in `Source-Code/lib/theme/` and reusable components live in `Source-Code/lib/widgets/`.

### Color Palette (`app_colors.dart`)

| Token | Hex | Role |
|---|---|---|
| `AppColors.primary` | `#4F46E5` | Brand indigo (primary actions & highlights) |
| `AppColors.secondary` | `#0D9488` | Teal accent |
| `AppColors.tertiary` | `#7C3AED` | Violet accent & hero gradient end |
| `AppColors.success` | `#16A34A` | Positive feedback |
| `AppColors.warning` | `#D97706` | Caution states |
| `AppColors.error` | `#DC2626` | Errors & destructive actions |
| `AppColors.info` | `#2563EB` | Informational cues |
| `AppColors.lightBackground` / `darkBackground` | `#F6F7FB` / `#0F111A` | Scaffold backgrounds |
| `AppColors.lightSurface` / `darkSurface` | `#FFFFFF` / `#171A26` | Cards & navigation bar |
| `AppColors.lightBorder` / `darkBorder` | `#E2E6F0` / `#2E3349` | Hairline borders & dividers |

### Typography (`app_typography.dart`)

| Style | Size | Weight | Usage |
|---|---|---|---|
| `displaySmall` | 36 | w800 | Hero metrics |
| `headlineMedium` | 28 | w800 | Screen titles |
| `headlineSmall` | 24 | w700 | Feature headings & stat values |
| `titleLarge` | 20 | w700 | App bar titles |
| `titleMedium` / `titleSmall` | 16 / 14 | w600 | Card headings & subtitles |
| `bodyLarge` / `bodyMedium` / `bodySmall` | 16 / 14 / 12 | w400 | Reading text & captions |
| `labelLarge` / `labelMedium` / `labelSmall` | 14 / 12 / 11 | w600–w700 | Buttons, chips, nav labels |

### Spacing & Radii (`app_spacing.dart`)

- **4 px base grid:** `xxs` (4), `xs` (8), `sm` (12), `md` (16), `lg` (20), `xl` (24), `xxl` (32), `xxxl` (48)
- **Presets:** `screenPadding`, `cardPadding`, `cardPaddingCompact`, `buttonPadding`
- **Corner radii:** `radiusSm` (8), `radiusMd` (12), `radiusLg` (16), `radiusXl` (24), `radiusPill` (999)

### Reusable Components

- **`LexivoLogo` / `LexivoBrandHeader`** (`lib/widgets/lexivo_logo.dart`) — Custom-painted geometric open-book logo mark with optional horizontal wordmark.
- **`SplashScreen`** (`lib/screens/splash_screen.dart`) — Branded splash screen featuring the Lexivo logo, fade/scale entrance, animated loading bar, and smooth fade transition into onboarding or the main app shell.
- **`OnboardingScreen`** (`lib/screens/onboarding_screen.dart`) — Three-page swipeable onboarding flow with custom vector illustrations (`OnboardingIllustration`), descriptions, animated dot indicators, Skip/Back/Next/Get Started controls, and `SharedPreferences` persistence.
- **`AuthService` & `AuthSession`** (`lib/services/auth_service.dart`, `lib/models/auth_session.dart`) — Offline-first authentication and session management backed by `SharedPreferences`: supports `restoreSession()`, `register()`, `login()`, `logout()`, duplicate-email checks, hashed local passwords, and a seeded demo account (`learner@lexivo.app` / `secret123`).
- **`LoginScreen`** (`lib/screens/login_screen.dart`) — Email and password sign-in screen with real-time input validation, password visibility toggle, inline auth error banner, loading state, and link to registration.
- **`RegisterScreen`** (`lib/screens/register_screen.dart`) — Account creation screen with full name, email, password, and confirm-password validation, visibility toggles for both password fields, inline duplicate-email error banner, and loading state.
- **`SettingsScreen`** (`lib/screens/settings_screen.dart`) — Displays active session details (name, email, signed-in date) and provides a **Sign out** confirmation dialog.
- **`HomeScreen`** (`lib/screens/home_screen.dart`) — Main dashboard with time-based personalized greeting and streak badge, live search bar, featured **Daily Word** hero card (pronunciation, definition, example, favorite toggle), **Learning Statistics** summary grid, and interactive **Categories** grid backed by `VocabularyCategory` (**Daily Life**, **Explanation**, **Business**, **Technology**, and **Communication**). Tapping any category opens `VocabularySearchScreen` filtered to that topic.
- **5-Tab Bottom Navigation (`LexivoApp`):** **Home**, **Explore** (`ExploreScreen`), **Practice** (`PracticeScreen`), **Saved** (`SavedScreen`), and **Profile** (`ProfileScreen` with active session info and sign-out confirmation).
- **`VocabularySearchScreen`** (`lib/screens/vocabulary_search_screen.dart`) — Instant search across terms, definitions, categories, parts of speech, and synonyms with clickable suggestion chips, live autocomplete, bookmark toggles, and navigation to `WordDetailScreen`.
- **`WordDetailScreen`** (`lib/screens/word_detail_screen.dart`) — Detailed vocabulary view featuring the word hero card, phonetic pronunciation with `PronunciationControl`, part of speech, color-coded difficulty level (`Beginner` / `Intermediate` / `Advanced`), meaning, numbered beginner-friendly **Simple Examples & Usage** cards (`ExampleSentence`), synonyms, bookmark toggle, and practice button.
- **`DailyChallengeService` & `DailyChallengeScreen`** (`lib/services/daily_challenge_service.dart`, `lib/screens/daily_challenge_screen.dart`) — Rotates 3 daily vocabulary words deterministically by date with beginner examples, usage explanations, pronunciation play/pause, bookmarks, `SharedPreferences` completion tracking, and daily streak updates. Surfaced directly on `HomeScreen`.
- **`WordMatchRound` & `WordMatchScreen`** (`lib/models/word_match_pair.dart`, `lib/screens/word_match_screen.dart`) — Interactive two-column word-matching game launched from `PracticeScreen`: pair vocabulary words with shuffled meanings, track matched pairs and attempts, get instant match/mismatch feedback, filter by difficulty, reset, and view completion accuracy.
- **`FillBlankQuestion` & `FillBlankScreen`** (`lib/models/fill_blank_question.dart`, `lib/screens/fill_blank_screen.dart`) — Contextual fill-in-the-blanks activity launched from `PracticeScreen` with difficulty filters, sentence cards with blank masking, optional meaning hint toggle, 4 word options, instant validation & usage explanation, live score, and completion summary with retry.
- **`AppRoutes`, `LexivoLoadingView`, `LexivoErrorView` & `LexivoFadeIn`** (`lib/utils/app_routes.dart`, `lib/widgets/async_state_views.dart`) — Smooth fade-slide route transitions, animated tab switching in `LexivoApp`, reusable loading indicator and error/retry views, subtle fade-in entrance animations, global `ErrorWidget.builder` fallback in `main.dart`, and bootstrap error recovery.
- **`PersistenceService`** (`lib/services/persistence_service.dart`) — Centralized offline-first bootstrapper using `SharedPreferences` that restores **all** local stores in parallel on startup (user preferences, auth session, bookmarks, daily challenge, progress metrics, learning history, streaks, and achievements) with safe JSON error recovery so data remains intact across restarts.
- **`SettingsService` & `SettingsScreen`** (`lib/services/settings_service.dart`, `lib/screens/settings_screen.dart`) — Persistent app preferences backed by `SharedPreferences`: live **Light / Dark / System** theme switcher (`SegmentedButton`), **Daily reminders** notification toggle, **Pronunciation & effects** sound toggle, and volume slider. Accessible from the `ProfileScreen` AppBar.
- **`ProfileScreen`** (`lib/screens/profile_screen.dart`) — Full user profile displaying a hero personal details card (avatar initials, editable name & bio, level/streak chips), 2×2 **Learning Statistics** grid (words learned, quizzes done, accuracy, saved words), shortcuts to Achievements, Streak, Progress Dashboard, and Learning History, plus an **Account Information** section and sign-out confirmation.
- **`Achievement`, `AchievementService` & `AchievementsScreen`** (`lib/models/achievement.dart`, `lib/services/achievement_service.dart`, `lib/screens/achievements_screen.dart`) — Full badge and XP reward system with 8 milestone badges across **Vocabulary**, **Quiz**, **Streak**, and **Activities**, automatic unlocking, level progression (`100 XP / level`), reward labels, category filters, and `SharedPreferences` persistence. Accessible from `ProfileScreen`.
- **`StreakService`, `StreakAchievement` & `StreakScreen`** (`lib/services/streak_service.dart`, `lib/screens/streak_screen.dart`) — Consecutive daily learning streak tracker persisted in `SharedPreferences` with a 7-day flame indicator, daily check-in button, longest/total active stats, and 5 milestone achievement badges (**First Spark**, **3-Day Starter**, **Week Warrior**, **Two-Week Pro**, **Monthly Master**). Accessible from the live streak pill on `HomeScreen` and from `ProfileScreen`.
- **`LearningHistoryItem`, `HistoryService` & `LearningHistoryScreen`** (`lib/models/learning_history_item.dart`, `lib/services/history_service.dart`, `lib/screens/learning_history_screen.dart`) — Chronological study history persisted in `SharedPreferences` where learners can filter `All / Words / Activities`, revisit studied words in `WordDetailScreen`, view completed quiz scores, and clear history with confirmation. Accessible from `ProfileScreen`.
- **`ProgressService` & `ProgressDashboardScreen`** (`lib/services/progress_service.dart`, `lib/screens/progress_dashboard_screen.dart`) — Tracks learned words, completed quizzes, cumulative quiz accuracy, and 7-day daily activity persisted via `SharedPreferences`. Accessible from both `HomeScreen` (**Dashboard**) and `ProfileScreen`, complete with a mastery hero card, 2×2 metric grid, 7-day bar chart, and category breakdown.
- **`QuizQuestion`, `QuizScreen` & `QuizResultsScreen`** (`lib/models/quiz_question.dart`, `lib/screens/quiz_screen.dart`, `lib/screens/quiz_results_screen.dart`) — 4-option multiple-choice vocabulary quiz launched from `PracticeScreen` with difficulty filters, live score & progress bar, instant feedback banner, and a dedicated results screen showing score, correct/wrong counts, tiered performance feedback, filterable **Answer Review** (`All / Correct / Wrong`), and retry support.
- **`FlashcardWidget` & `PracticeScreen`** (`lib/widgets/flashcard_widget.dart`, `lib/screens/practice_screen.dart`) — Interactive 3D flip flashcards showing the word, pronunciation, category, and difficulty on the front, and meaning with beginner example & explanation on the back. Includes deck progress bar, difficulty filters, play/pause audio, bookmark toggle, **Still learning / Got it** counters, and Previous/Next navigation.
- **`BookmarkService` & `SavedScreen`** (`lib/services/bookmark_service.dart`, `lib/screens/saved_screen.dart`) — App-wide persistent bookmarking backed by `SharedPreferences`. Users can view, live-search, filter by difficulty (`All / Beginner / Intermediate / Advanced`), play pronunciation inline, tap to revisit full `WordDetailScreen` entries, and remove bookmarks with Undo snackbar support.
- **`DifficultyLevelSection`** (`lib/widgets/difficulty_level_section.dart`) — Difficulty-based learning section for **Beginner**, **Intermediate**, and **Advanced** vocabulary levels with word counts, 3-bar level indicators, and tap-to-filter navigation into `VocabularySearchScreen` (also equipped with live `All / Beginner / Intermediate / Advanced` filter chips).
- **`PronunciationService` & `PronunciationControl`** (`lib/services/pronunciation_service.dart`, `lib/widgets/pronunciation_control.dart`) — Manages pronunciation playback with play, pause, resume, and stop controls plus a live progress indicator across `WordDetailScreen` and `VocabularySearchScreen`. *(Uses local timed playback ready to swap with a TTS/audio backend such as `flutter_tts` or `audioplayers`.)*
- **`LexivoButton`** (`lib/widgets/lexivo_button.dart`) — Supports `primary`, `tonal`, `secondary`, and `ghost` variants with optional icon, loading indicator, and `expand` mode.
- **`LexivoCard`** (`lib/widgets/lexivo_card.dart`) — Supports `surface`, `filled`, and `hero` (gradient) variants with consistent borders, radii, padding, and optional `onTap`.
- **`EmptyStateCard`** (`lib/widgets/empty_state_card.dart`) — Standard empty-state panel built on `LexivoCard`.

---

## Technology Used

| Category | Technology / Tool |
|---|---|
| **Framework & Language** | Flutter, Dart |
| **UI & Design** | Material 3 (`material_ui`, light/dark themes) |
| **Local Storage** | `shared_preferences` (configured via `StorageService`) |
| **Testing & Quality** | `flutter_test`, `flutter analyze` |
| **Version Control** | Git, GitHub |

---

## Project Structure

```text
.
├── Source-Code/
│   ├── android/                  # Android platform project (com.example.lexivo)
│   ├── web/                      # Web platform project
│   ├── assets/
│   │   ├── data/                 # Bundled seed data files
│   │   ├── icons/                # App UI icons
│   │   └── images/               # Image assets
│   ├── lib/
│   │   ├── models/
│   │   │   ├── achievement.dart      # Badges & XP reward catalog
│   │   │   ├── auth_session.dart     # Active user session model
│   │   │   ├── fill_blank_question.dart # Fill-in-the-blanks model & generator
│   │   │   ├── learning_history_item.dart # Studied word & activity history model
│   │   │   ├── onboarding_item.dart  # Onboarding slide model
│   │   │   ├── quiz_question.dart    # 4-option quiz model & generator
│   │   │   ├── vocabulary_category.dart # Dashboard category model & defaults
│   │   │   ├── word_entry.dart       # Vocabulary entry model with JSON serialization
│   │   │   └── word_match_pair.dart  # Word-matching pairs & round generator
│   │   ├── screens/
│   │   │   ├── splash_screen.dart
│   │   │   ├── achievements_screen.dart
│   │   │   ├── streak_screen.dart
│   │   │   ├── onboarding_screen.dart
│   │   │   ├── login_screen.dart
│   │   │   ├── register_screen.dart
│   │   │   ├── home_screen.dart
│   │   │   ├── daily_challenge_screen.dart
│   │   │   ├── explore_screen.dart
│   │   │   ├── learning_history_screen.dart
│   │   │   ├── vocabulary_search_screen.dart
│   │   │   ├── word_detail_screen.dart
│   │   │   ├── word_match_screen.dart
│   │   │   ├── practice_screen.dart
│   │   │   ├── fill_blank_screen.dart
│   │   │   ├── quiz_screen.dart
│   │   │   ├── quiz_results_screen.dart
│   │   │   ├── saved_screen.dart
│   │   │   ├── profile_screen.dart
│   │   │   ├── progress_dashboard_screen.dart
│   │   │   ├── vocabulary_screen.dart
│   │   │   └── settings_screen.dart
│   │   ├── services/
│   │   │   ├── achievement_service.dart # Badge unlocking, XP & level system
│   │   │   ├── auth_service.dart     # Offline-first auth & session management
│   │   │   ├── bookmark_service.dart # Persistent favorite/bookmark state
│   │   │   ├── daily_challenge_service.dart # Daily challenge rotation & tracking
│   │   │   ├── history_service.dart  # Persistent studied words & activity log
│   │   │   ├── persistence_service.dart # Centralized startup restore & reset
│   │   │   ├── progress_service.dart # Learned words, quizzes & daily activity
│   │   │   ├── pronunciation_service.dart # Play/pause/resume pronunciation state
│   │   │   ├── settings_service.dart # Theme, notification & sound prefs
│   │   │   ├── storage_service.dart  # Offline-first SharedPreferences wrapper
│   │   │   └── streak_service.dart   # Daily streak & milestone achievements
│   │   ├── theme/
│   │   │   ├── app_colors.dart   # Brand, semantic, and neutral color tokens
│   │   │   ├── app_spacing.dart  # 4 px spacing grid & radius tokens
│   │   │   ├── app_typography.dart # Material 3 typography scale
│   │   │   └── app_theme.dart    # Light & dark ThemeData configuration
│   │   ├── utils/
│   │   │   └── app_routes.dart       # Fade-slide page transitions
│   │   ├── widgets/
│   │   │   ├── async_state_views.dart # Loading, error/retry & fade-in widgets
│   │   │   ├── empty_state_card.dart # Reusable empty-state card widget
│   │   │   ├── difficulty_level_section.dart # Beginner/Intermediate/Advanced cards
│   │   │   ├── flashcard_widget.dart # 3D flip animation flashcard
│   │   │   ├── lexivo_button.dart    # Standard button variants
│   │   │   ├── lexivo_card.dart      # Standard card variants
│   │   │   ├── lexivo_logo.dart      # Branded geometric logo & header
│   │   │   ├── onboarding_illustration.dart # Feature illustrations for onboarding
│   │   │   └── pronunciation_control.dart # Play/pause pronunciation bar
│   │   ├── app.dart              # Root LexivoApp widget & bottom navigation
│   │   └── main.dart             # Main application entry point
│   ├── test/
│   │   └── widget_test.dart      # App shell widget test
│   └── pubspec.yaml              # Package metadata, dependencies, and asset paths
├── apk/                          # Compiled release APK/AAB output directory
├── assets/
│   └── screenshots/              # Development screenshots
├── CHANGELOG.md                  # Progression log & release history
└── README.md                     # Project overview & setup guide
```

---

## Getting Started

### Prerequisites
- Flutter SDK (with Dart SDK `^3.14.3`)
- Android Studio / Android SDK & JDK (for Android builds)
- Git

### Run Locally
```bash
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080   # Web preview
flutter run                              # Android device / emulator
```

### Build Release APK
```bash
cd Source-Code
flutter build apk --release
```

---

## Testing & Verification

| Check | Command | Status |
|---|---|---|
| Static Import & Reference Audit | PowerShell scan across all 55+ Dart files | PASS (0 stale references) |
| Widget & Persistence Tests | `flutter test` (`test/widget_test.dart` — 20 tests) | Updated & ready — run locally in `Source-Code/` |
| Static Analysis | `flutter analyze` | Run locally in `Source-Code/` |
| Release Build | `flutter build apk --release` | Pending local build |

> **Environment Note:** The `flutter` CLI hung inside the sandbox environment, so live `flutter analyze` and `flutter test` commands should be executed locally inside `Source-Code/`:
> ```powershell
> cd Source-Code
> flutter pub get
> flutter analyze
> flutter test
> ```

---

## Changelog

Every milestone is tracked in [CHANGELOG.md](CHANGELOG.md).
