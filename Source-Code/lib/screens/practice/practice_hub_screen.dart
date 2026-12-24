import 'package:flutter/material.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/module_placeholder.dart';
import 'package:oppora/widgets/oppora_app_bar.dart';

/// Module 6: Practice activities hub.
class PracticeHubScreen extends StatelessWidget {
  const PracticeHubScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: OpporaAppBar(
        title: 'Practice',
        automaticallyImplyLeading: false,
      ),
      body: ModulePlaceholder(
        title: 'Practice Activities',
        description:
            'Choose quizzes, pair matching, fill-in-the-blank, or timed drills.',
        icon: Icons.quiz_outlined,
      ),
    );
  }
}
