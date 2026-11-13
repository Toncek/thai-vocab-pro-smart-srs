import 'package:flutter/material.dart';
import 'package:thajcina/ui/theme/app_theme.dart';

class TonePairQuestion {
  final String id;
  final String promptWord;
  final String toneA;
  final String wordA;
  final String toneB;
  final String wordB;
  final int correctWordIndex; // 0 for A, 1 for B

  const TonePairQuestion({
    required this.id,
    required this.promptWord,
    required this.toneA,
    required this.wordA,
    required this.toneB,
    required this.wordB,
    required this.correctWordIndex,
  });
}

class ToneDiscriminationGameWidget extends StatefulWidget {
  final List<TonePairQuestion> questions;
  final void Function(int score, int total) onGameComplete;

  const ToneDiscriminationGameWidget({
    super.key,
    required this.questions,
    required this.onGameComplete,
  });

  @override
  State<ToneDiscriminationGameWidget> createState() =>
      _ToneDiscriminationGameWidgetState();
}

class _ToneDiscriminationGameWidgetState
    extends State<ToneDiscriminationGameWidget> {
  int _currentIndex = 0;
  int _score = 0;
  bool _answered = false;
  bool _isCorrect = false;

  void _handleSelection(int index) {
    if (_answered) return;

    final question = widget.questions[_currentIndex];
    final correct = index == question.correctWordIndex;

    setState(() {
      _answered = true;
      _isCorrect = correct;
      if (correct) {
        _score++;
      }
    });
  }

  void _nextQuestion() {
    if (_currentIndex < widget.questions.length - 1) {
      setState(() {
        _currentIndex++;
        _answered = false;
      });
    } else {
      widget.onGameComplete(_score, widget.questions.length);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.questions.isEmpty) {
      return const Center(child: Text('No questions available.'));
    }

    final question = widget.questions[_currentIndex];

    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Question ${_currentIndex + 1} of ${widget.questions.length}',
                style: context.textTheme.titleMedium,
              ),
              Text(
                'Score: $_score',
                style: context.textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            question.promptWord,
            textAlign: TextAlign.center,
            style: context.textTheme.displayMedium,
          ),
          const SizedBox(height: 48),
          Row(
            children: [
              Expanded(
                child: _OptionButton(
                  word: question.wordA,
                  tone: question.toneA,
                  isSelected: _answered && question.correctWordIndex == 0,
                  isWrongSelected: _answered &&
                      !_isCorrect &&
                      question.correctWordIndex != 0,
                  onTap: () => _handleSelection(0),
                  disabled: _answered,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _OptionButton(
                  word: question.wordB,
                  tone: question.toneB,
                  isSelected: _answered && question.correctWordIndex == 1,
                  isWrongSelected: _answered &&
                      !_isCorrect &&
                      question.correctWordIndex != 1,
                  onTap: () => _handleSelection(1),
                  disabled: _answered,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          if (_answered) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _isCorrect
                    ? context.statusColors.learned.withValues(alpha: 0.1)
                    : context.statusColors.reviewDue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _isCorrect ? Icons.check_circle : Icons.error,
                        color: _isCorrect
                            ? context.statusColors.learned
                            : context.statusColors.reviewDue,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _isCorrect ? 'Correct!' : 'Incorrect!',
                        style: context.textTheme.titleLarge?.copyWith(
                          color: _isCorrect
                              ? context.statusColors.learned
                              : context.statusColors.reviewDue,
                        ),
                      ),
                    ],
                  ),
                  if (!_isCorrect) ...[
                    const SizedBox(height: 8),
                    Text(
                      'The correct answer is ${question.correctWordIndex == 0 ? question.wordA : question.wordB}',
                      style: context.textTheme.bodyMedium,
                    ),
                  ]
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _nextQuestion,
              child: Text(
                _currentIndex < widget.questions.length - 1
                    ? 'Next Question'
                    : 'Finish Game',
              ),
            ),
          ]
        ],
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  final String word;
  final String tone;
  final bool isSelected;
  final bool isWrongSelected;
  final VoidCallback onTap;
  final bool disabled;

  const _OptionButton({
    required this.word,
    required this.tone,
    required this.isSelected,
    required this.isWrongSelected,
    required this.onTap,
    required this.disabled,
  });

  @override
  Widget build(BuildContext context) {
    Color? borderColor;
    Color? bgColor;

    if (isSelected) {
      borderColor = context.statusColors.learned;
      bgColor = context.statusColors.learned.withValues(alpha: 0.1);
    } else if (isWrongSelected) {
      borderColor = context.statusColors.reviewDue;
      bgColor = context.statusColors.reviewDue.withValues(alpha: 0.1);
    } else {
      borderColor = context.themePrimary;
      bgColor = context.themeSurface;
    }

    return InkWell(
      onTap: disabled ? null : onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(color: borderColor, width: 2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              word,
              style: context.textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              tone,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.themeTextSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
