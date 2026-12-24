import 'package:flutter/material.dart';
import 'package:oppora/core/theme/app_button_styles.dart';
import 'package:oppora/core/theme/app_colors.dart';
import 'package:oppora/core/theme/app_spacing.dart';
import 'package:oppora/core/theme/app_text_styles.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/app_shell.dart';
import 'package:oppora/widgets/oppora_card.dart';

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.highlightLabel,
    required this.highlightDetail,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;
  final String highlightLabel;
  final String highlightDetail;
}

/// Three-step onboarding flow introducing Oppora to first-time learners.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.appState,
    this.onCompleteDestinationBuilder,
  });

  final AppState appState;

  /// Optional destination override for tests.
  final WidgetBuilder? onCompleteDestinationBuilder;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const List<_OnboardingPageData> _pages = [
    _OnboardingPageData(
      title: 'Discover Opposite Words',
      description:
          'Browse a curated dictionary and search instantly to pair everyday words with their exact opposites across clear categories.',
      icon: Icons.compare_arrows_rounded,
      accentColor: AppColors.primaryPurple,
      highlightLabel: 'Bright  ↔  Dim',
      highlightDetail: 'Grouped by topic & difficulty',
    ),
    _OnboardingPageData(
      title: 'Learn with Examples',
      description:
          'See how each word and its opposite work inside real sentences, paired with concise usage tips to build lasting understanding.',
      icon: Icons.menu_book_rounded,
      accentColor: Color(0xFF4F46E5),
      highlightLabel: '"The day was calm, not chaotic."',
      highlightDetail: 'Context makes meaning stick',
    ),
    _OnboardingPageData(
      title: 'Practice and Improve',
      description:
          'Test yourself with multiple-choice quizzes, track your scores and streaks, and revisit saved words whenever you need a refresher.',
      icon: Icons.emoji_events_rounded,
      accentColor: AppColors.primaryPurpleDark,
      highlightLabel: 'Quizzes · Scores · Saved Words',
      highlightDetail: 'Build confidence every day',
    ),
  ];

  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isFinishing = false;

  bool get _isLastPage => _currentPage == _pages.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToNextPage() {
    if (_isLastPage) {
      _finishOnboarding();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeInOutCubic,
    );
  }

  Future<void> _finishOnboarding() async {
    if (_isFinishing) {
      return;
    }
    _isFinishing = true;

    await widget.appState.completeOnboarding();
    if (!mounted) {
      return;
    }

    final builder = widget.onCompleteDestinationBuilder ??
        (_) => AppShell(appState: widget.appState);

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
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.horizontalPadding(context),
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Step ${_currentPage + 1} of ${_pages.length}',
                        style: textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (!_isLastPage)
                        TextButton(
                          style: AppButtonStyles.text(),
                          onPressed: _finishOnboarding,
                          child: const Text('Skip'),
                        )
                      else
                        const SizedBox(height: 40),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _pages.length,
                    onPageChanged: (index) {
                      setState(() => _currentPage = index);
                    },
                    itemBuilder: (context, index) {
                      return _OnboardingPageView(data: _pages[index]);
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.horizontalPadding(context),
                    AppSpacing.md,
                    AppSpacing.horizontalPadding(context),
                    AppSpacing.xxl,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _PageIndicatorRow(
                        count: _pages.length,
                        currentIndex: _currentPage,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: AppButtonStyles.primary(
                            backgroundColor: _isLastPage
                                ? AppColors.primaryPurple
                                : AppColors.accentBlue,
                          ),
                          onPressed: _goToNextPage,
                          child: Text(_isLastPage ? 'Get Started' : 'Next'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageView extends StatelessWidget {
  const _OnboardingPageView({required this.data});

  final _OnboardingPageData data;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final horizontal = AppSpacing.horizontalPadding(context);

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: horizontal,
        vertical: AppSpacing.lg,
      ),
      child: Column(
        children: [
          OpporaCard(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [data.accentColor, AppColors.accentBlue],
            ),
            borderRadius: AppSpacing.borderRadiusXl,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xxl,
              vertical: AppSpacing.xxxl,
            ),
            child: Column(
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: const Color(0x28FFFFFF),
                    borderRadius: AppSpacing.borderRadiusXl,
                    border: Border.all(
                      color: const Color(0x44FFFFFF),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    data.icon,
                    size: 50,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x24FFFFFF),
                    borderRadius: AppSpacing.borderRadiusMd,
                  ),
                  child: Text(
                    data.highlightLabel,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.cardTitle.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  data.highlightDetail,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption.copyWith(
                    color: const Color(0xE0FFFFFF),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Text(
              data.description,
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PageIndicatorRow extends StatelessWidget {
  const _PageIndicatorRow({
    required this.count,
    required this.currentIndex,
  });

  final int count;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          width: isActive ? 28 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primaryPurple
                : AppColors.borderLight,
            borderRadius: AppSpacing.borderRadiusXl,
          ),
        );
      }),
    );
  }
}
