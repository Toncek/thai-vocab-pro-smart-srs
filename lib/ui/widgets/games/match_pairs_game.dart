import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/services/language_provider.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/script_curriculum_service.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';

class MatchPairsGame extends ConsumerStatefulWidget {
  final Word word;
  final List<Word> chapterWords;
  final Function(bool) onAnswer;

  const MatchPairsGame(
      {super.key,
      required this.word,
      required this.chapterWords,
      required this.onAnswer});

  @override
  ConsumerState<MatchPairsGame> createState() => _MatchPairsGameState();
}

class _MatchPairsGameState extends ConsumerState<MatchPairsGame>
    with SingleTickerProviderStateMixin {
  late List<String> _thaiCards;
  late List<String> _localCards;

  String? _selectedThai;
  String? _selectedLocal;

  final Set<String> _matchedPairs = {};
  String? _mismatchThai;
  String? _mismatchLocal;
  late AnimationController _shakeController;
  bool _phoneticRevealed = false;

  int get _stage =>
      ScriptCurriculumService.stageForChapter(widget.word.chapterId);
  bool get _showPhonetics =>
      ref.watch(appSettingsStateProvider).value?.showPhoneticsInGames ?? true;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _setupGame();
  }

  @override
  void didUpdateWidget(covariant MatchPairsGame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.word.id != oldWidget.word.id) {
      _matchedPairs.clear();
      _selectedThai = null;
      _selectedLocal = null;
      _mismatchThai = null;
      _mismatchLocal = null;
      _phoneticRevealed = false;
      _setupGame();
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _setupGame() {
    final t1 = widget.word.th;
    final l1 = AppTexts.primaryText(ref.read(languageProvider), widget.word.sk,
        widget.word.cz, widget.word.en);

    _thaiCards = [t1];
    _localCards = [l1];

    final Set<String> usedThai = {t1};
    final Set<String> usedLocal = {l1};

    final distractors =
        widget.chapterWords.where((w) => w.id != widget.word.id).toList();

    // Prefer words with th.length <= 18 first
    var preferredDistractors =
        distractors.where((w) => w.th.length <= 18).toList();
    preferredDistractors.shuffle();

    var otherDistractors = distractors.where((w) => w.th.length > 18).toList();
    otherDistractors.shuffle();

    final allDistractors = preferredDistractors + otherDistractors;

    for (var w in allDistractors) {
      if (_thaiCards.length >= 4) break;

      final localWord =
          AppTexts.primaryText(ref.read(languageProvider), w.sk, w.cz, w.en);
      if (!usedThai.contains(w.th) && !usedLocal.contains(localWord)) {
        usedThai.add(w.th);
        usedLocal.add(localWord);
        _thaiCards.add(w.th);
        _localCards.add(localWord);
      }
    }

    _thaiCards.shuffle();
    _localCards.shuffle();
  }

  void _onThaiSelected(String text) {
    if (_matchedPairs.contains(text)) return;
    ref.read(ttsServiceProvider).speak(text);
    setState(() {
      _selectedThai = text;
      _checkMatch();
    });
  }

  void _onLocalSelected(String text) {
    if (_matchedPairs.contains(text)) return;
    setState(() {
      _selectedLocal = text;
      _checkMatch();
    });
  }

  void _checkMatch() {
    if (_selectedThai != null && _selectedLocal != null) {
      final t1 = widget.word.th;
      final l1 = AppTexts.primaryText(ref.read(languageProvider),
          widget.word.sk, widget.word.cz, widget.word.en);

      bool isMatch = false;
      if (_selectedThai == t1 && _selectedLocal == l1) {
        isMatch = true;
      } else {
        // check if they match in chapterWords
        final matchedWord = widget.chapterWords.firstWhere(
          (w) => w.th == _selectedThai,
          orElse: () => widget.word, // fallback
        );
        if (matchedWord.id != widget.word.id) {
          final localMatched = AppTexts.primaryText(ref.read(languageProvider),
              matchedWord.sk, matchedWord.cz, matchedWord.en);
          if (localMatched == _selectedLocal) {
            isMatch = true;
          }
        }
      }

      if (isMatch) {
        _matchedPairs.add(_selectedThai!);
        _matchedPairs.add(_selectedLocal!);
        _selectedThai = null;
        _selectedLocal = null;

        if (_matchedPairs.length == _thaiCards.length * 2) {
          Future.delayed(const Duration(milliseconds: 500), () {
            widget.onAnswer(true); // Don't fail the user, let them complete it.
          });
        }
      } else {
        _mismatchThai = _selectedThai;
        _mismatchLocal = _selectedLocal;
        _shakeController.forward(from: 0).then((_) {
          if (mounted) {
            setState(() {
              _mismatchThai = null;
              _mismatchLocal = null;
              _selectedThai = null;
              _selectedLocal = null;
            });
          }
        });
      }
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
                  AppTexts.matchPairsTitle(lang),
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                if (_showPhonetics && _stage >= 3 && !_phoneticRevealed) ...[
                  const SizedBox(height: 12),
                  ActionChip(
                    key: const Key('phonetic_peek_button'),
                    label: Text(AppTexts.tapToPeekHint(lang)),
                    onPressed: () => setState(() => _phoneticRevealed = true),
                  ),
                  const SizedBox(height: 8),
                ] else ...[
                  const SizedBox(height: 20),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Wrap(
                        runSpacing: 12,
                        children: _thaiCards
                            .map((th) =>
                                _buildCard(th, _selectedThai == th, true, lang))
                            .toList(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Wrap(
                        runSpacing: 12,
                        children: _localCards
                            .map((loc) => _buildCard(
                                loc, _selectedLocal == loc, false, lang))
                            .toList(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  String _getPhonetic(String thaiText, String lang) {
    if (thaiText == widget.word.th) {
      return AppTexts.wordPhonetic(lang, widget.word);
    }
    try {
      final w = widget.chapterWords.firstWhere((w) => w.th == thaiText);
      return AppTexts.wordPhonetic(lang, w);
    } catch (_) {
      return '';
    }
  }

  Widget _buildCard(String text, bool isSelected, bool isThai, String lang) {
    final isMatched = _matchedPairs.contains(text);
    final isMismatch = isThai ? _mismatchThai == text : _mismatchLocal == text;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = Theme.of(context).colorScheme.surface;

    Color bgColor = surfaceColor;
    Color borderColor =
        isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1);
    Color bottomBorderColor =
        isDark ? const Color(0xFF1E293B) : const Color(0xFF94A3B8);

    if (isMatched) {
      bgColor = context.thaiColors.correctBg;
      borderColor = context.thaiColors.correctBorder;
      bottomBorderColor = context.thaiColors.correctBorder;
    } else if (isMismatch) {
      bgColor = context.thaiColors.wrongBg;
      borderColor = context.thaiColors.wrongBorder;
      bottomBorderColor = context.thaiColors.wrongBorder;
    } else if (isSelected) {
      // Blend with opaque surface so the bottom BoxShadow never bleeds through.
      bgColor = Color.alphaBlend(
        context.themePrimary.withValues(alpha: isDark ? 0.30 : 0.14),
        surfaceColor,
      );
      borderColor = isDark ? const Color(0xFF5EEAD4) : context.themePrimary;
      bottomBorderColor =
          isDark ? const Color(0xFF0F766E) : context.themePrimary;
    }

    final Color selectedFg =
        isDark ? const Color(0xFFF0FDFA) : const Color(0xFF0F766E);
    final Color selectedPhoneticFg =
        isDark ? const Color(0xFF99F6E4) : const Color(0xFF115E59);

    Widget cardContent = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 72),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 2.0 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: (isMatched || isMismatch) ? borderColor : bottomBorderColor,
              offset: const Offset(0, 2.5),
              blurRadius: 0,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: isThai ? (text.length > 12 ? 16 : 20) : 16,
                      height: isThai ? 1.4 : null,
                      fontWeight: FontWeight.bold,
                      color: isMatched
                          ? context.thaiColors.correctFg
                          : (isMismatch
                              ? context.thaiColors.wrongFg
                              : (isSelected
                                  ? selectedFg
                                  : (Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.color ??
                                      context.themeTextPrimary))),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                if (isMatched) ...[
                  const SizedBox(width: 6),
                  Icon(Icons.check_circle,
                      size: 16, color: context.thaiColors.correctFg),
                ],
              ],
            ),
            if (isThai &&
                _showPhonetics &&
                (_stage < 3 || _phoneticRevealed)) ...[
              const SizedBox(height: 4),
              Text(
                _getPhonetic(text, lang),
                style: TextStyle(
                  fontSize: 12,
                  color: isMatched
                      ? context.thaiColors.correctFg
                      : (isMismatch
                          ? context.thaiColors.wrongFg
                          : (isSelected
                              ? selectedPhoneticFg
                              : (isDark
                                  ? const Color(0xFF5EEAD4)
                                  : context.themePrimary))),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );

    if (isMismatch) {
      cardContent = AnimatedBuilder(
        animation: _shakeController,
        builder: (context, child) {
          final shakeValue = sin(_shakeController.value * pi * 4) * 6;
          return Transform.translate(
            offset: Offset(shakeValue, 0),
            child: child,
          );
        },
        child: cardContent,
      );
    }

    return GestureDetector(
      onTap: isMatched
          ? (isThai ? () => ref.read(ttsServiceProvider).speak(text) : null)
          : ((isThai && _selectedThai != null && _selectedThai != text) ||
                  (!isThai && _selectedLocal != null && _selectedLocal != text)
              ? null
              : () => isThai ? _onThaiSelected(text) : _onLocalSelected(text)),
      child: cardContent,
    );
  }
}
