import 'package:flutter/material.dart';

enum ToneContour { mid, low, falling, high, rising }

class ToneMinimalPair {
  final String word;
  final ToneContour tone;
  final String romanization;
  final String meaningEn;
  final String meaningSk;

  const ToneMinimalPair({
    required this.word,
    required this.tone,
    required this.romanization,
    required this.meaningEn,
    required this.meaningSk,
  });
}

class TonePracticeCard extends StatelessWidget {
  final List<ToneMinimalPair> pairs;
  final Function(String) onPlayWord;
  final Function(String) onSelectWord;

  const TonePracticeCard({
    super.key,
    required this.pairs,
    required this.onPlayWord,
    required this.onSelectWord,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: pairs.map((pair) => _buildPairRow(context, pair)).toList(),
        ),
      ),
    );
  }

  Widget _buildPairRow(BuildContext context, ToneMinimalPair pair) {
    return ListTile(
      leading: _buildToneIcon(pair.tone),
      title: Text(
        pair.word,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${_getToneName(pair.tone)} - ${pair.romanization}'),
          Text('${pair.meaningEn} / ${pair.meaningSk}'),
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.play_circle_outline),
        onPressed: () => onPlayWord(pair.word),
      ),
      onTap: () => onSelectWord(pair.word),
    );
  }

  String _getToneName(ToneContour tone) {
    switch (tone) {
      case ToneContour.mid:
        return 'Mid';
      case ToneContour.low:
        return 'Low';
      case ToneContour.falling:
        return 'Falling';
      case ToneContour.high:
        return 'High';
      case ToneContour.rising:
        return 'Rising';
    }
  }

  Widget _buildToneIcon(ToneContour tone) {
    IconData iconData;
    Color color;

    switch (tone) {
      case ToneContour.mid:
        iconData = Icons.horizontal_rule;
        color = Colors.green;
        break;
      case ToneContour.low:
        iconData = Icons.trending_down;
        color = Colors.blue;
        break;
      case ToneContour.falling:
        iconData = Icons.turn_right;
        color = Colors.orange;
        break;
      case ToneContour.high:
        iconData = Icons.trending_up;
        color = Colors.red;
        break;
      case ToneContour.rising:
        iconData = Icons.call_made;
        color = Colors.purple;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(iconData, color: color),
    );
  }
}
