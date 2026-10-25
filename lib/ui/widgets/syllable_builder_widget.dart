import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/data/models/syllable_breakdown.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';

class SyllableBuilderWidget extends ConsumerStatefulWidget {
  const SyllableBuilderWidget({
    required this.syllable,
    required this.onComplete,
    super.key,
  });

  final SyllableBreakdown syllable;
  final VoidCallback onComplete;

  @override
  ConsumerState<SyllableBuilderWidget> createState() =>
      _SyllableBuilderWidgetState();
}

class _SyllableBuilderWidgetState extends ConsumerState<SyllableBuilderWidget> {
  bool _isComplete = false;

  void _finish() {
    setState(() {
      _isComplete = true;
    });
    ref.read(ttsServiceProvider).speak(widget.syllable.rawSyllable);
    Future.delayed(const Duration(milliseconds: 1500), widget.onComplete);
  }

  @override
  Widget build(BuildContext context) {
    // A simplified placeholder game for the Lego builder
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.themeSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.themeTextSecondary.withOpacity(0.2)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Poskladaj slabiku: ${widget.syllable.transcribedSyllable}',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: context.themeTextPrimary,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.syllable.initialConsonant.isNotEmpty)
                _DraggableTile(text: widget.syllable.initialConsonant),
              const SizedBox(width: 8),
              if (widget.syllable.vowelPattern.isNotEmpty)
                _DraggableTile(text: widget.syllable.vowelPattern),
              const SizedBox(width: 8),
              if (widget.syllable.finalConsonant.isNotEmpty)
                _DraggableTile(text: widget.syllable.finalConsonant),
            ],
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _isComplete ? null : _finish,
            child: const Text('Skontrolovať'),
          ),
          if (_isComplete) ...[
            const SizedBox(height: 16),
            Image.asset(
              'assets/mascot/bow.png',
              width: 60,
              height: 60,
            ),
          ],
        ],
      ),
    );
  }
}

class _DraggableTile extends StatelessWidget {
  final String text;

  const _DraggableTile({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.themePrimary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: context.themePrimary),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 18,
          color: context.themePrimary,
        ),
      ),
    );
  }
}
