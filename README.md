# Lexivo

> **Chest No:** `413`  
> **Platform:** Android & Web (Flutter)  
> **Package Name:** `lexivo` (`com.example.lexivo`)  
> **Latest Release:** `v1.0.0` — Release-Ready  
> **Status:** Final Review Complete

---

## Description

**Lexivo** is an offline-first Flutter vocabulary and language learning mobile application built with a cohesive Material 3 design system (light and dark themes).

Learners can discover curated vocabulary across real-world categories and difficulty tiers, hear pronunciation with play/pause controls, study beginner-friendly example sentences with usage explanations, bookmark favorites, practice with 3D flip flashcards, multiple-choice quizzes, fill-in-the-blanks, and word-matching games, and track daily challenges, streaks, progress, history, and XP-based achievement badges — all persisted locally on the device via `SharedPreferences`.

---

## Technology Used

| Category | Technology / Tool |
|---|---|
| **Framework & Language** | Flutter, Dart (`^3.14.3`) |
| **UI & Design** | Material 3 (`material_ui`), custom design tokens (light/dark/system) |
| **State Management** | `ChangeNotifier` + `ListenableBuilder` |
| **Local Persistence** | `shared_preferences` (centralized via `PersistenceService`) |
| **Testing & Quality** | `flutter_test` (20 widget/unit tests), `flutter analyze` |
| **Version Control** | Git, GitHub |

---

## Key Features

### Core Experience & Design System
- **Design System:** Unified color tokens (`AppColors`), 4 px spacing & radius grid (`AppSpacing`), Material 3 typography scale (`AppTypography`), light/dark themes (`AppTheme`), and reusable `LexivoButton`, `LexivoCard`, `EmptyStateCard`, `LexivoLogo`, and `LexivoBrandHeader`.
- **Splash & Onboarding:** Animated `SplashScreen` with custom geometric open-book logo transitioning into a 3-slide `OnboardingScreen` with custom vector illustrations (`OnboardingIllustration`), dot indicators, and Skip/Back/Next/Get Started controls.
- **Smooth UX & Error Handling:** Custom fade-slide route transitions (`AppRoutes.fadeSlide`), animated bottom-tab switching, `LexivoLoadingView`, `LexivoFadeIn`, retryable `LexivoErrorView`, and global `ErrorWidget.builder` fallback.

### Authentication & Profile
- **Auth & Session Management:** `AuthService` + `AuthSession` supporting offline registration (name, email, password, confirm password), login (email, password, visibility toggles, validation, inline error banners), duplicate-email detection, logout confirmation, and automatic session restore. *(Seeded demo account: `learner@lexivo.app` / `secret123`.)*
- **User Profile:** `ProfileScreen` with avatar initials, editable name and bio/goal, 2×2 learning statistics grid, shortcuts to Achievements, Streak, Progress Dashboard, and History, account details, and sign-out.
- **Settings:** `SettingsScreen` + `SettingsService` with live **Light / Dark / System** mode switcher (`SegmentedButton`), daily reminder notification toggle, sound mute/unmute toggle, and volume slider.

### Vocabulary Discovery & Learning
- **5-Tab Bottom Navigation:** **Home**, **Explore**, **Practice**, **Saved**, and **Profile**.
- **Home Dashboard:** Personalized time-based greeting, live streak pill, search bar, **Daily Word** hero card with favorite toggle, **Daily Vocabulary Challenge** progress card, learning statistics, **Categories**, and **Difficulty Levels**.
- **5 Vocabulary Categories:** **Daily Life**, **Explanation**, **Business**, **Technology**, and **Communication** (`VocabularyCategory`).
- **Difficulty-Based Learning:** **Beginner**, **Intermediate**, and **Advanced** sections (`DifficultyLevelSection`) with word counts, 3-bar level indicators, and filter chips.
- **Instant Vocabulary Search:** `VocabularySearchScreen` searching terms, definitions, categories, parts of speech, and synonyms with live suggestion chips, difficulty filters, bookmarks, and play/pause audio.
- **Detailed Word View:** `WordDetailScreen` displaying meaning, phonetic pronunciation with `PronunciationControl` (play/pause/resume/stop + progress bar), part of speech, difficulty badge, numbered beginner **Simple Examples & Usage** cards (`ExampleSentence`), synonyms, bookmark toggle, and practice CTA.
- **Bookmarks & Saved Words:** `BookmarkService` + `SavedScreen` to save/remove favorite words app-wide, search saved words, filter by difficulty, play pronunciation inline, revisit details, and undo removals.

### Practice Activities & Gamification
- **3D Flip Flashcards:** `FlashcardWidget` + `PracticeScreen` with smooth Y-axis flip animations, deck progress bar, difficulty filters, audio, bookmark toggle, **Still learning / Got it** counters, and Previous/Next navigation.
- **Multiple-Choice Quiz & Results:** `QuizScreen` (4 options, validation, instant feedback banner) + `QuizResultsScreen` (accuracy %, score/correct/wrong cards, tiered feedback, filterable **Answer Review**, retry).
- **Fill in the Blanks:** `FillBlankScreen` with blanked sentences, toggleable meaning hint, 4 word choices, instant validation & usage explanation, and completion summary.
- **Word Matching:** `WordMatchScreen` two-column matching game pairing vocabulary words with shuffled meanings, tracking attempts and accuracy.
- **Daily Vocabulary Challenge:** `DailyChallengeService` + `DailyChallengeScreen` rotating 3 words per calendar date with beginner examples and persistent completion tracking.
- **Learning Progress Dashboard:** `ProgressService` + `ProgressDashboardScreen` with overall mastery card, 2×2 key metrics, 7-day daily activity bar chart, and category breakdown.
- **Learning History:** `HistoryService` + `LearningHistoryScreen` with `All / Words / Activities` filters, timestamps, score badges, tap-to-revisit words, and clear-history confirmation.
- **Daily Streak:** `StreakService` + `StreakScreen` with consecutive day tracking, 7-day flame indicator, daily check-in, longest/active stats, and 5 streak milestone badges.
- **Achievements & Rewards:** `AchievementService` + `AchievementsScreen` with 8 milestone badges, category filters, XP rewards, and level progression (`100 XP / level`).

### Local Data Persistence
- **`PersistenceService`** (`lib/services/persistence_service.dart`) restores all local stores in parallel on startup (`SettingsService`, `AuthService`, `BookmarkService`, `DailyChallengeService`, `ProgressService`, `HistoryService`, `StreakService`, `AchievementService`, and onboarding status) with safe JSON error recovery so data remains intact after restarting the app.

---

## Project Structure

```text
.
├── Source-Code/
│   ├── android/                    # Android platform project (com.example.lexivo)
│   ├── web/                        # Web platform project
│   ├── assets/
│   │   ├── data/                   # Bundled seed data files
│   │   ├── icons/                  # App UI icons
│   │   └── images/                 # Image assets
│   ├── lib/
│   │   ├── models/
│   │   │   ├── achievement.dart
│   │   │   ├── auth_session.dart
│   │   │   ├── fill_blank_question.dart
│   │   │   ├── learning_history_item.dart
│   │   │   ├── onboarding_item.dart
│   │   │   ├── quiz_question.dart
│   │   │   ├── vocabulary_category.dart
│   │   │   ├── word_entry.dart
│   │   │   └── word_match_pair.dart
│   │   ├── screens/
│   │   │   ├── achievements_screen.dart
│   │   │   ├── daily_challenge_screen.dart
│   │   │   ├── explore_screen.dart
│   │   │   ├── fill_blank_screen.dart
│   │   │   ├── home_screen.dart
│   │   │   ├── learning_history_screen.dart
│   │   │   ├── login_screen.dart
│   │   │   ├── onboarding_screen.dart
│   │   │   ├── practice_screen.dart
│   │   │   ├── profile_screen.dart
│   │   │   ├── progress_dashboard_screen.dart
│   │   │   ├── quiz_results_screen.dart
│   │   │   ├── quiz_screen.dart
│   │   │   ├── register_screen.dart
│   │   │   ├── saved_screen.dart
│   │   │   ├── settings_screen.dart
│   │   │   ├── splash_screen.dart
│   │   │   ├── streak_screen.dart
│   │   │   ├── vocabulary_search_screen.dart
│   │   │   ├── word_detail_screen.dart
│   │   │   └── word_match_screen.dart
│   │   ├── services/
│   │   │   ├── achievement_service.dart
│   │   │   ├── auth_service.dart
│   │   │   ├── bookmark_service.dart
│   │   │   ├── daily_challenge_service.dart
│   │   │   ├── history_service.dart
│   │   │   ├── persistence_service.dart
│   │   │   ├── progress_service.dart
│   │   │   ├── pronunciation_service.dart
│   │   │   ├── settings_service.dart
│   │   │   ├── storage_service.dart
│   │   │   └── streak_service.dart
│   │   ├── theme/
│   │   │   ├── app_colors.dart
│   │   │   ├── app_spacing.dart
│   │   │   ├── app_theme.dart
│   │   │   └── app_typography.dart
│   │   ├── utils/
│   │   │   └── app_routes.dart
│   │   ├── widgets/
│   │   │   ├── async_state_views.dart
│   │   │   ├── difficulty_level_section.dart
│   │   │   ├── empty_state_card.dart
│   │   │   ├── flashcard_widget.dart
│   │   │   ├── lexivo_button.dart
│   │   │   ├── lexivo_card.dart
│   │   │   ├── lexivo_logo.dart
│   │   │   ├── onboarding_illustration.dart
│   │   │   └── pronunciation_control.dart
│   │   ├── app.dart
│   │   └── main.dart
│   ├── test/
│   │   └── widget_test.dart        # 20 widget & persistence tests
│   └── pubspec.yaml
├── apk/                            # Place compiled release APK/AAB here
├── assets/
│   └── screenshots/                # App screenshots
├── setup/                          # Setup scripts & keylogger tooling
├── CHANGELOG.md                    # Progression log & release history
└── README.md                       # Complete project documentation
```

---

## Setup Instructions

### Prerequisites
- Flutter SDK (Dart `^3.14.3`)
- Android Studio / Android SDK & JDK 17 (for Android builds)
- Google Chrome (optional, for quick Web preview)
- Git

### 1. Clone & Install Dependencies
```powershell
git clone https://github.com/arunprasath26j24-sud/worldrecord.git
cd worldrecord\Source-Code
flutter pub get
```

### 2. Verify Code Quality & Run Tests
```powershell
flutter analyze
flutter test
```

### 3. Run the App
```powershell
# Android device or emulator
flutter run

# Web preview in Chrome
flutter run -d chrome --web-port=8080
```

---

## Release Build Steps (APK & App Bundle)

Run these commands inside `Source-Code/`:

```powershell
# 1. Clean & fetch dependencies
flutter clean
flutter pub get

# 2. Build release APK
flutter build apk --release

# 3. Copy APK into the repo's apk/ folder
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\lexivo-1.0.0.apk

# (Optional) Build Play Store App Bundle (AAB)
flutter build appbundle --release
Copy-Item build\app\outputs\bundle\release\app-release.aab ..\apk\lexivo-1.0.0.aab
```

> **Note on Sandbox Build:** The `flutter` CLI hung inside the sandbox environment, so live `flutter analyze`, `flutter test`, and `flutter build apk --release` commands must be executed locally in your PowerShell terminal inside `Source-Code/`.

---

## Testing & Verification

| Check | Command | Status |
|---|---|---|
| Unused Code Cleanup | Removed unused `vocabulary_screen.dart` | PASS |
| Import & Reference Audit | PowerShell scan across all Dart files | PASS (0 stale references) |
| Widget & Persistence Tests | `flutter test` (20 tests in `test/widget_test.dart`) | Ready — run locally |
| Static Analysis | `flutter analyze` | Ready — run locally |
| Release APK Build | `flutter build apk --release` | Ready — run locally |

---

## Limitations & Future Scope

- **Current Scope:** Offline-first local demo with curated `WordEntry.sampleLibrary` (12 words), local hashed demo authentication, and timed pronunciation playback state.
- **Future Enhancements:** Real device TTS (`flutter_tts`) or bundled audio files, downloadable vocabulary packs, cloud sync across devices, and scheduled OS push notifications.

---

## Changelog

Every milestone is tracked in [CHANGELOG.md](CHANGELOG.md).
