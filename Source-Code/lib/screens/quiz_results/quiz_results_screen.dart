import 'package:flutter/material.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/module_placeholder.dart';
import 'package:oppora/widgets/oppora_app_bar.dart';

/// Module 8: Quiz results.
class QuizResultsScreen extends StatelessWidget {
  const QuizResultsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: OpporaAppBar(title: 'Quiz Results'),
      body: ModulePlaceholder(
        title: 'Quiz Results',
        description:
            'Score summary, missed words review, and quick retry actions.',
        icon: Icons.emoji_events_outlined,
      ),
    );
  }
}
