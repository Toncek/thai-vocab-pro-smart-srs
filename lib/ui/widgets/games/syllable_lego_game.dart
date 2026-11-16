import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:flutter/material.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/word_extension.dart';
import 'package:thajcina/data/models/syllable_breakdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/script_curriculum_service.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/widgets/phonetic_reveal_text.dart';

class SyllableLegoGame extends ConsumerStatefulWidget {
  final List<Word>? chapterWords;
  final Word? word;
  final SyllableBreakdown? explicitSyllable;
  final Function(bool) onAnswer;

  const SyllableLegoGame({
    super.key,
    this.word,
    this.explicitSyllable,
    this.chapterWords,
    required this.onAnswer,
  });

  static String assembleSyllableFromSlots({
    String? initial,
    String? vowel,
    String? tone,
    String? finalConsonant,
    SyllableBreakdown? targetSyllable,
  }) {
    final init = (initial ?? '').trim();
    final rawVowel = (vowel ?? '')
        .replaceAll('-', '')
        .replaceAll('\u0E4D\u0E32', '\u0E33')
        .trim();
    final toneMark = (tone ?? '').trim();
    final fin = (finalConsonant ?? '').trim();

    if (init.isEmpty && rawVowel.isEmpty && toneMark.isEmpty && fin.isEmpty) {
      return '';
    }

    if (targetSyllable != null && targetSyllable.rawSyllable.isNotEmpty) {
      final targetCleanVowel = targetSyllable.vowelPatternChar
          .replaceAll('-', '')
          .replaceAll('\u0E4D\u0E32', '\u0E33')
          .trim();
      if (init == targetSyllable.initialConsonantChar.trim() &&
          rawVowel == targetCleanVowel &&
          toneMark == targetSyllable.toneMark.trim() &&
          fin == targetSyllable.finalConsonantChar.trim()) {
        return targetSyllable.rawSyllable;
      }
    }

    if (init.isEmpty && rawVowel.isEmpty && toneMark.isEmpty && fin.isNotEmpty) {
      return fin;
    }

    final baseInitial = init.isNotEmpty ? init : 'อ';
    String leading = '';
    String combining = '';
    String trailing = '';

    for (final r in rawVowel.runes) {
      final ch = String.fromCharCode(r);
      if ('เแโใไ'.contains(ch) && combining.isEmpty && trailing.isEmpty) {
        leading += ch;
      } else if ('\u0E31\u0E34\u0E35\u0E36\u0E37\u0E38\u0E39\u0E3A\u0E47\u0E4D'.contains(ch)) {
        combining += ch;
      } else {
        trailing += ch;
      }
    }

    if (toneMark == '์' || toneMark.contains('์')) {
      return '$leading$baseInitial$combining$trailing$fin$toneMark';
    }
    return '$leading$baseInitial$combining$toneMark$trailing$fin';
  }

  @override
  ConsumerState<SyllableLegoGame> createState() => _SyllableLegoGameState();
}

class _SyllableLegoGameState extends ConsumerState<SyllableLegoGame> {
  int _currentSyllableIndex = 0;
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

  List<SyllableBreakdown> get _allSyllables {
    if (widget.explicitSyllable != null) {
      return [widget.explicitSyllable!];
    }
    if (widget.word != null) {
      final parsed = widget.word!.parsedSyllables;
      if (parsed.isNotEmpty) {
        return parsed;
      }
      return [
        SyllableBreakdown(
          rawSyllable: widget.word!.th,
          initialConsonant: widget.word!.th,
          vowelPattern: '',
          finalConsonant: '',
          toneMark: '',
          transcribedSyllable: widget.word!.skph.isNotEmpty
              ? widget.word!.skph
              : widget.word!.czph,
        )
      ];
    }
    return [
      SyllableBreakdown(
        rawSyllable: '',
        initialConsonant: '',
        vowelPattern: '',
        finalConsonant: '',
        toneMark: '',
        transcribedSyllable: '',
      )
    ];
  }

  @override
  void initState() {
    super.initState();
    _setupGame();
  }

  @override
  void didUpdateWidget(covariant SyllableLegoGame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.word?.id != oldWidget.word?.id ||
        widget.explicitSyllable != oldWidget.explicitSyllable) {
      _currentSyllableIndex = 0;
      _setupGame();
    }
  }

  void _setupGame() {
    _slots['initial'] = null;
    _slots['vowel'] = null;
    _slots['final'] = null;
    _slots['tone'] = null;
    _highlightedSlot = null;
    _isShowingFeedback = false;
    _isJaekLookMode = false;

    final syllables = _allSyllables;
    if (_currentSyllableIndex >= syllables.length) {
      _currentSyllableIndex = 0;
    }
    _targetSyllable = syllables[_currentSyllableIndex];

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

    const potentialDistractors = ['ด', 'เ', 'น', 'า'];
    int distractorsAdded = 0;
    for (final distractor in potentialDistractors) {
      if (distractorsAdded >= 2) break;
      if (!_availablePieces.contains(distractor)) {
        _availablePieces.add(distractor);
        distractorsAdded++;
      }
    }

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

  void _placePiece(String piece) {
    setState(() {
      if (_targetSyllable.initialConsonantChar == piece &&
          _slots['initial'] == null) {
        _slots['initial'] = piece;
        _availablePieces.remove(piece);
      } else if (_targetSyllable.vowelPatternChar == piece &&
          _slots['vowel'] == null) {
        _slots['vowel'] = piece;
        _availablePieces.remove(piece);
      } else if (_targetSyllable.finalConsonantChar == piece &&
          _slots['final'] == null) {
        _slots['final'] = piece;
        _availablePieces.remove(piece);
      } else if (_targetSyllable.toneMark == piece &&
          _slots['tone'] == null) {
        _slots['tone'] = piece;
        _availablePieces.remove(piece);
      } else {
        // Place in first empty visible slot
        for (final entry in _slots.entries) {
          if (entry.value == null && _isSlotVisible(entry.key)) {
            _slots[entry.key] = piece;
            _availablePieces.remove(piece);
            break;
          }
        }
      }
    });
  }

  bool _isSlotVisible(String type) {
    if (type == 'initial') return _targetSyllable.initialConsonantChar.isNotEmpty;
    if (type == 'tone') return _targetSyllable.toneMark.isNotEmpty;
    if (type == 'final') return _targetSyllable.finalConsonantChar.isNotEmpty;
    if (type == 'vowel') {
      return _targetSyllable.vowelPatternChar.replaceAll('-', '').isNotEmpty;
    }
    return false;
  }

  void _checkAnswer() async {
    if (_isShowingFeedback) return;
    setState(() => _isShowingFeedback = true);

    bool correct = true;
    final initialCorrect = !_isSlotVisible('initial') ||
        _slots['initial'] == _targetSyllable.initialConsonantChar;
    if (!initialCorrect) {
      correct = false;
    }
    if (_isSlotVisible('vowel') &&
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
      if (mounted) setState(() => _isShowingFeedback = false);
      widget.onAnswer(false);
      return;
    }

    // Sakot Kham animation
    if (_isSlotVisible('initial')) {
      if (mounted) setState(() => _highlightedSlot = 'initial');
      await Future.delayed(const Duration(milliseconds: 600));
    }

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
    if (!mounted) return;

    if (_currentSyllableIndex + 1 < _allSyllables.length) {
      setState(() {
        _currentSyllableIndex++;
        _setupGame();
      });
    } else {
      widget.onAnswer(true);
    }
  }

  String get _currentAssembledSyllable =>
      SyllableLegoGame.assembleSyllableFromSlots(
        initial: _slots['initial'],
        vowel: _slots['vowel'],
        tone: _slots['tone'],
        finalConsonant: _slots['final'],
        targetSyllable: _targetSyllable,
      );

  void _speakCurrentSlots() {
    final syllable = _currentAssembledSyllable;
    if (syllable.isNotEmpty) {
      ref.read(ttsServiceProvider).speak(syllable);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  constraints.maxHeight.isFinite ? constraints.maxHeight : 0,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppTexts.syllableLegoTitle(lang),
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                if (widget.word != null)
                  Text(
                    '${AppTexts.howToWrite(lang)} ${AppTexts.primaryText(lang, widget.word!.sk, widget.word!.cz, widget.word!.en)}?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 18, color: context.themeTextSecondary),
                  ),
                if (widget.word != null) ...[
                  const SizedBox(height: 4),
                  PhoneticRevealText(
                    text:
                        '(${_targetSyllable.transcribedSyllable.isNotEmpty ? _targetSyllable.transcribedSyllable : (widget.word!.skph.isNotEmpty ? widget.word!.skph : widget.word!.czph)})',
                    stage: ScriptCurriculumService.stageForChapter(
                        widget.word!.chapterId),
                    allowPeekWhenDisabled: false,
                    style: TextStyle(
                        fontSize: 16,
                        color: context.themeTextSecondary,
                        fontStyle: FontStyle.italic),
                    textAlign: TextAlign.center,
                  ),
                ],
                if (_allSyllables.length > 1) ...[
                  const SizedBox(height: 8),
                  Container(
                    key: const Key('syllable_progress_badge'),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: context.themePrimary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: context.themePrimary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      AppTexts.syllableProgress(
                        lang,
                        _currentSyllableIndex + 1,
                        _allSyllables.length,
                      ),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: context.themePrimary,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                _buildSpatialCompass(),
                const SizedBox(height: 16),
                Builder(
                  builder: (context) {
                    final pieceOccurrences = <String, int>{};
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: _availablePieces.map((piece) {
                        final count = pieceOccurrences[piece] ?? 0;
                        pieceOccurrences[piece] = count + 1;
                        final pieceKey = count == 0
                            ? Key('piece_$piece')
                            : Key('piece_${piece}_dup_$count');

                        return Draggable<String>(
                          data: piece,
                          feedback: _buildPiece(piece, isDragging: true),
                          childWhenDragging:
                              const SizedBox(width: 60, height: 60),
                          child: GestureDetector(
                            key: pieceKey,
                            onTap: _isShowingFeedback
                                ? null
                                : () => _placePiece(piece),
                            child: _buildPiece(piece),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 24),
                if (!_isShowingFeedback)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('read_current_syllable_button'),
                          onPressed: _currentAssembledSyllable.isEmpty
                              ? null
                              : _speakCurrentSlots,
                          icon: const Icon(Icons.volume_up_rounded, size: 20),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(AppTexts.readSyllableButton(lang)),
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 52),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _checkAnswer,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 52),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(AppTexts.checkButton(lang)),
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSpatialCompass() {
    final cleanVowel = _targetSyllable.vowelPatternChar.replaceAll('-', '');
    final hasVowel = cleanVowel.isNotEmpty;
    final hasTone = _targetSyllable.toneMark.isNotEmpty;
    final hasLeft = hasVowel && 'เแไใโ'.contains(cleanVowel[0]);
    final hasTopVowel = hasVowel && !hasLeft && 'ิีึืั็ํ'.contains(cleanVowel);
    final hasBottom = hasVowel && !hasLeft && 'ุู'.contains(cleanVowel);
    final hasRightVowel = hasVowel && !hasLeft && !hasTopVowel && !hasBottom;
    final hasFinal = _targetSyllable.finalConsonantChar.isNotEmpty;

    final leftSpacerWidth = hasLeft ? 68.0 : 0.0;
    final rightSpacerWidth =
        (hasRightVowel ? 68.0 : 0.0) + (hasFinal ? 68.0 : 0.0);

    final initialColor = context.thaiColors.midClass;
    final vowelColor = context.thaiColors.lowClass;
    final finalColor = context.thaiColors.liveSyllable;
    final toneColor = context.colorScheme.tertiary;
    final lang = ref.watch(languageProvider);

    return Column(
      children: [
        if (hasTone) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leftSpacerWidth > 0) SizedBox(width: leftSpacerWidth),
              _buildSlot(
                'tone',
                AppTexts.syllableSlotTone(lang),
                toneColor,
              ),
              if (rightSpacerWidth > 0) SizedBox(width: rightSpacerWidth),
            ],
          ),
          const SizedBox(height: 8),
        ],
        if (hasTopVowel) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leftSpacerWidth > 0) SizedBox(width: leftSpacerWidth),
              _buildSlot(
                'vowel',
                AppTexts.syllableSlotVowel(lang),
                vowelColor,
              ),
              if (rightSpacerWidth > 0) SizedBox(width: rightSpacerWidth),
            ],
          ),
          const SizedBox(height: 8),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (hasLeft) ...[
              _buildSlot(
                'vowel',
                AppTexts.syllableSlotVowel(lang),
                vowelColor,
              ),
              const SizedBox(width: 8),
            ],
            if (_isSlotVisible('initial'))
              _buildSlot(
                'initial',
                AppTexts.syllableSlotInitial(lang),
                initialColor,
              ),
            if (hasRightVowel) ...[
              const SizedBox(width: 8),
              _buildSlot(
                'vowel',
                AppTexts.syllableSlotVowel(lang),
                vowelColor,
              ),
            ],
            if (hasFinal) ...[
              const SizedBox(width: 8),
              _buildSlot(
                'final',
                AppTexts.syllableSlotFinal(lang),
                finalColor,
              ),
            ],
          ],
        ),
        if (hasBottom) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leftSpacerWidth > 0) SizedBox(width: leftSpacerWidth),
              _buildSlot(
                'vowel',
                AppTexts.syllableSlotVowel(lang),
                vowelColor,
              ),
              if (rightSpacerWidth > 0) SizedBox(width: rightSpacerWidth),
            ],
          ),
        ],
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

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final emptySlotBg = isDark
        ? context.colorScheme.surfaceContainerHighest
        : context.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5);
    final borderColor =
        isHighlighted ? context.thaiColors.wrongBorder : color;

    return DragTarget<String>(
      key: Key('slot_$type'),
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
                    : emptySlotBg,
                border: Border.all(
                    color: candidateData.isNotEmpty
                        ? color
                        : (placedValue != null
                            ? borderColor
                            : Theme.of(context).dividerColor),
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
                                color: isHighlighted
                                    ? context.thaiColors.wrongBorder
                                    : color,
                                fontWeight: FontWeight.bold)),
                      ),
                    )
                  : Text('?',
                      style: TextStyle(
                          color: context.themeTextSecondary
                              .withValues(alpha: 0.5),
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
            ? [
                BoxShadow(
                    color: Theme.of(context)
                        .shadowColor
                        .withValues(alpha: 0.26),
                    blurRadius: 8)
              ]
            : [
                BoxShadow(
                    color: Theme.of(context)
                        .shadowColor
                        .withValues(alpha: 0.12),
                    blurRadius: 4,
                    offset: const Offset(0, 2))
              ],
        border: Border.all(color: Theme.of(context).dividerColor),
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
