import 'package:flutter/material.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/widgets/tone_rule_matrix_widget.dart';

class ToneRuleCalculatorInteractiveWidget extends StatefulWidget {
  final Function(String toneName, String ruleRationale)? onToneCalculated;

  const ToneRuleCalculatorInteractiveWidget({
    super.key,
    this.onToneCalculated,
  });

  @override
  State<ToneRuleCalculatorInteractiveWidget> createState() =>
      _ToneRuleCalculatorInteractiveWidgetState();
}

class _ToneRuleCalculatorInteractiveWidgetState
    extends State<ToneRuleCalculatorInteractiveWidget> {
  ConsonantClass _consonantClass = ConsonantClass.mid;
  VowelLength _vowelLength = VowelLength.long;
  ToneMark _toneMark = ToneMark.none;
  SyllableType _syllableType = SyllableType.live;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateAndNotify();
    });
  }

  void _calculateAndNotify() {
    final tone = calculateTone(
      consonantClass: _consonantClass,
      syllableType: _syllableType,
      vowelLength: _vowelLength,
      toneMark: _toneMark,
    );

    final toneName = tone.name.toUpperCase();
    final rationale = _getRationale(tone);

    if (widget.onToneCalculated != null) {
      widget.onToneCalculated!(toneName, rationale);
    }
  }

  String _getRationale(ThaiTone tone) {
    if (_toneMark != ToneMark.none) {
      return 'Tone Mark Rule: ${_consonantClass.name} class consonant + ${_toneMark.name} mark = ${tone.name} tone.';
    }

    // No tone mark
    if (_syllableType == SyllableType.live) {
      return 'Live Syllable Rule: ${_consonantClass.name} class consonant in a live syllable = ${tone.name} tone.';
    }

    // Dead syllable
    return 'Dead Syllable Rule: ${_consonantClass.name} class consonant + ${_vowelLength.name} vowel in a dead syllable = ${tone.name} tone.';
  }

  Color _getToneColor(ThaiTone tone) {
    switch (tone) {
      case ThaiTone.mid:
        return Colors.green;
      case ThaiTone.low:
        return Colors.blue;
      case ThaiTone.falling:
        return Colors.orange;
      case ThaiTone.high:
        return Colors.red;
      case ThaiTone.rising:
        return Colors.purple;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tone = calculateTone(
      consonantClass: _consonantClass,
      syllableType: _syllableType,
      vowelLength: _vowelLength,
      toneMark: _toneMark,
    );
    final rationale = _getRationale(tone);
    final toneColor = _getToneColor(tone);

    final themeBackground = context.themeBackground;
    final themeSurface = context.themeSurface;
    final themeTextPrimary = context.themeTextPrimary;

    return Container(
      color: themeBackground,
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: themeSurface,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Text(
                      'Resulting Tone',
                      style: TextStyle(
                        color: themeTextPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      decoration: BoxDecoration(
                        color: toneColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: toneColor,
                          width: 2,
                        ),
                      ),
                      child: Text(
                        tone.name.toUpperCase(),
                        style: TextStyle(
                          color: toneColor,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      rationale,
                      style: TextStyle(
                        color: themeTextPrimary,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildSelectorSection(
              title: 'Consonant Class',
              children: [
                _buildChoiceChip<ConsonantClass>(
                  label: 'Mid (กลาง)',
                  value: ConsonantClass.mid,
                  groupValue: _consonantClass,
                  onChanged: (val) {
                    setState(() => _consonantClass = val);
                    _calculateAndNotify();
                  },
                ),
                _buildChoiceChip<ConsonantClass>(
                  label: 'High (สูง)',
                  value: ConsonantClass.high,
                  groupValue: _consonantClass,
                  onChanged: (val) {
                    setState(() => _consonantClass = val);
                    _calculateAndNotify();
                  },
                ),
                _buildChoiceChip<ConsonantClass>(
                  label: 'Low (ต่ำ)',
                  value: ConsonantClass.low,
                  groupValue: _consonantClass,
                  onChanged: (val) {
                    setState(() => _consonantClass = val);
                    _calculateAndNotify();
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSelectorSection(
              title: 'Vowel Length',
              children: [
                _buildChoiceChip<VowelLength>(
                  label: 'Short (สั้น)',
                  value: VowelLength.short,
                  groupValue: _vowelLength,
                  onChanged: (val) {
                    setState(() => _vowelLength = val);
                    _calculateAndNotify();
                  },
                ),
                _buildChoiceChip<VowelLength>(
                  label: 'Long (ยาว)',
                  value: VowelLength.long,
                  groupValue: _vowelLength,
                  onChanged: (val) {
                    setState(() => _vowelLength = val);
                    _calculateAndNotify();
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSelectorSection(
              title: 'Tone Mark',
              children: [
                _buildChoiceChip<ToneMark>(
                  label: 'None',
                  value: ToneMark.none,
                  groupValue: _toneMark,
                  onChanged: (val) {
                    setState(() => _toneMark = val);
                    _calculateAndNotify();
                  },
                ),
                _buildChoiceChip<ToneMark>(
                  label: 'Mai Ek (่)',
                  value: ToneMark.maiEk,
                  groupValue: _toneMark,
                  onChanged: (val) {
                    setState(() => _toneMark = val);
                    _calculateAndNotify();
                  },
                ),
                _buildChoiceChip<ToneMark>(
                  label: 'Mai Tho (้)',
                  value: ToneMark.maiTho,
                  groupValue: _toneMark,
                  onChanged: (val) {
                    setState(() => _toneMark = val);
                    _calculateAndNotify();
                  },
                ),
                _buildChoiceChip<ToneMark>(
                  label: 'Mai Tri (๊)',
                  value: ToneMark.maiTri,
                  groupValue: _toneMark,
                  onChanged: (val) {
                    setState(() => _toneMark = val);
                    _calculateAndNotify();
                  },
                ),
                _buildChoiceChip<ToneMark>(
                  label: 'Mai Chattawa (๋)',
                  value: ToneMark.maiChattawa,
                  groupValue: _toneMark,
                  onChanged: (val) {
                    setState(() => _toneMark = val);
                    _calculateAndNotify();
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSelectorSection(
              title: 'Syllable Ending',
              children: [
                _buildChoiceChip<SyllableType>(
                  label: 'Live (คำเป็น)',
                  value: SyllableType.live,
                  groupValue: _syllableType,
                  onChanged: (val) {
                    setState(() => _syllableType = val);
                    _calculateAndNotify();
                  },
                ),
                _buildChoiceChip<SyllableType>(
                  label: 'Dead (คำตาย)',
                  value: SyllableType.dead,
                  groupValue: _syllableType,
                  onChanged: (val) {
                    setState(() => _syllableType = val);
                    _calculateAndNotify();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectorSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: context.themeTextPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: children,
        ),
      ],
    );
  }

  Widget _buildChoiceChip<T>({
    required String label,
    required T value,
    required T groupValue,
    required ValueChanged<T> onChanged,
  }) {
    final isSelected = value == groupValue;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          onChanged(value);
        }
      },
      selectedColor: context.themePrimary.withValues(alpha: 0.2),
      labelStyle: TextStyle(
        color: isSelected ? context.themePrimary : context.themeTextPrimary,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }
}
