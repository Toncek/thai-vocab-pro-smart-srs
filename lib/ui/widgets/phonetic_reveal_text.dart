import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/utils/language_helper.dart';

/// A widget that conditionally reveals phonetic text based on the user's
/// phonetic settings and curriculum stage.
///
/// - Visible immediately when `showPhoneticsInGames && stage < 3`.
/// - Hidden when `!showPhoneticsInGames && !allowPeekWhenDisabled`.
/// - Rendered as an `ActionChip(key: Key('phonetic_peek_button'))` with
///   `AppTexts.tapToPeekHint(lang)` that reveals the phonetic text on tap
///   when `stage >= 3` or (`!showPhoneticsInGames && allowPeekWhenDisabled`).
class PhoneticRevealText extends ConsumerStatefulWidget {
  const PhoneticRevealText({
    super.key,
    required this.text,
    required this.stage,
    this.allowPeekWhenDisabled = false,
    this.style,
    this.textAlign,
  });

  final String text;
  final int stage;
  final bool allowPeekWhenDisabled;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  ConsumerState<PhoneticRevealText> createState() => _PhoneticRevealTextState();
}

class _PhoneticRevealTextState extends ConsumerState<PhoneticRevealText> {
  bool _revealed = false;

  @override
  void didUpdateWidget(covariant PhoneticRevealText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text || oldWidget.stage != widget.stage) {
      _revealed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.text.isEmpty) {
      return const SizedBox.shrink();
    }

    final settings = ref.watch(appSettingsStateProvider).value;
    final showPhonetics = settings?.showPhoneticsInGames ?? true;
    final lang = ref.watch(languageProvider);

    if (!showPhonetics && !widget.allowPeekWhenDisabled) {
      return const SizedBox.shrink();
    }

    if (showPhonetics && widget.stage < 3) {
      return Text(
        widget.text,
        style: widget.style,
        textAlign: widget.textAlign,
      );
    }

    if (_revealed) {
      return Text(
        widget.text,
        style: widget.style,
        textAlign: widget.textAlign,
      );
    }

    return ActionChip(
      key: const Key('phonetic_peek_button'),
      label: Text(AppTexts.tapToPeekHint(lang)),
      onPressed: () {
        setState(() {
          _revealed = true;
        });
      },
    );
  }
}
