import 'package:flutter/material.dart';
import 'package:oppora/core/constants/app_constants.dart';
import 'package:oppora/core/constants/app_routes.dart';
import 'package:oppora/core/theme/app_theme.dart';
import 'package:oppora/data/opposite_data_source.dart';
import 'package:oppora/screens/categories/categories_screen.dart';
import 'package:oppora/screens/onboarding/onboarding_screen.dart';
import 'package:oppora/screens/quiz/quiz_screen.dart';
import 'package:oppora/screens/quiz_results/quiz_results_screen.dart';
import 'package:oppora/screens/search/word_search_screen.dart';
import 'package:oppora/screens/splash/splash_screen.dart';
import 'package:oppora/screens/word_detail/word_detail_screen.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/services/opposite_repository.dart';
import 'package:oppora/services/storage_service.dart';

/// Root widget for Oppora.
class OpporaApp extends StatefulWidget {
  const OpporaApp({super.key});

  @override
  State<OpporaApp> createState() => _OpporaAppState();
}

class _OpporaAppState extends State<OpporaApp> {
  late final AppState _appState;

  @override
  void initState() {
    super.initState();
    final dataSource = LocalOppositeDataSource();
    final repository = OppositeRepository(dataSource: dataSource);
    final storage = SharedPreferencesStorageService();
    _appState = AppState(repository: repository, storage: storage);
    _appState.initialize();
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _appState,
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _appState.progress.themeMode,
          home: SplashScreen(appState: _appState),
          routes: {
            AppRoutes.splash: (_) => SplashScreen(appState: _appState),
            AppRoutes.onboarding: (_) =>
                OnboardingScreen(appState: _appState),
            AppRoutes.search: (_) => WordSearchScreen(appState: _appState),
            AppRoutes.categories: (_) => CategoriesScreen(appState: _appState),
            AppRoutes.wordDetail: (_) => WordDetailScreen(appState: _appState),
            AppRoutes.quiz: (_) => QuizScreen(appState: _appState),
            AppRoutes.quizResults: (_) =>
                QuizResultsScreen(appState: _appState),
          },
        );
      },
    );
  }
}
