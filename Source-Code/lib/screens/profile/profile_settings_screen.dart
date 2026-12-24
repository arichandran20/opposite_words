import 'package:flutter/material.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/module_placeholder.dart';

/// Module 10: User profile and settings.
class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: const ModulePlaceholder(
        title: 'Profile & Settings',
        description:
            'Mastery progress, streak, daily goal, theme toggle, and reset option.',
        icon: Icons.person_outline,
      ),
    );
  }
}
