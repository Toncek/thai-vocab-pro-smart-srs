import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thajcina/ui/theme/app_theme.dart';

class ClusterDrillCard {
  final String id;
  final String thaiWord;
  final String clusterLetters;
  final bool isTrueCluster;
  final String romanization;
  final String ipaPhoneme;

  const ClusterDrillCard({
    required this.id,
    required this.thaiWord,
    required this.clusterLetters,
    required this.isTrueCluster,
    required this.romanization,
    required this.ipaPhoneme,
  });
}

class ConsonantClusterDrillWidget extends StatefulWidget {
  final List<ClusterDrillCard> cards;
  final Function(bool isCorrect, ClusterDrillCard card) onAnswerSubmitted;

  const ConsonantClusterDrillWidget({
    super.key,
    required this.cards,
    required this.onAnswerSubmitted,
  });

  @override
  State<ConsonantClusterDrillWidget> createState() =>
      _ConsonantClusterDrillWidgetState();
}

class _ConsonantClusterDrillWidgetState
    extends State<ConsonantClusterDrillWidget> {
  int _currentIndex = 0;
  bool _hasAnswered = false;
  bool? _wasCorrect;

  void _submitAnswer(bool selectedTrueCluster) {
    if (_hasAnswered) return;

    final currentCard = widget.cards[_currentIndex];
    final isCorrect = selectedTrueCluster == currentCard.isTrueCluster;

    setState(() {
      _hasAnswered = true;
      _wasCorrect = isCorrect;
    });

    widget.onAnswerSubmitted(isCorrect, currentCard);
  }

  void _nextCard() {
    if (_currentIndex < widget.cards.length - 1) {
      setState(() {
        _currentIndex++;
        _hasAnswered = false;
        _wasCorrect = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cards.isEmpty) {
      return Center(
        child: Text(
          'No cards available.',
          style: context.textTheme.bodyLarge?.copyWith(
            color: context.themeTextPrimary,
          ),
        ),
      );
    }

    final currentCard = widget.cards[_currentIndex];
    final themePrimary = context.themePrimary;
    final themeSurface = context.themeSurface;
    final themeTextPrimary = context.themeTextPrimary;
    final themeTextSecondary = context.themeTextSecondary;
    final themeBackground = context.themeBackground;
    final statusColors = context.statusColors;

    return Container(
      color: themeBackground,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            color: themeSurface,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                children: [
                  Text(
                    currentCard.thaiWord,
                    style: GoogleFonts.sarabun(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: themePrimary,
                      height: 1.6,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Cluster: ${currentCard.clusterLetters}',
                    style: context.textTheme.titleLarge?.copyWith(
                      color: themeTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '[${currentCard.ipaPhoneme}]',
                    style: context.textTheme.bodyLarge?.copyWith(
                      color: themeTextSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          if (!_hasAnswered) ...[
            ElevatedButton(
              onPressed: () => _submitAnswer(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: themePrimary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('True Cluster (ควบแท้)'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _submitAnswer(false),
              style: ElevatedButton.styleFrom(
                backgroundColor: statusColors.reviewDue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('False Cluster (ควบไม่แท้)'),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _wasCorrect == true
                    ? statusColors.learned.withValues(alpha: 0.1)
                    : statusColors.reviewDue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _wasCorrect == true
                      ? statusColors.learned
                      : statusColors.reviewDue,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    _wasCorrect == true ? 'Correct!' : 'Incorrect',
                    style: context.textTheme.headlineMedium?.copyWith(
                      color: _wasCorrect == true
                          ? statusColors.learned
                          : statusColors.reviewDue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentCard.isTrueCluster
                        ? 'True Cluster: Both consonants are pronounced together.'
                        : 'False Cluster: The pronunciation changes or the second consonant is silent.',
                    style: context.textTheme.bodyLarge?.copyWith(
                      color: themeTextPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (_currentIndex < widget.cards.length - 1)
              ElevatedButton(
                onPressed: _nextCard,
                style: ElevatedButton.styleFrom(
                  backgroundColor: themePrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Next'),
              )
            else
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: statusColors.hidden,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Finish'),
              ),
          ],
        ],
      ),
    );
  }
}
