import 'package:flutter/material.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/module_placeholder.dart';
import 'package:oppora/widgets/oppora_app_bar.dart';

/// Module 10: User profile and settings.
class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: OpporaAppBar(
        title: 'Profile & Settings',
        automaticallyImplyLeading: false,
      ),
      body: ModulePlaceholder(
        title: 'Profile & Settings',
        description:
            'Mastery progress, streak, daily goal, theme toggle, and reset option.',
        icon: Icons.person_outline,
      ),
    );
  }
}
