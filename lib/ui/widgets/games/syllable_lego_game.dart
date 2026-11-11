import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:flutter/material.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/word_extension.dart';
import 'package:thajcina/data/models/syllable_breakdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/app_settings_service.dart';

import 'package:thajcina/services/tts_service.dart';

class SyllableLegoGame extends ConsumerStatefulWidget {
  final List<Word>? chapterWords;
  final Word? word;
  final SyllableBreakdown? explicitSyllable;
  final Function(bool) onAnswer;

  const SyllableLegoGame(
      {super.key,
      this.word,
      this.explicitSyllable,
      this.chapterWords,
      required this.onAnswer});

  @override
  ConsumerState<SyllableLegoGame> createState() => _SyllableLegoGameState();
}

class _SyllableLegoGameState extends ConsumerState<SyllableLegoGame> {
  String? _highlightedSlot;
  bool _isShowingFeedback = false;
  bool _isJaekLookMode = false;

  final Map<String, String?> _slots = {
    'initial': null,
    'vowel': null,
    'final': null,
    'tone': null,
  };

  List<String> _availablePieces = [];
  late SyllableBreakdown _targetSyllable;

  @override
  void initState() {
    super.initState();
    _setupGame();
  }

  void _setupGame() {
    if (widget.explicitSyllable != null) {
      _targetSyllable = widget.explicitSyllable!;
    } else if (widget.word != null) {
      final syllables = widget.word!.parsedSyllables;
      if (syllables.isEmpty) {
        _targetSyllable = SyllableBreakdown(
          rawSyllable: widget.word!.th,
          initialConsonant: widget.word!.th,
          vowelPattern: '',
          finalConsonant: '',
          toneMark: '',
          transcribedSyllable: widget.word!.skph.isNotEmpty
              ? widget.word!.skph
              : widget.word!.czph,
        );
      } else {
        _targetSyllable = syllables.first;
      }
    } else {
      _targetSyllable = SyllableBreakdown(
        rawSyllable: '',
        initialConsonant: '',
        vowelPattern: '',
        finalConsonant: '',
        toneMark: '',
        transcribedSyllable: '',
      );
    }

    _availablePieces = [];
    if (_targetSyllable.initialConsonantChar.isNotEmpty) {
      _availablePieces.add(_targetSyllable.initialConsonantChar);
    }
    if (_targetSyllable.vowelPatternChar.isNotEmpty) {
      _availablePieces.add(_targetSyllable.vowelPatternChar);
    }
    if (_targetSyllable.finalConsonantChar.isNotEmpty) {
      _availablePieces.add(_targetSyllable.finalConsonantChar);
    }
    if (_targetSyllable.toneMark.isNotEmpty) {
      _availablePieces.add(_targetSyllable.toneMark);
    }

    _availablePieces.add('ด');
    _availablePieces.add('เ');

    // Detect Jaek Look Mode (if multiple words share the same vowel+final+tone)
    if (widget.chapterWords != null && widget.chapterWords!.length > 1) {
      final sameFrameWords = widget.chapterWords!.where((w) {
        if (w.id == widget.word?.id) return false;
        final sys = w.parsedSyllables;
        if (sys.isEmpty) return false;
        final s = sys.first;
        return s.vowelPatternChar == _targetSyllable.vowelPatternChar &&
            s.finalConsonantChar == _targetSyllable.finalConsonantChar &&
            s.toneMark == _targetSyllable.toneMark;
      }).toList();

      if (sameFrameWords.isNotEmpty) {
        _isJaekLookMode = true;
        // Lock frame slots
        _slots['vowel'] = _targetSyllable.vowelPatternChar.isNotEmpty
            ? _targetSyllable.vowelPatternChar
            : null;
        _slots['final'] = _targetSyllable.finalConsonantChar.isNotEmpty
            ? _targetSyllable.finalConsonantChar
            : null;
        _slots['tone'] = _targetSyllable.toneMark.isNotEmpty
            ? _targetSyllable.toneMark
            : null;

        // Remove frame pieces from available
        _availablePieces.removeWhere((p) =>
            p == _targetSyllable.vowelPatternChar ||
            p == _targetSyllable.finalConsonantChar ||
            p == _targetSyllable.toneMark);

        // Add distractors from same frame words
        for (var w in sameFrameWords) {
          final s = w.parsedSyllables.first;
          if (s.initialConsonantChar.isNotEmpty &&
              !_availablePieces.contains(s.initialConsonantChar)) {
            _availablePieces.add(s.initialConsonantChar);
          }
        }
      }
    }

    _availablePieces.shuffle();
  }

  void _checkAnswer() async {
    setState(() => _isShowingFeedback = true);
    bool correct = true;
    if (_targetSyllable.initialConsonantChar.isNotEmpty &&
        _slots['initial'] != _targetSyllable.initialConsonantChar) {
      correct = false;
    }
    if (_targetSyllable.vowelPatternChar.isNotEmpty &&
        _slots['vowel'] != _targetSyllable.vowelPatternChar) {
      correct = false;
    }
    if (_targetSyllable.finalConsonantChar.isNotEmpty &&
        _slots['final'] != _targetSyllable.finalConsonantChar) {
      correct = false;
    }
    if (_targetSyllable.toneMark.isNotEmpty &&
        _slots['tone'] != _targetSyllable.toneMark) {
      correct = false;
    }

    if (!correct) {
      widget.onAnswer(false);
      return;
    }

    // Sakot Kham animation
    if (mounted) setState(() => _highlightedSlot = 'initial');
    await Future.delayed(const Duration(milliseconds: 600));

    if (mounted) setState(() => _highlightedSlot = 'vowel_final');
    await Future.delayed(const Duration(milliseconds: 600));

    if (_targetSyllable.toneMark.isNotEmpty) {
      if (mounted) setState(() => _highlightedSlot = 'tone');
      await Future.delayed(const Duration(milliseconds: 600));
    }

    if (mounted) setState(() => _highlightedSlot = null);
    if (mounted) {
      ref.read(ttsServiceProvider).speak(_targetSyllable.rawSyllable);
    }

    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) widget.onAnswer(true);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(AppTexts.syllableLegoTitle(ref.read(languageProvider)),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (widget.word != null)
          Text(
              '${AppTexts.howToWrite(ref.read(languageProvider))} ${AppTexts.primaryText(ref.read(languageProvider), widget.word!.sk, widget.word!.cz, widget.word!.en)}?',
              style: const TextStyle(fontSize: 18, color: Colors.grey)),
        if ((ref.watch(appSettingsStateProvider).value?.showPhoneticsInGames ??
                true) &&
            widget.word != null)
          Text(
              '(${widget.word!.skph.isNotEmpty ? widget.word!.skph : widget.word!.czph})',
              style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic)),
        const Spacer(),
        _buildSpatialCompass(),
        const Spacer(),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: _availablePieces.map((piece) {
            final isPlaced = _slots.containsValue(piece);
            if (isPlaced) return const SizedBox(width: 60, height: 60);

            return Draggable<String>(
              data: piece,
              feedback: _buildPiece(piece, isDragging: true),
              childWhenDragging: const SizedBox(width: 60, height: 60),
              child: _buildPiece(piece),
            );
          }).toList(),
        ),
        const SizedBox(height: 32),
        if (!_isShowingFeedback)
          ElevatedButton(
            onPressed: _checkAnswer,
            child: Text(AppTexts.checkButton(ref.read(languageProvider))),
          ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildSpatialCompass() {
    final hasTop = _targetSyllable.toneMark.isNotEmpty ||
        'ิีึืั'.contains(_targetSyllable.vowelPatternChar);
    final hasBottom = 'ุู'.contains(_targetSyllable.vowelPatternChar);
    final hasLeft = 'เแไใโ'.contains(_targetSyllable.vowelPatternChar);
    final hasRight = _targetSyllable.finalConsonantChar.isNotEmpty ||
        'าะ'.contains(_targetSyllable.vowelPatternChar) ||
        (!hasTop &&
            !hasBottom &&
            !hasLeft &&
            _targetSyllable.vowelPatternChar.isNotEmpty);

    return Column(
      children: [
        if (hasTop)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_targetSyllable.toneMark.isNotEmpty)
                _buildSlot(
                    'tone',
                    AppTexts.syllableSlotTone(ref.read(languageProvider)),
                    Colors.purple),
              if (hasTop && _targetSyllable.toneMark.isEmpty)
                _buildSlot(
                    'vowel',
                    AppTexts.syllableSlotVowel(ref.read(languageProvider)),
                    Colors.orange),
            ],
          ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (hasLeft) ...[
              _buildSlot(
                  'vowel',
                  AppTexts.syllableSlotVowel(ref.read(languageProvider)),
                  Colors.orange),
              const SizedBox(width: 8),
            ],
            _buildSlot(
                'initial',
                AppTexts.syllableSlotInitial(ref.read(languageProvider)),
                Colors.blue),
            if (hasRight) ...[
              const SizedBox(width: 8),
              if ('าะ'.contains(_targetSyllable.vowelPatternChar) ||
                  (!hasTop &&
                      !hasBottom &&
                      !hasLeft &&
                      _targetSyllable.vowelPatternChar.isNotEmpty))
                _buildSlot(
                    'vowel',
                    AppTexts.syllableSlotVowel(ref.read(languageProvider)),
                    Colors.orange),
              if (_targetSyllable.finalConsonantChar.isNotEmpty) ...[
                if ('าะ'.contains(_targetSyllable.vowelPatternChar) ||
                    (!hasTop &&
                        !hasBottom &&
                        !hasLeft &&
                        _targetSyllable.vowelPatternChar.isNotEmpty))
                  const SizedBox(width: 8),
                _buildSlot(
                    'final',
                    AppTexts.syllableSlotFinal(ref.read(languageProvider)),
                    Colors.green),
              ]
            ],
          ],
        ),
        const SizedBox(height: 8),
        if (hasBottom)
          _buildSlot(
              'vowel',
              AppTexts.syllableSlotVowel(ref.read(languageProvider)),
              Colors.orange),
      ],
    );
  }

  Widget _buildSlot(String type, String label, Color color) {
    bool isLocked = _isJaekLookMode && type != 'initial';
    bool isHighlighted = false;
    if (_highlightedSlot == 'initial' && type == 'initial') {
      isHighlighted = true;
    }
    if (_highlightedSlot == 'vowel_final' &&
        (type == 'vowel' || type == 'final')) {
      isHighlighted = true;
    }
    if (_highlightedSlot == 'tone' && type == 'tone') {
      isHighlighted = true;
    }

    return DragTarget<String>(
      onAcceptWithDetails: (details) {
        setState(() {
          if (_slots[type] != null) {
            _availablePieces.add(_slots[type]!);
          }
          _slots[type] = details.data;
          _availablePieces.remove(details.data);
        });
      },
      builder: (context, candidateData, rejectedData) {
        final placedValue = _slots[type];
        return Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: placedValue != null
                    ? color.withValues(alpha: 0.2)
                    : Theme.of(context).brightness == Brightness.dark
                        ? Colors.grey.shade800
                        : Colors.grey.shade200,
                border: Border.all(
                    color: candidateData.isNotEmpty
                        ? color
                        : Colors.grey.withValues(alpha: 0.3),
                    width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: placedValue != null
                  ? GestureDetector(
                      onTap: (isLocked || _isShowingFeedback)
                          ? null
                          : () {
                              setState(() {
                                final p = _slots[type];
                                if (p != null) {
                                  _availablePieces.add(p);
                                  _slots[type] = null;
                                }
                              });
                            },
                      child: AnimatedScale(
                        scale: isHighlighted ? 1.2 : 1.0,
                        duration: const Duration(milliseconds: 300),
                        child: Text(placedValue,
                            style: TextStyle(
                                fontSize: 28,
                                color: isHighlighted ? Colors.red : color,
                                fontWeight: FontWeight.bold)),
                      ),
                    )
                  : Text('?',
                      style: TextStyle(
                          color: Colors.grey.withValues(alpha: 0.5),
                          fontSize: 24)),
            ),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 10, color: color)),
          ],
        );
      },
    );
  }

  Widget _buildPiece(String text, {bool isDragging = false}) {
    return Container(
      width: 60,
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: isDragging
            ? [const BoxShadow(color: Colors.black26, blurRadius: 8)]
            : [
                const BoxShadow(
                    color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
              ],
        border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
      ),
      child: Text(text,
          style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              decoration: TextDecoration.none,
              color: Theme.of(context).textTheme.bodyLarge?.color)),
    );
  }
}
