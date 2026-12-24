import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oppora/core/theme/app_theme.dart';
import 'package:oppora/data/opposite_data_source.dart';
import 'package:oppora/screens/onboarding/onboarding_screen.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/services/opposite_repository.dart';
import 'package:oppora/services/storage_service.dart';

void main() {
  AppState buildAppState() {
    return AppState(
      repository: OppositeRepository(dataSource: LocalOppositeDataSource()),
      storage: InMemoryStorageService(),
    );
  }

  testWidgets('Next steps through all 3 screens and Get Started saves state',
      (tester) async {
    final appState = buildAppState();
    await appState.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: OnboardingScreen(
          appState: appState,
          onCompleteDestinationBuilder: (_) => const Scaffold(
            body: Center(child: Text('Home Reached')),
          ),
        ),
      ),
    );

    expect(find.text('Discover Opposite Words'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Learn with Examples'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Practice and Improve'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(appState.progress.hasCompletedOnboarding, isTrue);
    expect(find.text('Home Reached'), findsOneWidget);
  });

  testWidgets('Skip completes onboarding and navigates to home',
      (tester) async {
    final appState = buildAppState();
    await appState.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: OnboardingScreen(
          appState: appState,
          onCompleteDestinationBuilder: (_) => const Scaffold(
            body: Center(child: Text('Home Reached')),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(appState.progress.hasCompletedOnboarding, isTrue);
    expect(find.text('Home Reached'), findsOneWidget);
  });
}
