import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/utils/language_helper.dart';

class SpeedQuizWidget extends ConsumerStatefulWidget {
  final List<Word> chapterWords;
  final Function(int score, int streak) onComplete;

  const SpeedQuizWidget({
    super.key,
    required this.chapterWords,
    required this.onComplete,
  });

  @override
  ConsumerState<SpeedQuizWidget> createState() => _SpeedQuizWidgetState();
}

class _SpeedQuizWidgetState extends ConsumerState<SpeedQuizWidget> {
  static const int _gameDurationSeconds = 60;

  late List<Word> _remainingWords;
  Word? _currentWord;
  List<String> _currentOptions = [];

  int _secondsRemaining = _gameDurationSeconds;
  Timer? _timer;

  int _score = 0;
  int _streak = 0;
  int _maxStreak = 0;
  int _multiplier = 1;

  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _remainingWords = List.of(widget.chapterWords)..shuffle(_random);
    _nextQuestion();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
        } else {
          _endGame();
        }
      });
    });
  }

  void _endGame() {
    _timer?.cancel();
    widget.onComplete(_score, _maxStreak);
  }

  void _nextQuestion() {
    if (_remainingWords.isEmpty) {
      // Loop words if they run out before 60 seconds
      _remainingWords = List.of(widget.chapterWords)..shuffle(_random);
    }

    _currentWord = _remainingWords.removeLast();

    // Generate options
    final lang = ref.read(languageProvider);
    final correctTranslation = AppTexts.primaryText(
        lang, _currentWord!.sk, _currentWord!.cz, _currentWord!.en);

    _currentOptions = [correctTranslation];

    final distractors = List<Word>.from(widget.chapterWords)
      ..removeWhere((w) => w.id == _currentWord!.id)
      ..shuffle(_random);

    for (var w in distractors.take(3)) {
      _currentOptions.add(AppTexts.primaryText(lang, w.sk, w.cz, w.en));
    }

    _currentOptions.shuffle(_random);
  }

  void _onOptionSelected(String option) {
    if (_secondsRemaining <= 0 || _currentWord == null) return;

    final lang = ref.read(languageProvider);
    final correctTranslation = AppTexts.primaryText(
        lang, _currentWord!.sk, _currentWord!.cz, _currentWord!.en);

    if (option == correctTranslation) {
      // Correct
      setState(() {
        _streak++;
        if (_streak > _maxStreak) {
          _maxStreak = _streak;
        }

        // Update multiplier based on streak (e.g., every 3 correct increases multiplier)
        _multiplier = 1 + (_streak ~/ 3);
        if (_multiplier > 5) _multiplier = 5; // Cap multiplier at 5x

        // Base score is 10
        _score += 10 * _multiplier;

        _nextQuestion();
      });
    } else {
      // Incorrect
      setState(() {
        _streak = 0;
        _multiplier = 1;
        _nextQuestion();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_currentWord == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        // Top Bar: Timer, Score, Multiplier
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Timer
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: _secondsRemaining <= 10
                      ? Colors.red.shade100
                      : Colors.blue.shade100,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _secondsRemaining <= 10 ? Colors.red : Colors.blue,
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.timer,
                      color: _secondsRemaining <= 10 ? Colors.red : Colors.blue,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$_secondsRemaining',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color:
                            _secondsRemaining <= 10 ? Colors.red : Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),

              // Score & Multiplier
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Score: $_score',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (_multiplier > 1)
                    Text(
                      '${_multiplier}x Multiplier! ($_streak streak)',
                      style: const TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Question Card
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text(
                    _currentWord!.th,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 32),

        // Options
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            children: _currentOptions
                .map((option) => Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => _onOptionSelected(option),
                          child: Text(
                            option,
                            style: const TextStyle(fontSize: 18),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
        ),

        const SizedBox(height: 24),
      ],
    );
  }
}
