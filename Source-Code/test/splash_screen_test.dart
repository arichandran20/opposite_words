import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oppora/core/constants/app_constants.dart';
import 'package:oppora/core/theme/app_theme.dart';
import 'package:oppora/data/opposite_data_source.dart';
import 'package:oppora/screens/splash/splash_screen.dart';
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

  testWidgets('SplashScreen displays branding and navigates once ready',
      (tester) async {
    final appState = buildAppState();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: SplashScreen(
          appState: appState,
          minimumDuration: const Duration(milliseconds: 200),
          destinationBuilder: (_) => const Scaffold(
            body: Center(child: Text('Destination Home')),
          ),
        ),
      ),
    );

    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text(AppConstants.appTagline), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    await appState.initialize();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    expect(find.text('Destination Home'), findsOneWidget);
    expect(find.text('Preparing your learning space...'), findsNothing);
  });
}
