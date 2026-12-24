import 'package:flutter/material.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/module_placeholder.dart';
import 'package:oppora/widgets/oppora_app_bar.dart';

/// Module 7: Multiple-choice quizzes.
class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: OpporaAppBar(title: 'Multiple-Choice Quiz'),
      body: ModulePlaceholder(
        title: 'Multiple-Choice Quiz',
        description:
            'Interactive opposite-word questions with feedback and explanations.',
        icon: Icons.check_circle_outline,
      ),
    );
  }
}
