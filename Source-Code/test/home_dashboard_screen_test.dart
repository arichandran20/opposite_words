import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oppora/core/constants/app_routes.dart';
import 'package:oppora/core/theme/app_theme.dart';
import 'package:oppora/data/opposite_data_source.dart';
import 'package:oppora/screens/home/home_dashboard_screen.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/services/opposite_repository.dart';
import 'package:oppora/services/storage_service.dart';

void main() {
  Future<AppState> readyState() async {
    const sampleJson = '''
    [
      {
        "id": "pair_001",
        "word": "Generous",
        "opposite": "Selfish",
        "categoryId": "emotions",
        "partOfSpeech": "adjective",
        "difficulty": "intermediate",
        "exampleWord": "She was generous with her time.",
        "exampleOpposite": "He made a selfish choice.",
        "usageTip": "Use generous for willingness to give."
      }
    ]
    ''';
    final state = AppState(
      repository: OppositeRepository(
        dataSource: LocalOppositeDataSource(
          jsonLoader: (_) async => sampleJson,
        ),
      ),
      storage: InMemoryStorageService(),
    );
    await state.initialize();
    return state;
  }

  testWidgets('Home dashboard displays core sections and navigates cleanly',
      (tester) async {
    final appState = await readyState();
    int? selectedTab;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: HomeDashboardScreen(
          appState: appState,
          onSelectTab: (index) => selectedTab = index,
        ),
        routes: {
          AppRoutes.search: (_) => const Scaffold(body: Text('Search Route')),
          AppRoutes.wordDetail: (_) =>
              const Scaffold(body: Text('Word Detail Route')),
          AppRoutes.categories: (_) =>
              const Scaffold(body: Text('Categories Route')),
          AppRoutes.quiz: (_) => const Scaffold(body: Text('Quiz Route')),
        },
      ),
    );

    expect(find.text('Welcome back, Learner'), findsOneWidget);
    expect(find.text('DAILY WORD'), findsOneWidget);
    expect(find.text('Generous'), findsOneWidget);
    expect(find.text('Selfish'), findsOneWidget);
    expect(find.text('Learning Categories'), findsOneWidget);

    await tester.tap(find.byTooltip('Save daily word'));
    await tester.pump();
    expect(appState.progress.savedIds.contains('pair_001'), isTrue);

    await tester.tap(find.text('Search opposite words...'));
    await tester.pumpAndSettle();
    expect(find.text('Search Route'), findsOneWidget);

    Navigator.of(tester.element(find.text('Search Route'))).pop();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Start Quiz'), 250);
    await tester.tap(find.text('Start Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Quiz Route'), findsOneWidget);

    Navigator.of(tester.element(find.text('Quiz Route'))).pop();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Saved Words'), 250);
    await tester.tap(find.text('Saved Words'));
    expect(selectedTab, 3);
  });
}
