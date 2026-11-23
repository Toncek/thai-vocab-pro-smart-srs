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

enum _SlotRole {
  initial,
  vowelLeft,
  vowelTop,
  vowelBottom,
  vowelRight,
  tone,
  finalConsonant,
}

class _SyllableSlotSpec {
  final String keyName;
  final _SlotRole role;
  final String expectedChar;
  final int columnIndex;
  final int rowTier; // 2: top-tone, 1: above-vowel/tone, 0: base row, -1: below

  String? placedChar;
  bool isLocked;

  _SyllableSlotSpec({
    required this.keyName,
    required this.role,
    required this.expectedChar,
    required this.columnIndex,
    required this.rowTier,
  })  : placedChar = null,
        isLocked = false;
}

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

    if (init.isEmpty &&
        rawVowel.isEmpty &&
        toneMark.isEmpty &&
        fin.isNotEmpty) {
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
      } else if ('\u0E31\u0E34\u0E35\u0E36\u0E37\u0E38\u0E39\u0E3A\u0E47\u0E4D'
          .contains(ch)) {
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
  static const String _leadingVowelChars = 'เแโใไ';
  static const String _topVowelChars = '\u0E31\u0E34\u0E35\u0E36\u0E37\u0E47\u0E4D';
  static const String _bottomVowelChars = '\u0E38\u0E39';

  int _currentSyllableIndex = 0;
  Set<_SlotRole> _highlightedRoles = const {};
  bool _isShowingFeedback = false;

  List<_SyllableSlotSpec> _slotSpecs = [];
  int _baseColumnCount = 0;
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
          transcribedSyllable: AppTexts.wordPhonetic(
              ref.read(languageProvider), widget.word!),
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

  void _buildSlotSpecs(SyllableBreakdown target) {
    final initChars = target.initialConsonantChar.trim().split('')
      ..removeWhere((c) => c.isEmpty);
    final cleanVowel = target.vowelPatternChar
        .replaceAll('-', '')
        .replaceAll('\u0E4D\u0E32', '\u0E33')
        .trim();
    final finChars = target.finalConsonantChar.trim().split('')
      ..removeWhere((c) => c.isEmpty);
    final toneStr = target.toneMark.trim();

    final leftVowels = <String>[];
    final topVowels = <String>[];
    final bottomVowels = <String>[];
    final rightVowels = <String>[];

    for (final rune in cleanVowel.runes) {
      final ch = String.fromCharCode(rune);
      if (_leadingVowelChars.contains(ch) &&
          topVowels.isEmpty &&
          bottomVowels.isEmpty &&
          rightVowels.isEmpty) {
        leftVowels.add(ch);
      } else if (_topVowelChars.contains(ch)) {
        topVowels.add(ch);
      } else if (_bottomVowelChars.contains(ch)) {
        bottomVowels.add(ch);
      } else {
        rightVowels.add(ch);
      }
    }

    final totalVowelSlots = leftVowels.length +
        topVowels.length +
        bottomVowels.length +
        rightVowels.length;
    int vowelKeyIdx = 0;
    String nextVowelKeyName() {
      vowelKeyIdx++;
      return (totalVowelSlots == 1 || vowelKeyIdx == 1)
          ? 'slot_vowel'
          : 'slot_vowel_$vowelKeyIdx';
    }

    final specs = <_SyllableSlotSpec>[];
    int col = 0;

    for (final ch in leftVowels) {
      specs.add(_SyllableSlotSpec(
        keyName: nextVowelKeyName(),
        role: _SlotRole.vowelLeft,
        expectedChar: ch,
        columnIndex: col++,
        rowTier: 0,
      ));
    }

    int lastInitialCol = col;
    if (initChars.isEmpty &&
        (cleanVowel.isNotEmpty || toneStr.isNotEmpty) &&
        target.rawSyllable != cleanVowel) {
      specs.add(_SyllableSlotSpec(
        keyName: 'slot_initial',
        role: _SlotRole.initial,
        expectedChar: 'อ',
        columnIndex: col,
        rowTier: 0,
      ));
      lastInitialCol = col++;
    } else {
      for (int i = 0; i < initChars.length; i++) {
        specs.add(_SyllableSlotSpec(
          keyName: i == 0 ? 'slot_initial' : 'slot_initial_${i + 1}',
          role: _SlotRole.initial,
          expectedChar: initChars[i],
          columnIndex: col,
          rowTier: 0,
        ));
        lastInitialCol = col++;
      }
    }

    for (final ch in topVowels) {
      specs.add(_SyllableSlotSpec(
        keyName: nextVowelKeyName(),
        role: _SlotRole.vowelTop,
        expectedChar: ch,
        columnIndex: lastInitialCol,
        rowTier: 1,
      ));
    }

    for (final ch in bottomVowels) {
      specs.add(_SyllableSlotSpec(
        keyName: nextVowelKeyName(),
        role: _SlotRole.vowelBottom,
        expectedChar: ch,
        columnIndex: lastInitialCol,
        rowTier: -1,
      ));
    }

    for (final ch in rightVowels) {
      specs.add(_SyllableSlotSpec(
        keyName: nextVowelKeyName(),
        role: _SlotRole.vowelRight,
        expectedChar: ch,
        columnIndex: col++,
        rowTier: 0,
      ));
    }

    int? lastFinalCol;
    for (int i = 0; i < finChars.length; i++) {
      specs.add(_SyllableSlotSpec(
        keyName: i == 0 ? 'slot_final' : 'slot_final_${i + 1}',
        role: _SlotRole.finalConsonant,
        expectedChar: finChars[i],
        columnIndex: col,
        rowTier: 0,
      ));
      lastFinalCol = col++;
    }

    if (toneStr.isNotEmpty) {
      final isKarant = toneStr == '์' || toneStr.contains('์');
      final int attachCol = isKarant
          ? (lastFinalCol ?? lastInitialCol)
          : lastInitialCol;
      final bool hasTopAtAttach = specs.any(
        (s) => s.columnIndex == attachCol && s.rowTier == 1,
      );
      specs.add(_SyllableSlotSpec(
        keyName: 'slot_tone',
        role: _SlotRole.tone,
        expectedChar: toneStr,
        columnIndex: attachCol,
        rowTier: hasTopAtAttach ? 2 : 1,
      ));
    }

    _slotSpecs = specs;
    _baseColumnCount = col;
  }

  void _setupGame() {
    _highlightedRoles = const {};
    _isShowingFeedback = false;

    final syllables = _allSyllables;
    if (_currentSyllableIndex >= syllables.length) {
      _currentSyllableIndex = 0;
    }
    _targetSyllable = syllables[_currentSyllableIndex];
    _buildSlotSpecs(_targetSyllable);

    _availablePieces = _slotSpecs.map((s) => s.expectedChar).toList();

    const potentialDistractors = ['ด', 'เ', 'น', 'า', 'ม', 'ก'];
    int distractorsAdded = 0;
    for (final distractor in potentialDistractors) {
      if (distractorsAdded >= 2) break;
      if (!_availablePieces.contains(distractor)) {
        _availablePieces.add(distractor);
        distractorsAdded++;
      }
    }

    // Detect Jaek Look Mode (when multiple chapter words share exact frame)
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
        for (final slot in _slotSpecs) {
          if (slot.role != _SlotRole.initial) {
            slot.placedChar = slot.expectedChar;
            slot.isLocked = true;
            _availablePieces.remove(slot.expectedChar);
          }
        }

        for (final w in sameFrameWords) {
          final firstCons =
              w.parsedSyllables.first.initialConsonantChar.split('').firstOrNull;
          if (firstCons != null &&
              firstCons.isNotEmpty &&
              !_availablePieces.contains(firstCons)) {
            _availablePieces.add(firstCons);
          }
        }
      }
    }

    _availablePieces.shuffle();
  }

  void _placePiece(String piece) {
    setState(() {
      _SyllableSlotSpec? targetSlot;
      for (final slot in _slotSpecs) {
        if (!slot.isLocked &&
            slot.placedChar == null &&
            slot.expectedChar == piece) {
          targetSlot = slot;
          break;
        }
      }
      targetSlot ??= _slotSpecs
          .where((slot) => !slot.isLocked && slot.placedChar == null)
          .firstOrNull;

      if (targetSlot != null) {
        targetSlot.placedChar = piece;
        _availablePieces.remove(piece);
      }
    });
  }

  void _checkAnswer() async {
    if (_isShowingFeedback) return;
    setState(() => _isShowingFeedback = true);

    final bool correct = _slotSpecs.every(
      (slot) => slot.placedChar == slot.expectedChar,
    );

    if (!correct) {
      if (mounted) setState(() => _isShowingFeedback = false);
      widget.onAnswer(false);
      return;
    }

    // Sakot Kham animation
    if (_slotSpecs.any((s) => s.role == _SlotRole.initial)) {
      if (mounted) {
        setState(() => _highlightedRoles = const {_SlotRole.initial});
      }
      await Future.delayed(const Duration(milliseconds: 600));
    }

    if (mounted) {
      setState(() => _highlightedRoles = const {
            _SlotRole.vowelLeft,
            _SlotRole.vowelTop,
            _SlotRole.vowelBottom,
            _SlotRole.vowelRight,
            _SlotRole.finalConsonant,
          });
    }
    await Future.delayed(const Duration(milliseconds: 600));

    if (_slotSpecs.any((s) => s.role == _SlotRole.tone)) {
      if (mounted) {
        setState(() => _highlightedRoles = const {_SlotRole.tone});
      }
      await Future.delayed(const Duration(milliseconds: 600));
    }

    if (mounted) setState(() => _highlightedRoles = const {});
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

  String get _currentAssembledSyllable {
    if (_slotSpecs.isEmpty) return '';
    if (_slotSpecs.every((s) => s.placedChar == s.expectedChar) &&
        _targetSyllable.rawSyllable.isNotEmpty) {
      return _targetSyllable.rawSyllable;
    }
    final buf = StringBuffer();
    for (int col = 0; col < _baseColumnCount; col++) {
      final colSlots = _slotSpecs.where((s) => s.columnIndex == col).toList();
      final base = colSlots.where((s) => s.rowTier == 0).firstOrNull;
      final down = colSlots.where((s) => s.rowTier == -1).firstOrNull;
      final up1 = colSlots.where((s) => s.rowTier == 1).firstOrNull;
      final up2 = colSlots.where((s) => s.rowTier == 2).firstOrNull;

      if (base?.placedChar != null) buf.write(base!.placedChar);
      if (down?.placedChar != null) buf.write(down!.placedChar);
      if (up1?.placedChar != null) buf.write(up1!.placedChar);
      if (up2?.placedChar != null) buf.write(up2!.placedChar);
    }
    return buf.toString();
  }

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
        final availWidth = constraints.maxWidth.isFinite
            ? (constraints.maxWidth - 32.0).clamp(160.0, 600.0)
            : 328.0;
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
                        '(${(widget.explicitSyllable == null && widget.word!.parsedSyllables.isEmpty) ? AppTexts.wordPhonetic(lang, widget.word!) : (_targetSyllable.transcribedSyllable.isNotEmpty ? _targetSyllable.transcribedFor(lang) : AppTexts.wordPhonetic(lang, widget.word!))})',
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
                _buildSpatialCompass(availWidth),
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

  Widget _buildSpatialCompass(double availWidth) {
    final lang = ref.watch(languageProvider);
    final cols = _baseColumnCount.clamp(1, 12);
    final gap = cols >= 5 ? 6.0 : 8.0;
    final slotSize =
        ((availWidth - gap * (cols - 1)) / cols).floorToDouble().clamp(32.0, 60.0);

    final tiers = [2, 1, 0, -1]
        .where((tier) => _slotSpecs.any((s) => s.rowTier == tier))
        .toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int idx = 0; idx < tiers.length; idx++) ...[
          if (idx > 0) const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int col = 0; col < _baseColumnCount; col++) ...[
                if (col > 0) SizedBox(width: gap),
                _buildTierCell(tiers[idx], col, slotSize, lang),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildTierCell(int tier, int col, double slotSize, String lang) {
    final slot = _slotSpecs
        .where((s) => s.rowTier == tier && s.columnIndex == col)
        .firstOrNull;
    if (slot == null) {
      return SizedBox(width: slotSize);
    }
    return _buildSlot(slot, slotSize, lang);
  }

  Color _colorForRole(_SlotRole role) {
    switch (role) {
      case _SlotRole.initial:
        return context.thaiColors.midClass;
      case _SlotRole.vowelLeft:
      case _SlotRole.vowelTop:
      case _SlotRole.vowelBottom:
      case _SlotRole.vowelRight:
        return context.thaiColors.lowClass;
      case _SlotRole.finalConsonant:
        return context.thaiColors.liveSyllable;
      case _SlotRole.tone:
        return context.colorScheme.tertiary;
    }
  }

  String _labelForRole(_SlotRole role, String lang) {
    switch (role) {
      case _SlotRole.initial:
        return AppTexts.syllableSlotInitial(lang);
      case _SlotRole.vowelLeft:
      case _SlotRole.vowelTop:
      case _SlotRole.vowelBottom:
      case _SlotRole.vowelRight:
        return AppTexts.syllableSlotVowel(lang);
      case _SlotRole.finalConsonant:
        return AppTexts.syllableSlotFinal(lang);
      case _SlotRole.tone:
        return AppTexts.syllableSlotTone(lang);
    }
  }

  Widget _buildSlot(_SyllableSlotSpec slot, double slotSize, String lang) {
    final color = _colorForRole(slot.role);
    final label = _labelForRole(slot.role, lang);
    final isHighlighted = _highlightedRoles.contains(slot.role);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final emptySlotBg = isDark
        ? context.colorScheme.surfaceContainerHighest
        : context.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5);
    final borderColor =
        isHighlighted ? context.thaiColors.wrongBorder : color;
    final fontSize = slotSize >= 56 ? 28.0 : 23.0;

    return DragTarget<String>(
      key: Key(slot.keyName),
      onAcceptWithDetails: (details) {
        if (slot.isLocked || _isShowingFeedback) return;
        setState(() {
          if (slot.placedChar != null) {
            _availablePieces.add(slot.placedChar!);
          }
          slot.placedChar = details.data;
          _availablePieces.remove(details.data);
        });
      },
      builder: (context, candidateData, rejectedData) {
        final placedValue = slot.placedChar;
        return SizedBox(
          width: slotSize,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: slotSize,
                height: slotSize,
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
                        onTap: (slot.isLocked || _isShowingFeedback)
                            ? null
                            : () {
                                setState(() {
                                  final p = slot.placedChar;
                                  if (p != null) {
                                    _availablePieces.add(p);
                                    slot.placedChar = null;
                                  }
                                });
                              },
                        child: AnimatedScale(
                          scale: isHighlighted ? 1.2 : 1.0,
                          duration: const Duration(milliseconds: 300),
                          child: Text(placedValue,
                              style: TextStyle(
                                  fontSize: fontSize,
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
                            fontSize: fontSize - 4)),
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: 14,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(fontSize: 10, color: color),
                  ),
                ),
              ),
            ],
          ),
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
