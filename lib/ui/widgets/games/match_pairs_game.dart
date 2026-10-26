import 'package:flutter/material.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/tts_service.dart';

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

class _MatchPairsGameState extends ConsumerState<MatchPairsGame> {
  late List<String> _thaiCards;
  late List<String> _localCards;

  String? _selectedThai;
  String? _selectedLocal;

  final Set<String> _matchedPairs = {};
  int _mistakes = 0;

  @override
  void initState() {
    super.initState();
    _setupGame();
  }

  @override
  void didUpdateWidget(covariant MatchPairsGame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.word.id != oldWidget.word.id) {
      _matchedPairs.clear();
      _mistakes = 0;
      _selectedThai = null;
      _selectedLocal = null;
      _setupGame();
    }
  }

  void _setupGame() {
    final t1 = widget.word.th;
    final l1 = widget.word.sk.isNotEmpty ? widget.word.sk : widget.word.cz;

    _thaiCards = [t1];
    _localCards = [l1];

    // Instead of taking random 4, we want to only take words that are ACTUALLY part of this lesson batch.
    // The lesson batch is always 4 words. We use chapterWords passed down (which is the full chapter).
    // The GameLessonScreen now can pass the specific words if needed, but since it doesn't,
    // let's limit the distractors to just 3 more items (to make total of 4 pairs).

    final distractors =
        widget.chapterWords.where((w) => w.id != widget.word.id).toList();
    distractors.shuffle();

    final toAdd = distractors.take(3).toList();
    for (var w in toAdd) {
      _thaiCards.add(w.th);
      _localCards.add(w.sk.isNotEmpty ? w.sk : w.cz);
    }

    // Fill if not enough (in small chapters)
    while (_thaiCards.length < 4) {
      _thaiCards.add('หลอก${_thaiCards.length}');
      _localCards.add('Falošná ${_localCards.length}');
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
      final l1 = widget.word.sk.isNotEmpty ? widget.word.sk : widget.word.cz;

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
          final localMatched =
              matchedWord.sk.isNotEmpty ? matchedWord.sk : matchedWord.cz;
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

        // Since we have 4 pairs, the length of _matchedPairs will be 8 when completed.
        if (_matchedPairs.length == 8) {
          Future.delayed(const Duration(milliseconds: 500), () {
            widget.onAnswer(true); // Don't fail the user, let them complete it.
          });
        }
      } else {
        _mistakes++;
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) {
            setState(() {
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
    return Column(
      children: [
        const Text('Spoj dvojice!',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: _thaiCards
                      .map((th) => _buildCard(th, _selectedThai == th, true))
                      .toList(),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: _localCards
                      .map((loc) =>
                          _buildCard(loc, _selectedLocal == loc, false))
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getPhonetic(String thaiText) {
    if (thaiText == widget.word.th)
      return widget.word.skph.isNotEmpty ? widget.word.skph : widget.word.czph;
    try {
      final w = widget.chapterWords.firstWhere((w) => w.th == thaiText);
      return w.skph.isNotEmpty ? w.skph : w.czph;
    } catch (_) {
      return '';
    }
  }

  Widget _buildCard(String text, bool isSelected, bool isThai) {
    final isMatched = _matchedPairs.contains(text);

    if (isMatched) {
      return const SizedBox(height: 60);
    }

    return GestureDetector(
      onTap: () => isThai ? _onThaiSelected(text) : _onLocalSelected(text),
      child: Container(
        height: 60,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.blue.withValues(alpha: 0.2)
              : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: isSelected ? Colors.blue : Colors.grey.shade400, width: 2),
          boxShadow: [
            if (!isSelected)
              const BoxShadow(
                  color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              text,
              style: TextStyle(
                fontSize: isThai ? 24 : 16,
                fontWeight: FontWeight.bold,
                color: isSelected
                    ? Colors.blue
                    : Theme.of(context).textTheme.bodyLarge?.color,
              ),
              textAlign: TextAlign.center,
            ),
            if (isThai &&
                (ref
                        .watch(appSettingsStateProvider)
                        .value
                        ?.showPhoneticsInGames ??
                    true)) ...[
              const SizedBox(height: 2),
              Text(
                _getPhonetic(text),
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected ? Colors.blue.shade600 : Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
