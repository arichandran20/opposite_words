import 'dart:async';

import 'package:flutter/material.dart';
import 'package:oppora/core/constants/app_constants.dart';
import 'package:oppora/core/theme/app_colors.dart';
import 'package:oppora/core/theme/app_spacing.dart';
import 'package:oppora/core/theme/app_text_styles.dart';
import 'package:oppora/screens/onboarding/onboarding_screen.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/app_shell.dart';
import 'package:oppora/widgets/oppora_app_bar.dart';

/// Branded splash screen shown briefly while Oppora initializes local data.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.appState,
    this.minimumDuration = const Duration(milliseconds: 650),
    this.destinationBuilder,
  });

  final AppState appState;

  /// Short minimum display duration to prevent a jarring flash on fast devices.
  final Duration minimumDuration;

  /// Optional destination override for onboarding wiring or widget tests.
  final WidgetBuilder? destinationBuilder;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  Timer? _minDelayTimer;
  bool _minDelayElapsed = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    _scaleAnimation = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );
    _controller.forward();

    widget.appState.addListener(_onAppStateChanged);
    _minDelayTimer = Timer(widget.minimumDuration, () {
      _minDelayElapsed = true;
      _tryNavigate();
    });

    if (widget.appState.isReady && widget.minimumDuration == Duration.zero) {
      _minDelayElapsed = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _tryNavigate());
    }
  }

  @override
  void dispose() {
    _minDelayTimer?.cancel();
    widget.appState.removeListener(_onAppStateChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onAppStateChanged() {
    _tryNavigate();
  }

  void _tryNavigate() {
    if (_hasNavigated || !mounted || !_minDelayElapsed) {
      return;
    }
    if (!widget.appState.isReady) {
      return;
    }

    _hasNavigated = true;
    final builder = widget.destinationBuilder ??
        (_) => widget.appState.progress.hasCompletedOnboarding
            ? AppShell(appState: widget.appState)
            : OnboardingScreen(appState: widget.appState);

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (context, _, __) => builder(context),
        transitionsBuilder: (context, animation, _, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final logoSize = (screenSize.shortestSide * 0.22).clamp(72.0, 96.0);

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: AppColors.brandGradient,
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: AppSpacing.screenPadding(context),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ScaleTransition(
                        scale: _scaleAnimation,
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: const Color(0x22FFFFFF),
                            borderRadius: BorderRadius.circular(logoSize * 0.36),
                            border: Border.all(
                              color: const Color(0x44FFFFFF),
                              width: 1.5,
                            ),
                          ),
                          child: OpporaBrandMark(size: logoSize),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        AppConstants.appName,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.displayWord.copyWith(
                          color: AppColors.white,
                          fontSize: screenSize.width < 360 ? 30 : 36,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        AppConstants.appTagline,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body.copyWith(
                          color: const Color(0xE6FFFFFF),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxxl),
                      const SizedBox(
                        width: 160,
                        child: ClipRRect(
                          borderRadius: AppSpacing.borderRadiusXl,
                          child: LinearProgressIndicator(
                            minHeight: 5,
                            backgroundColor: Color(0x3DFFFFFF),
                            valueColor:
                                AlwaysStoppedAnimation<Color>(AppColors.white),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Preparing your learning space...',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.caption.copyWith(
                          color: const Color(0xCCFFFFFF),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
