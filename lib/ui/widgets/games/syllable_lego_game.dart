import 'package:flutter/material.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/models/word_extension.dart';
import 'package:thajcina/data/models/syllable_breakdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/app_settings_service.dart';

class SyllableLegoGame extends ConsumerStatefulWidget {
  final Word? word;
  final SyllableBreakdown? explicitSyllable;
  final Function(bool) onAnswer;

  const SyllableLegoGame(
      {super.key, this.word, this.explicitSyllable, required this.onAnswer});

  @override
  ConsumerState<SyllableLegoGame> createState() => _SyllableLegoGameState();
}

class _SyllableLegoGameState extends ConsumerState<SyllableLegoGame> {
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
          transcribedSyllable: widget.word!.skph.isNotEmpty ? widget.word!.skph : widget.word!.czph,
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

    _availablePieces.shuffle();
  }

  void _checkAnswer() {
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

    widget.onAnswer(correct);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('Zostav slabiku!',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (widget.word != null)
          Text(
              'Ako sa píše: ${widget.word!.sk.isNotEmpty ? widget.word!.sk : widget.word!.cz}?',
              style: const TextStyle(fontSize: 18, color: Colors.grey)),
        if ((ref.watch(appSettingsStateProvider).value?.showPhoneticsInGames ?? true) && widget.word != null)
          Text('(${widget.word!.skph.isNotEmpty ? widget.word!.skph : widget.word!.czph})',
              style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic)),
        const Spacer(),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildSlot('initial', 'Začiatočná', Colors.blue),
            const SizedBox(width: 8),
            _buildSlot('vowel', 'Samohláska', Colors.orange),
            const SizedBox(width: 8),
            _buildSlot('final', 'Koncová', Colors.green),
            const SizedBox(width: 8),
            _buildSlot('tone', 'Tón', Colors.purple),
          ],
        ),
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
        ElevatedButton(
          onPressed: _checkAnswer,
          child: const Text('Skontrolovať'),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildSlot(String type, String label, Color color) {
    return DragTarget<String>(
      onAcceptWithDetails: (details) {
        setState(() {
          _slots[type] = details.data;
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
                    : Theme.of(context).brightness == Brightness.dark ? Colors.grey.shade800 : Colors.grey.shade200,
                border: Border.all(
                    color:
                        candidateData.isNotEmpty ? color : Colors.grey.withValues(alpha: 0.3),
                    width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: placedValue != null
                  ? GestureDetector(
                      onTap: () => setState(() => _slots[type] = null),
                      child: Text(placedValue,
                          style: TextStyle(
                              fontSize: 28,
                              color: color,
                              fontWeight: FontWeight.bold)),
                    )
                  : Text('?',
                      style:
                          TextStyle(color: Colors.grey.withValues(alpha: 0.5), fontSize: 24)),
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
