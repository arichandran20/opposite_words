import 'package:flutter/material.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/module_placeholder.dart';

/// Module 8: Quiz results.
class QuizResultsScreen extends StatelessWidget {
  const QuizResultsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz Results')),
      body: const ModulePlaceholder(
        title: 'Quiz Results',
        description:
            'Score summary, missed words review, and quick retry actions.',
        icon: Icons.emoji_events_outlined,
      ),
    );
  }
}
