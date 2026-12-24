# Oppora — Implementation & Architecture Plan

## 1. Goal
- **App Name:** Oppora
- **Statement:** Learners often struggle to practice or apply opposite words without clear examples and regular guidance. Oppora offers focused learning material and interactive practice activities to build confidence and understanding.
- **Outcome:** Learners can search and study opposite words with examples and usage tips, practice through guided activities and quizzes, check their understanding with results, and revisit saved words offline.

## 2. Modules & Navigation

| # | Module | Route / Tab | Responsibility |
| :--- | :--- | :--- | :--- |
| 1 | Home dashboard | Tab 1 (`/home`) | Featured pair of the day, quick stats, streak, category shortcuts, quick-start Practice CTA |
| 2 | Opposite words dictionary | Tab 2 (`/dictionary`) | Browsable list of opposite-word pairs with bookmarking and sorting |
| 3 | Word search | `/search` | Real-time case-insensitive search across words, opposites, and example sentences |
| 4 | Word details with examples | `/word-detail` | Hero pair card, part of speech, usage guidance tip, example sentences, studied/saved toggles, Prev/Next |
| 5 | Learning categories | `/categories` | Category grid (Daily Life, Emotions, Nature, School & Work, Actions, Descriptors, Directions & Time, Advanced) |
| 6 | Practice activities | Tab 3 (`/practice`) | Practice hub for Multiple Choice Quiz, Match the Opposites, Fill in the Blank, Timed Quick Drill |
| 7 | Multiple-choice quizzes | `/quiz` | Configurable quizzes with smart distractors, instant feedback, and explanations |
| 8 | Quiz results | `/quiz-results` | Score percentage, missed pairs list, Save for Review, Retry Missed, streak update |
| 9 | Saved/favourite words | Tab 4 (`/saved`) | Bookmarked & Needs Review lists with filter tabs, undo remove, and Practice Saved |
| 10 | User profile and settings | Tab 5 (`/profile`) | Mastery progress, streak, daily goal, Light/Dark/System theme toggle, reset progress |

## 3. Data Model & Offline-First Persistence
- **Local dataset:** `Source-Code/assets/data/opposites.json` (80–120 curated pairs with examples, difficulty, part of speech, category, and usage tips).
- **Models (`lib/models/`):**
  - `OppositePair` — core word ↔ opposite entry with examples, category, difficulty, part of speech, and tip.
  - `LearningCategory` — category id, label, description, and icon key.
  - `QuizModels` — `PracticeActivityType`, `QuizQuestion`, `QuizAnswer`, `QuizResult`.
  - `UserProgress` — saved IDs, studied IDs, weak/mistake IDs, streak, daily goal, theme mode, quiz history.
- **Persistence (`lib/services/storage_service.dart`):**
  - Abstract `StorageService` interface with an `InMemoryStorageService` baseline for testing.
  - Backed by `shared_preferences` in the persistence milestone for full offline storage.
- **State (`lib/services/app_state.dart`):**
  - `ChangeNotifier` controller coordinating repository queries and user progress updates across all tabs.

## 4. Theme
- **Material 3** with both **Light** and **Dark** themes derived from a cohesive seed palette (`#2563EB` Indigo-Blue primary) defined in `lib/core/theme/app_theme.dart`.
- High-contrast surfaces, rounded cards, clear typography hierarchy, and adaptive bottom `NavigationBar`.

## 5. Folder Structure (`Source-Code/lib/`)

```text
lib/
  main.dart
  app.dart
  core/
    constants/
      app_constants.dart
      app_routes.dart
    theme/
      app_theme.dart
  models/
    learning_category.dart
    opposite_pair.dart
    quiz_models.dart
    user_progress.dart
  data/
    opposite_data_source.dart
  services/
    app_state.dart
    opposite_repository.dart
    storage_service.dart
  widgets/
    app_shell.dart
    module_placeholder.dart
  screens/
    home/home_dashboard_screen.dart
    dictionary/dictionary_screen.dart
    search/word_search_screen.dart
    word_detail/word_detail_screen.dart
    categories/categories_screen.dart
    practice/practice_hub_screen.dart
    quiz/quiz_screen.dart
    quiz_results/quiz_results_screen.dart
    saved/saved_words_screen.dart
    profile/profile_settings_screen.dart
```

## 6. Milestones & Screenshots

| Milestone | Scope | Screenshot (`assets/screenshots/`) |
| :--- | :--- | :--- |
| M1 | Architecture, Material 3 themes, dataset, models, repository, storage, Home dashboard | `01-home-dashboard.png` |
| M2 | Dictionary, Search, Categories, Word Detail with examples & usage tips | `02-dictionary-search.png` |
| M3 | Practice Hub & Multiple-choice quiz | `03-practice-hub.png` |
| M4 | Additional practice modes & Quiz Results | `04-quiz-results.png` |
| M5 | Saved/favourite words & review workflow | `05-saved-words.png` |
| M6 | Profile, mastery stats, settings, accessibility polish & tests | `06-profile-settings.png` |

## 7. Verification
- Run `flutter analyze` (expect 0 errors) and `flutter test` (all pass) at each milestone.
- Run release builds (`flutter build apk --release`, `flutter build appbundle --release`) at the end and copy outputs to `apk/`.

## 8. Risks & Prerequisites
- **Flutter SDK & Android SDK (`adb`):** Currently missing from `PATH` on this machine. Install and add to `PATH` before running `flutter create`, `flutter pub get`, `flutter analyze`, `flutter test`, and release builds.
- **No backend required:** Keeping all data offline-first avoids auth/network failures and keeps the app fast and reliable.
