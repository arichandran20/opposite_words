# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [6311aeb] - 2026-12-24 15:28:16 IST

- **Progression**: `25de1e0` --> `065d7d2` --> `6311aeb`
- **Old Commit Hash**: `25de1e0` (changelog commit: `065d7d2`)
- **New Commit Hash**: `6311aeb`
- **Timestamp (IST)**: `2026-12-24 15:28:16 IST`
- **Commit Message**: `feat: add opposite words matching game`

### Progression Summary
Created MatchingGameSession in matching_game_service.dart managing independently shuffled word and opposite columns, selection/matching rules, mistake tracking, mismatch feedback state, scoring with speed bonus, and board reset. Built the touch-friendly responsive MatchingGameScreen with live matched counter, MM:SS elapsed timer, score readout, green/red match highlights, completion trophy card, Replay button, and QuizResult recording. Wired Match the Opposite on PracticeHubScreen directly to MatchingGameScreen and removed an unused import. Added matching_game_test.dart; flutter analyze and flutter test remain pending until Flutter SDK is installed.

### Keylogger Report
Newest local log setup/keylogger/Windows/logs/2026-12-24__13-00-21.log (1842 bytes, last updated 13:13:06 IST) has no newer entries since earlier commits. It reflects previous VS Code and Chrome activity rather than typing for the matching game build. No new keylogger data was recorded during this prompt. Local log files remain untracked and ignored by .gitignore.

---

## [25de1e0] - 2026-12-24 15:20:12 IST

- **Progression**: `35c21f3` --> `e95ac46` --> `25de1e0`
- **Old Commit Hash**: `35c21f3` (changelog commit: `e95ac46`)
- **New Commit Hash**: `25de1e0`
- **Timestamp (IST)**: `2026-12-24 15:20:12 IST`
- **Commit Message**: `feat: add multiple-choice opposite words quiz`

### Progression Summary
Built the 10-question multiple-choice QuizScreen selecting the exact antonym from OppositePair.opposite with 4 lettered options (A-D), one question at a time, linear progress bar, running score, selection highlighting, submission locking to prevent multiple taps, immediate Correct/Incorrect feedback revealing the right answer and example, and Next Question / Finish Quiz navigation. Implemented the completion QuizResultsScreen showing score, accuracy percentage, missed words review with bookmarking, Try Again, and Home actions. Added quiz_screen_test.dart covering all 10 questions, tap locking, feedback, scoring, and completion; flutter analyze and flutter test remain pending until Flutter SDK is installed.

### Keylogger Report
Newest local log setup/keylogger/Windows/logs/2026-12-24__13-00-21.log (1842 bytes, last updated 13:13:06 IST) has no newer entries since earlier commits. It reflects previous VS Code and Chrome activity rather than typing for the multiple-choice quiz build. No new keylogger data was recorded during this prompt. Local log files remain untracked and ignored by .gitignore.

---

## [35c21f3] - 2026-12-24 15:18:24 IST

- **Progression**: `16af2db` --> `862700c` --> `35c21f3`
- **Old Commit Hash**: `16af2db` (changelog commit: `862700c`)
- **New Commit Hash**: `35c21f3`
- **Timestamp (IST)**: `2026-12-24 15:18:24 IST`
- **Commit Message**: `feat: add interactive vocabulary practice activities`

### Progression Summary
Expanded PracticeActivityType to all 5 requested activities (Match the Opposite, Fill in the Missing Opposite, Choose the Correct Answer, Identify the Opposite Word, True or False) with simple English titles, subtitles, and instructions, plus a unified PracticeQuestion model. Created PracticeGenerator to build non-duplicate distractors, sentence blanks, and balanced true/false pairs offline. Built PracticeHubScreen with session stats and activity cards, and PracticeActivityScreen showing one question at a time, immediate green/red feedback revealing the correct answer when wrong, explanation, score tracking, and Next Question / See Results navigation. Added practice_activities_test.dart; flutter analyze and flutter test remain pending until Flutter SDK is installed.

### Keylogger Report
Newest local log setup/keylogger/Windows/logs/2026-12-24__13-00-21.log (1842 bytes, last updated 13:13:06 IST) has no newer entries since earlier commits. It reflects previous VS Code and Chrome activity rather than typing for the practice activities module. No new keylogger data was recorded during this prompt. Local log files remain untracked and ignored by .gitignore.

---

## [16af2db] - 2026-12-24 15:16:25 IST

- **Progression**: `a7e8667` --> `1098049` --> `16af2db`
- **Old Commit Hash**: `a7e8667` (changelog commit: `1098049`)
- **New Commit Hash**: `16af2db`
- **Timestamp (IST)**: `2026-12-24 15:16:25 IST`
- **Commit Message**: `feat: add favourite and saved words functionality`

### Progression Summary
Implemented SharedPreferencesStorageService backed by shared_preferences (JSON-serialized with safe error fallback) and wired it into app.dart so favourites, daily word, recent searches, and onboarding persist across app restarts. Updated OppositePairCard to display a heart favourite icon and optional meanings readout. Built SavedWordsScreen showing saved opposite pairs and both meanings, tap-to-open WordDetailScreen, swipe/tap removal with Undo snackbar, and a friendly empty state linked to the Dictionary tab via AppShell. Added saved_words_screen_test.dart including simulated restart persistence; flutter analyze and flutter test remain pending until Flutter SDK is installed.

### Keylogger Report
Newest local log setup/keylogger/Windows/logs/2026-12-24__13-00-21.log (1842 bytes, last updated 13:13:06 IST) has no newer entries since earlier commits. It reflects previous VS Code and Chrome activity rather than typing for the Saved Words feature. No new keylogger data was recorded during this prompt. Local log files remain untracked and ignored by .gitignore.

---

## [a7e8667] - 2026-12-24 15:13:53 IST

- **Progression**: `b2abb8e` --> `a26f244` --> `a7e8667`
- **Old Commit Hash**: `b2abb8e` (changelog commit: `a26f244`)
- **New Commit Hash**: `a7e8667`
- **Timestamp (IST)**: `2026-12-24 15:13:53 IST`
- **Commit Message**: `feat: add daily opposite word feature`

### Progression Summary
Created DailyWordService for deterministic UTC-safe calendar-day selection that keeps the same Daily Word all day and advances to a new pair on the next calendar day. Added dailyWordDate and dailyWordPairId persistence in UserProgress and wired an injectable clock + refreshDailyWord() in AppState via StorageService. Upgraded HomeDashboardScreen's Daily Word card to display the Daily Word badge, calendar date, both words, meanings, both example sentences, Study Pair button, and Save Word button/bookmark icon. Added daily_word_service_test.dart; flutter analyze and flutter test remain pending until Flutter SDK is installed.

### Keylogger Report
Newest local log setup/keylogger/Windows/logs/2026-12-24__13-00-21.log (1842 bytes, last updated 13:13:06 IST) has no newer entries since earlier commits. It reflects previous VS Code and Chrome activity rather than typing for the Daily Word feature. No new keylogger data was recorded during this prompt. Local log files remain untracked and ignored by .gitignore.

---

## [b2abb8e] - 2026-12-24 15:12:08 IST

- **Progression**: `cc44579` --> `218300c` --> `b2abb8e`
- **Old Commit Hash**: `cc44579` (changelog commit: `218300c`)
- **New Commit Hash**: `b2abb8e`
- **Timestamp (IST)**: `2026-12-24 15:12:08 IST`
- **Commit Message**: `feat: add opposite words learning categories`

### Progression Summary
Organized Oppora into the 8 requested learning categories (Emotions, Size, Nature, Speed, Actions, Qualities, Time, Position) and expanded Source-Code/assets/data/opposites.json to 131 validated pairs with zero missing fields or duplicate words (including Love/Hate, Tall/Short, Quick/Slow, Accept/Reject, Good/Bad, Before/After, and Above/Below). Updated HomeDashboardScreen icon mappings and built CategoriesScreen with responsive category cards, word counts, sample previews, and CategoryWordsScreen with difficulty filter chips and WordDetail navigation. Added categories_screen_test.dart; flutter analyze and flutter test remain pending until Flutter SDK is installed.

### Keylogger Report
Newest local log setup/keylogger/Windows/logs/2026-12-24__13-00-21.log (1842 bytes, last updated 13:13:06 IST) has no newer entries since earlier commits. It reflects previous VS Code and Chrome activity rather than typing for the learning categories update. No new keylogger data was recorded during this prompt. Local log files remain untracked and ignored by .gitignore.

---

## [cc44579] - 2026-12-24 15:08:07 IST

- **Progression**: `201d178` --> `ac3b719` --> `cc44579`
- **Old Commit Hash**: `201d178` (changelog commit: `ac3b719`)
- **New Commit Hash**: `cc44579`
- **Timestamp (IST)**: `2026-12-24 15:08:07 IST`
- **Commit Message**: `feat: add detailed word learning screen`

### Progression Summary
Extended OppositePair with meanings, phonetic pronunciations, and synonyms, and enriched all 108 pairs in Source-Code/assets/data/opposites.json (validated complete with zero missing fields). Added PronunciationService for offline phonetic guidance and OppositeRepository.relatedPairs() to surface matching category pairs. Built the full beginner-friendly WordDetailScreen with gradient hero pair card, pronunciation buttons, word/opposite meaning cards with highlighted example sentences, synonyms chips, usage tip card, Add to Favourites/Mark Studied actions, and Related Opposite Words navigation. Added word_detail_screen_test.dart; flutter analyze and flutter test remain pending until Flutter SDK is installed.

### Keylogger Report
Newest local log setup/keylogger/Windows/logs/2026-12-24__13-00-21.log (1842 bytes, last updated 13:13:06 IST) has no newer entries since earlier commits. It reflects previous VS Code and Chrome activity rather than typing for the word detail screen. No new keylogger data was recorded during this prompt. Local log files remain untracked and ignored by .gitignore.

---

## [201d178] - 2026-12-24 15:04:16 IST

- **Progression**: `3dd6fc0` --> `5af1991` --> `201d178`
- **Old Commit Hash**: `3dd6fc0` (changelog commit: `5af1991`)
- **New Commit Hash**: `201d178`
- **Timestamp (IST)**: `2026-12-24 15:04:16 IST`
- **Commit Message**: `feat: implement opposite words search`

### Progression Summary
Implemented live case-insensitive opposite-word search in WordSearchScreen matching both original words and opposites while typing, with ranked exact/prefix/substring results in OppositeRepository. Added recentSearches persistence in UserProgress and AppState (add, remove, clear all, capped at 8) plus a clear button, clear empty state, popular pairs suggestions, bookmarking, and navigation to WordDetailScreen. Added word_search_screen_test.dart covering mixed-case, opposite-word, clear, empty, and recent-search flows; flutter analyze and flutter test remain pending until Flutter SDK is installed.

### Keylogger Report
Newest local log setup/keylogger/Windows/logs/2026-12-24__13-00-21.log (1842 bytes, last updated 13:13:06 IST) has no newer entries since earlier commits. It reflects previous VS Code and Chrome activity rather than typing for the word search module. No new keylogger data was recorded during this prompt. Local log files remain untracked and ignored by .gitignore.

---

## [3dd6fc0] - 2026-12-24 15:03:28 IST

- **Progression**: `9dbe7d1` --> `8438a8c` --> `3dd6fc0`
- **Old Commit Hash**: `9dbe7d1` (changelog commit: `8438a8c`)
- **New Commit Hash**: `3dd6fc0`
- **Timestamp (IST)**: `2026-12-24 15:03:28 IST`
- **Commit Message**: `feat: add opposite words dictionary`

### Progression Summary
Created Source-Code/assets/data/opposites.json with 108 verified opposite-word pairs (18 per category across all 6 categories) validated for unique IDs, unique words, complete fields, and matching example sentences. Updated LocalOppositeDataSource to load the bundled JSON asset and OppositeRepository to sort alphabetically and resolve category names. Built OppositePairCard and the full alphabetical DictionaryScreen with category filter chips, chunked Load more pagination, and a helpful empty state. Added dictionary_screen_test.dart and updated home_dashboard_screen_test.dart to inject sample JSON; flutter analyze and flutter test remain pending until Flutter SDK is installed.

### Keylogger Report
Newest local log setup/keylogger/Windows/logs/2026-12-24__13-00-21.log (1842 bytes, last updated 13:13:06 IST) has no newer entries since earlier commits. It reflects previous VS Code and Chrome activity rather than typing for the dictionary dataset and screen. No new keylogger data was recorded during this prompt. Local log files remain untracked and ignored by .gitignore.

---

## [9dbe7d1] - 2026-12-24 14:49:32 IST

- **Progression**: `3c6ebbf` --> `9df5ef3` --> `9dbe7d1`
- **Old Commit Hash**: `3c6ebbf` (changelog commit: `9df5ef3`)
- **New Commit Hash**: `9dbe7d1`
- **Timestamp (IST)**: `2026-12-24 14:49:32 IST`
- **Commit Message**: `feat: build Oppora home dashboard`

### Progression Summary
Built the full Oppora HomeDashboardScreen with welcome header, OpporaAppBar logo, search shortcut bar, gradient Daily Word card with live bookmark toggle, responsive learning categories grid, Practice Quiz card, Saved Words shortcut, and Learning Progress summary card. Added 8 initial sample opposite-word pairs across all 6 categories in LocalOppositeDataSource. Wired onSelectTab from AppShell so tab shortcuts switch tabs cleanly without stacking routes, and ensured every button navigates to its target screen. Added home_dashboard_screen_test.dart; flutter analyze and flutter test remain pending because Flutter SDK is still missing from PATH.

### Keylogger Report
Newest local log setup/keylogger/Windows/logs/2026-12-24__13-00-21.log (1842 bytes, last updated 13:13:06 IST) has no newer entries since earlier commits. It reflects previous VS Code and Chrome activity rather than typing for the home dashboard build. No new keylogger session data was created during this step. Local log files remain untracked and ignored by .gitignore.

---

## [3c6ebbf] - 2026-12-24 14:46:29 IST

- **Progression**: `00b0582` --> `7572f57` --> `3c6ebbf`
- **Old Commit Hash**: `00b0582` (changelog commit: `7572f57`)
- **New Commit Hash**: `3c6ebbf`
- **Timestamp (IST)**: `2026-12-24 14:46:29 IST`
- **Commit Message**: `feat: add Oppora onboarding experience`

### Progression Summary
Added a three-page OnboardingScreen covering Discover Opposite Words, Learn with Examples, and Practice and Improve with gradient icon cards, highlight previews, Skip/Next/Get Started controls, animated pill indicators, and smooth transitions. Added hasCompletedOnboarding to UserProgress (JSON-serialized) and completeOnboarding() to AppState via StorageService. Wired SplashScreen to show OnboardingScreen on first launch and skip directly to AppShell once completed, and registered AppRoutes.onboarding. Added onboarding_screen_test.dart; flutter analyze and flutter test remain pending until Flutter SDK is installed.

### Keylogger Report
Newest local log setup/keylogger/Windows/logs/2026-12-24__13-00-21.log (1842 bytes, last updated 13:13:06 IST) has no newer entries since earlier commits. It reflects previous VS Code and Chrome activity rather than typing for the onboarding screen changes. No new keylogger data was recorded during this prompt. Local log files remain untracked and ignored by .gitignore.

---

## [00b0582] - 2026-12-24 14:40:49 IST

- **Progression**: `c9e502e` --> `5193fea` --> `00b0582`
- **Old Commit Hash**: `c9e502e` (changelog commit: `5193fea`)
- **New Commit Hash**: `00b0582`
- **Timestamp (IST)**: `2026-12-24 14:40:49 IST`
- **Commit Message**: `feat: add Oppora splash screen`

### Progression Summary
Added a responsive branded SplashScreen using Oppora's purple-blue gradient, OpporaBrandMark logo, wordmark, tagline, fade/scale entrance animation, and linear progress bar. Wired SplashScreen as the initial route in app.dart with AppRoutes.splash and smooth fade pushReplacement to AppShell once AppState is ready (650ms minimum). Removed the unused AppShell import from app.dart and added splash_screen_test.dart to verify branding and navigation. Attempted flutter analyze and flutter test; both remain pending because Flutter SDK is still missing from PATH.

### Keylogger Report
Newest local log setup/keylogger/Windows/logs/2026-12-24__13-00-21.log (1842 bytes, last updated 13:13:06 IST) has no newer entries since the previous commit. It reflects earlier VS Code and Chrome activity rather than typing for the splash screen step. No new keylogger session data was logged for these changes. Local log files remain untracked and ignored by .gitignore.

---

## [c9e502e] - 2026-12-24 14:37:33 IST

- **Progression**: `3f6a734` --> `5c37612` --> `c9e502e`
- **Old Commit Hash**: `3f6a734` (changelog commit: `5c37612`)
- **New Commit Hash**: `c9e502e`
- **Timestamp (IST)**: `2026-12-24 14:37:33 IST`
- **Commit Message**: `feat: add Oppora branding and design system`

### Progression Summary
Added Oppora's purple, blue, and white brand palette (AppColors), spacing and responsive helpers (AppSpacing), typography (AppTextStyles), and reusable button styles (AppButtonStyles). Upgraded AppTheme with Material 3 light mode as the default alongside dark mode, rounding, inputs, chips, and navigation bar styling. Created reusable OpporaCard, OpporaAppBar, and OpporaBrandMark widgets, updated the tagline, and wired them across all 10 module screens. Verified flutter analyze command output; Flutter SDK is still missing on PATH so static analysis remains pending.

### Keylogger Report
Newest local log setup/keylogger/Windows/logs/2026-12-24__13-00-21.log (1842 bytes, last updated 13:13:06 IST) has no newer entries since the previous commit. It reflects earlier VS Code and Chrome activity rather than typing for this branding pass. No new keylogger log data was created for these design-system files. Local log files remain untracked and ignored by .gitignore.

---

## [3f6a734] - 2026-12-24 14:32:25 IST

- **Progression**: `0bc95d4` --> `3f6a734`
- **Old Commit Hash**: `0bc95d4`
- **New Commit Hash**: `3f6a734`
- **Timestamp (IST)**: `2026-12-24 14:32:25 IST`
- **Commit Message**: `feat: establish Oppora application architecture`

### Progression Summary
Created IMPLEMENTATION_PLAN.md covering all 10 Oppora modules, offline-first data design, theme, and milestones. Added Source-Code/pubspec.yaml, analysis_options.yaml, assets/data/.gitkeep, and the modular lib/ architecture skeleton. Implemented core constants, routes, Material 3 light/dark themes, models, data source, repository, storage, and AppState. Added reusable AppShell/ModulePlaceholder widgets and 10 stub screens; flutter analyze is pending Flutter SDK installation.

### Keylogger Report
Newest local log setup/keylogger/Windows/logs/2026-12-24__13-00-21.log (1842 bytes, last updated 13:13:06 IST) covers earlier VS Code and Chrome activity. That log captures prompt drafting and paste actions before the Oppora architecture files were generated. No keystrokes were recorded directly for the Dart scaffolding created in this step. The log files remain local and ignored by .gitignore.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
