import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oppora/core/constants/app_routes.dart';
import 'package:oppora/core/theme/app_theme.dart';
import 'package:oppora/data/opposite_data_source.dart';
import 'package:oppora/screens/categories/categories_screen.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/services/opposite_repository.dart';
import 'package:oppora/services/storage_service.dart';

void main() {
  Future<AppState> createStateWithDataset() async {
    final jsonContent = File('assets/data/opposites.json').readAsStringSync();
    final state = AppState(
      repository: OppositeRepository(
        dataSource: LocalOppositeDataSource(
          jsonLoader: (_) async => jsonContent,
        ),
      ),
      storage: InMemoryStorageService(),
    );
    await state.initialize();
    return state;
  }

  testWidgets('All 8 learning categories render with counts and open word lists',
      (tester) async {
    final appState = await createStateWithDataset();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: CategoriesScreen(appState: appState),
        routes: {
          AppRoutes.wordDetail: (_) =>
              const Scaffold(body: Text('Word Detail Page')),
        },
      ),
    );

    const expectedCategories = [
      'Emotions',
      'Size',
      'Nature',
      'Speed',
      'Actions',
      'Qualities',
      'Time',
      'Position',
    ];

    for (final name in expectedCategories) {
      await tester.scrollUntilVisible(find.text(name), 200);
      expect(find.text(name), findsOneWidget);
    }

    // Open Speed category and verify Fast/Slow & Quick/Slow pairs exist.
    await tester.scrollUntilVisible(find.text('Speed'), -200);
    await tester.tap(find.text('Speed'));
    await tester.pumpAndSettle();

    expect(find.text('Fast'), findsOneWidget);
    expect(find.text('Quick'), findsOneWidget);
    expect(find.text('Slow'), findsWidgets);

    await tester.tap(find.text('Fast'));
    await tester.pumpAndSettle();
    expect(find.text('Word Detail Page'), findsOneWidget);
  });

  test('Every category contains at least 8 relevant pairs', () async {
    final appState = await createStateWithDataset();
    expect(appState.categories.length, 8);
    for (final category in appState.categories) {
      final pairs = appState.repository.byCategory(category.id);
      expect(
        pairs.length,
        greaterThanOrEqualTo(8),
        reason: 'Expected >= 8 pairs in ${category.name}',
      );
    }
  });
}
