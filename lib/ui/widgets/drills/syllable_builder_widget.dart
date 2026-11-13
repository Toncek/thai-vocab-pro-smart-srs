import 'package:flutter/material.dart';

enum SlotType { initialConsonant, vowel, finalConsonant, toneMark }

class SyllableSlot {
  final SlotType type;
  String? tile;

  SyllableSlot({required this.type, this.tile});
}

class SyllableBuilderWidget extends StatefulWidget {
  final List<String> availableTiles;
  final String targetWord;
  final void Function(bool isCorrect) onWordCompleted;

  const SyllableBuilderWidget({
    super.key,
    required this.availableTiles,
    required this.targetWord,
    required this.onWordCompleted,
  });

  @override
  State<SyllableBuilderWidget> createState() => _SyllableBuilderWidgetState();
}

class _SyllableBuilderWidgetState extends State<SyllableBuilderWidget> {
  late List<SyllableSlot> slots;
  late List<String> remainingTiles;

  @override
  void initState() {
    super.initState();
    _initGame();
  }

  void _initGame() {
    slots = [
      SyllableSlot(type: SlotType.initialConsonant),
      SyllableSlot(type: SlotType.vowel),
      SyllableSlot(type: SlotType.finalConsonant),
      SyllableSlot(type: SlotType.toneMark),
    ];
    remainingTiles = List.from(widget.availableTiles);
  }

  void _reset() {
    setState(() {
      _initGame();
    });
  }

  String? selectedTile;

  void _onTileTapped(String tile) {
    setState(() {
      selectedTile = tile == selectedTile ? null : tile;
    });
  }

  void _onSlotTapped(SyllableSlot slot) {
    if (selectedTile != null) {
      setState(() {
        if (slot.tile != null) {
          remainingTiles.add(slot.tile!);
        }
        slot.tile = selectedTile;
        remainingTiles.remove(selectedTile);
        selectedTile = null;
      });
      _checkCompletion();
    } else if (slot.tile != null) {
      setState(() {
        remainingTiles.add(slot.tile!);
        slot.tile = null;
      });
    }
  }

  void _checkCompletion() {
    if (slots.every((s) => s.tile != null) || remainingTiles.isEmpty) {
      // Build the string based on Thai visual order:
      // Left vowel (if any), Initial Consonant, Top/Bottom Vowel, Tone Mark, Final Consonant, Right Vowel.
      // But for simplicity of validation and typical Thai spelling order,
      // let's assume we can just check if the components match the target word.
      // Actually, if we just assemble them in visual order:
      String assembled = '';

      String? initial =
          slots.firstWhere((s) => s.type == SlotType.initialConsonant).tile;
      String? vowel = slots.firstWhere((s) => s.type == SlotType.vowel).tile;
      String? finalCons =
          slots.firstWhere((s) => s.type == SlotType.finalConsonant).tile;
      String? tone = slots.firstWhere((s) => s.type == SlotType.toneMark).tile;

      // Basic heuristic for visual string assembly for Thai
      // If vowel has left part (เ, แ, โ, ใ, ไ), it goes before initial consonant
      bool isLeftVowel =
          vowel != null && ['เ', 'แ', 'โ', 'ใ', 'ไ'].contains(vowel);

      if (isLeftVowel) {
        assembled += vowel;
        assembled += initial ?? '';
        assembled += tone ?? '';
        assembled += finalCons ?? '';
      } else {
        assembled += initial ?? '';
        // Some vowels like -ะ, -า go after, -ิ, -ี, -ึ, -ื go top, -ุ, -ู go bottom.
        // Visually they are typed after the consonant in Thai input.
        // Tone marks are typed after the consonant or top/bottom vowel.
        assembled += vowel ?? '';
        assembled += tone ?? '';
        assembled += finalCons ?? '';
      }

      bool isCorrect = assembled == widget.targetWord;
      widget.onWordCompleted(isCorrect);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Slots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: slots.map((s) => _buildSlot(s)).toList(),
        ),
        const SizedBox(height: 20),
        // Tiles
        Wrap(
          spacing: 8,
          children: remainingTiles.map((t) => _buildTile(t)).toList(),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: _reset,
          child: const Text('Reset'),
        ),
      ],
    );
  }

  Widget _buildSlot(SyllableSlot slot) {
    return GestureDetector(
      onTap: () => _onSlotTapped(slot),
      child: Container(
        margin: const EdgeInsets.all(4),
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(slot.tile ?? slot.type.name.substring(0, 1).toUpperCase()),
      ),
    );
  }

  Widget _buildTile(String tile) {
    final isSelected = tile == selectedTile;
    return GestureDetector(
      onTap: () => _onTileTapped(tile),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.blue.withValues(alpha: 0.2),
          border: isSelected
              ? Border.all(color: Colors.blueAccent, width: 2)
              : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          tile,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }
}
