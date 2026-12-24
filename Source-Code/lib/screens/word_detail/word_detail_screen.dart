import 'package:flutter/material.dart';
import 'package:oppora/core/constants/app_routes.dart';
import 'package:oppora/core/theme/app_button_styles.dart';
import 'package:oppora/core/theme/app_colors.dart';
import 'package:oppora/core/theme/app_spacing.dart';
import 'package:oppora/core/theme/app_text_styles.dart';
import 'package:oppora/models/opposite_pair.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/services/pronunciation_service.dart';
import 'package:oppora/widgets/oppora_app_bar.dart';
import 'package:oppora/widgets/oppora_card.dart';
import 'package:oppora/widgets/opposite_pair_card.dart';

/// Module 4: Beginner-friendly detail screen for an opposite-word pair.
class WordDetailScreen extends StatelessWidget {
  const WordDetailScreen({
    super.key,
    required this.appState,
    this.pair,
    this.pronunciationService = const PronunciationService(),
  });

  final AppState appState;

  /// Optional pair passed directly (useful for tests or embedded usage).
  final OppositePair? pair;
  final PronunciationService pronunciationService;

  void _showPronunciation(BuildContext context, String word, String phonetic) {
    final message = pronunciationService.formatGuide(word, phonetic);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Row(
            children: [
              const Icon(
                Icons.volume_up_rounded,
                color: AppColors.white,
                size: 18,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      );
  }

  void _openRelated(BuildContext context, OppositePair relatedPair) {
    Navigator.of(context).pushNamed(
      AppRoutes.wordDetail,
      arguments: relatedPair,
    );
  }

  @override
  Widget build(BuildContext context) {
    final routeArg = ModalRoute.of(context)?.settings.arguments;
    final resolvedPair = pair ??
        (routeArg is OppositePair
            ? routeArg
            : (appState.pairs.isNotEmpty ? appState.pairs.first : null));

    if (resolvedPair == null) {
      return Scaffold(
        appBar: const OpporaAppBar(title: 'Word Details'),
        body: Center(
          child: Padding(
            padding: AppSpacing.screenPadding(context),
            child: const OpporaCard(
              child: Text('No opposite word pair was selected.'),
            ),
          ),
        ),
      );
    }

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final isSaved = appState.progress.savedIds.contains(resolvedPair.id);
        final isStudied =
            appState.progress.studiedIds.contains(resolvedPair.id);
        final categoryLabel =
            appState.repository.categoryNameById(resolvedPair.categoryId);
        final related = appState.repository.relatedPairs(resolvedPair);
        final hasSynonyms = resolvedPair.wordSynonyms.isNotEmpty ||
            resolvedPair.oppositeSynonyms.isNotEmpty;

        return Scaffold(
          appBar: OpporaAppBar(
            title: 'Word Details',
            subtitle: categoryLabel,
            actions: [
              IconButton(
                tooltip: isSaved
                    ? 'Remove from favourites'
                    : 'Add to favourites',
                onPressed: () => appState.toggleSaved(resolvedPair.id),
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: isSaved ? AppColors.primaryPurple : null,
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
                child: ListView(
                  padding: AppSpacing.screenPadding(context),
                  children: [
                    _HeroPairCard(
                      pair: resolvedPair,
                      categoryLabel: categoryLabel,
                      onPronounceWord: () => _showPronunciation(
                        context,
                        resolvedPair.word,
                        resolvedPair.wordPronunciation,
                      ),
                      onPronounceOpposite: () => _showPronunciation(
                        context,
                        resolvedPair.opposite,
                        resolvedPair.oppositePronunciation,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _WordMeaningExampleCard(
                      label: 'ORIGINAL WORD',
                      word: resolvedPair.word,
                      phonetic: resolvedPair.wordPronunciation,
                      meaning: resolvedPair.wordMeaning,
                      example: resolvedPair.exampleWord,
                      accentColor: AppColors.primaryPurple,
                      softTint: AppColors.primaryPurpleLight,
                      onPronounce: () => _showPronunciation(
                        context,
                        resolvedPair.word,
                        resolvedPair.wordPronunciation,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _WordMeaningExampleCard(
                      label: 'OPPOSITE WORD',
                      word: resolvedPair.opposite,
                      phonetic: resolvedPair.oppositePronunciation,
                      meaning: resolvedPair.oppositeMeaning,
                      example: resolvedPair.exampleOpposite,
                      accentColor: AppColors.accentBlue,
                      softTint: AppColors.accentBlueLight,
                      onPronounce: () => _showPronunciation(
                        context,
                        resolvedPair.opposite,
                        resolvedPair.oppositePronunciation,
                      ),
                    ),
                    if (hasSynonyms) ...[
                      const SizedBox(height: AppSpacing.lg),
                      _SynonymsCard(pair: resolvedPair),
                    ],
                    if (resolvedPair.usageTip.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      _UsageTipCard(tip: resolvedPair.usageTip),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    _ActionButtonsRow(
                      isSaved: isSaved,
                      isStudied: isStudied,
                      onToggleSave: () => appState.toggleSaved(resolvedPair.id),
                      onToggleStudied: () =>
                          appState.toggleStudied(resolvedPair.id),
                    ),
                    if (related.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxl),
                      Text(
                        'Related Opposite Words',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ...related.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: OppositePairCard(
                            pair: item,
                            categoryLabel: appState.repository
                                .categoryNameById(item.categoryId),
                            isSaved:
                                appState.progress.savedIds.contains(item.id),
                            onToggleSave: () => appState.toggleSaved(item.id),
                            onTap: () => _openRelated(context, item),
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HeroPairCard extends StatelessWidget {
  const _HeroPairCard({
    required this.pair,
    required this.categoryLabel,
    required this.onPronounceWord,
    required this.onPronounceOpposite,
  });

  final OppositePair pair;
  final String categoryLabel;
  final VoidCallback onPronounceWord;
  final VoidCallback onPronounceOpposite;

  @override
  Widget build(BuildContext context) {
    return OpporaCard(
      gradient: AppColors.brandGradient,
      borderRadius: AppSpacing.borderRadiusXl,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              _HeroBadge(label: categoryLabel),
              _HeroBadge(label: pair.partOfSpeech),
              _HeroBadge(label: pair.difficulty.label),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: _HeroWordColumn(
                  caption: 'WORD',
                  word: pair.word,
                  phonetic: pair.wordPronunciation,
                  onPronounce: onPronounceWord,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: Color(0x2EFFFFFF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.compare_arrows_rounded,
                    color: AppColors.white,
                    size: 22,
                  ),
                ),
              ),
              Expanded(
                child: _HeroWordColumn(
                  caption: 'OPPOSITE',
                  word: pair.opposite,
                  phonetic: pair.oppositePronunciation,
                  onPronounce: onPronounceOpposite,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroWordColumn extends StatelessWidget {
  const _HeroWordColumn({
    required this.caption,
    required this.word,
    required this.phonetic,
    required this.onPronounce,
  });

  final String caption;
  final String word;
  final String phonetic;
  final VoidCallback onPronounce;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          caption,
          style: AppTextStyles.badge.copyWith(
            color: const Color(0xCCFFFFFF),
            fontSize: 10,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            word,
            textAlign: TextAlign.center,
            style: AppTextStyles.displayWord.copyWith(
              color: AppColors.white,
              fontSize: 28,
            ),
          ),
        ),
        if (phonetic.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            phonetic,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(
              color: const Color(0xE0FFFFFF),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xs),
        IconButton.filledTonal(
          tooltip: 'Pronounce $word',
          style: IconButton.styleFrom(
            backgroundColor: const Color(0x28FFFFFF),
            foregroundColor: AppColors.white,
            minimumSize: const Size(38, 38),
          ),
          onPressed: onPronounce,
          icon: const Icon(Icons.volume_up_rounded, size: 18),
        ),
      ],
    );
  }
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: const Color(0x29FFFFFF),
        borderRadius: AppSpacing.borderRadiusSm,
      ),
      child: Text(
        label,
        style: AppTextStyles.badge.copyWith(
          color: AppColors.white,
          fontSize: 11,
        ),
      ),
    );
  }
}

class _WordMeaningExampleCard extends StatelessWidget {
  const _WordMeaningExampleCard({
    required this.label,
    required this.word,
    required this.phonetic,
    required this.meaning,
    required this.example,
    required this.accentColor,
    required this.softTint,
    required this.onPronounce,
  });

  final String label;
  final String word;
  final String phonetic;
  final String meaning;
  final String example;
  final Color accentColor;
  final Color softTint;
  final VoidCallback onPronounce;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return OpporaCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: softTint,
                  borderRadius: AppSpacing.borderRadiusSm,
                ),
                child: Text(
                  label,
                  style: AppTextStyles.badge.copyWith(
                    color: accentColor,
                    fontSize: 10,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Listen to $word',
                visualDensity: VisualDensity.compact,
                onPressed: onPronounce,
                icon: Icon(Icons.volume_up_outlined, color: accentColor),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              Text(
                word,
                style: AppTextStyles.headline.copyWith(color: accentColor),
              ),
              if (phonetic.isNotEmpty)
                Text(
                  phonetic,
                  style: textTheme.bodySmall,
                ),
            ],
          ),
          if (meaning.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Meaning',
              style: textTheme.labelMedium?.copyWith(color: accentColor),
            ),
            const SizedBox(height: 2),
            Text(meaning, style: textTheme.bodyLarge),
          ],
          if (example.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: softTint,
                borderRadius: AppSpacing.borderRadiusMd,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Example Sentence',
                    style: AppTextStyles.badge.copyWith(
                      color: accentColor,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _HighlightedSentence(
                    sentence: example,
                    targetWord: word,
                    highlightColor: accentColor,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HighlightedSentence extends StatelessWidget {
  const _HighlightedSentence({
    required this.sentence,
    required this.targetWord,
    required this.highlightColor,
  });

  final String sentence;
  final String targetWord;
  final Color highlightColor;

  @override
  Widget build(BuildContext context) {
    final lowerSentence = sentence.toLowerCase();
    final lowerTarget = targetWord.toLowerCase();
    final index = lowerSentence.indexOf(lowerTarget);

    final baseStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurface,
        );

    if (index < 0 || targetWord.isEmpty) {
      return Text('"$sentence"', style: baseStyle);
    }

    final before = sentence.substring(0, index);
    final match = sentence.substring(index, index + targetWord.length);
    final after = sentence.substring(index + targetWord.length);

    return RichText(
      text: TextSpan(
        style: baseStyle,
        children: [
          TextSpan(text: '"$before'),
          TextSpan(
            text: match,
            style: baseStyle?.copyWith(
              fontWeight: FontWeight.w800,
              color: highlightColor,
            ),
          ),
          TextSpan(text: '$after"'),
        ],
      ),
    );
  }
}

class _SynonymsCard extends StatelessWidget {
  const _SynonymsCard({required this.pair});

  final OppositePair pair;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return OpporaCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Synonyms', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          if (pair.wordSynonyms.isNotEmpty) ...[
            Text(
              'Similar to ${pair.word}',
              style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: pair.wordSynonyms
                  .map(
                    (syn) => _SynonymChip(
                      label: syn,
                      background: AppColors.primaryPurpleLight,
                      foreground: AppColors.primaryPurpleDark,
                    ),
                  )
                  .toList(),
            ),
          ],
          if (pair.wordSynonyms.isNotEmpty &&
              pair.oppositeSynonyms.isNotEmpty)
            const SizedBox(height: AppSpacing.md),
          if (pair.oppositeSynonyms.isNotEmpty) ...[
            Text(
              'Similar to ${pair.opposite}',
              style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: pair.oppositeSynonyms
                  .map(
                    (syn) => _SynonymChip(
                      label: syn,
                      background: AppColors.accentBlueLight,
                      foreground: AppColors.accentBlueDark,
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _SynonymChip extends StatelessWidget {
  const _SynonymChip({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppSpacing.borderRadiusSm,
      ),
      child: Text(
        label,
        style: AppTextStyles.badge.copyWith(color: foreground),
      ),
    );
  }
}

class _UsageTipCard extends StatelessWidget {
  const _UsageTipCard({required this.tip});

  final String tip;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return OpporaCard(
      backgroundColor: AppColors.surfaceTint,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.primaryPurpleLight,
              borderRadius: AppSpacing.borderRadiusSm,
            ),
            child: const Icon(
              Icons.tips_and_updates_rounded,
              color: AppColors.primaryPurple,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Quick Usage Tip', style: textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(tip, style: textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButtonsRow extends StatelessWidget {
  const _ActionButtonsRow({
    required this.isSaved,
    required this.isStudied,
    required this.onToggleSave,
    required this.onToggleStudied,
  });

  final bool isSaved;
  final bool isStudied;
  final VoidCallback onToggleSave;
  final VoidCallback onToggleStudied;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            style: AppButtonStyles.primary(),
            onPressed: onToggleSave,
            icon: Icon(
              isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              size: 20,
            ),
            label: Text(isSaved ? 'Saved' : 'Add to Favourites'),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: OutlinedButton.icon(
            style: AppButtonStyles.outlined(),
            onPressed: onToggleStudied,
            icon: Icon(
              isStudied
                  ? Icons.check_circle_rounded
                  : Icons.check_circle_outline_rounded,
              size: 20,
            ),
            label: Text(isStudied ? 'Studied' : 'Mark Studied'),
          ),
        ),
      ],
    );
  }
}
