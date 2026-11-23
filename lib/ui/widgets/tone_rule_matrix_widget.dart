import 'package:flutter/material.dart';
import 'package:thajcina/utils/language_helper.dart';

enum ConsonantClass { high, mid, low }

enum SyllableType { live, dead }

enum VowelLength { short, long }

enum ToneMark { none, maiEk, maiTho, maiTri, maiChattawa }

enum ThaiTone { mid, low, falling, high, rising }

ThaiTone calculateTone({
  required ConsonantClass consonantClass,
  required SyllableType syllableType,
  required VowelLength vowelLength,
  required ToneMark toneMark,
}) {
  if (toneMark != ToneMark.none) {
    if (consonantClass == ConsonantClass.mid) {
      switch (toneMark) {
        case ToneMark.maiEk:
          return ThaiTone.low;
        case ToneMark.maiTho:
          return ThaiTone.falling;
        case ToneMark.maiTri:
          return ThaiTone.high;
        case ToneMark.maiChattawa:
          return ThaiTone.rising;
        default:
          break;
      }
    } else if (consonantClass == ConsonantClass.high) {
      switch (toneMark) {
        case ToneMark.maiEk:
          return ThaiTone.low;
        case ToneMark.maiTho:
          return ThaiTone.falling;
        default:
          break; // mai tri and mai chattawa are not typically used
      }
    } else if (consonantClass == ConsonantClass.low) {
      switch (toneMark) {
        case ToneMark.maiEk:
          return ThaiTone.falling;
        case ToneMark.maiTho:
          return ThaiTone.high;
        default:
          break; // mai tri and mai chattawa are not typically used
      }
    }
  }

  // No tone mark
  if (consonantClass == ConsonantClass.mid) {
    if (syllableType == SyllableType.live) return ThaiTone.mid;
    return ThaiTone.low;
  } else if (consonantClass == ConsonantClass.high) {
    if (syllableType == SyllableType.live) return ThaiTone.rising;
    return ThaiTone.low;
  } else if (consonantClass == ConsonantClass.low) {
    if (syllableType == SyllableType.live) return ThaiTone.mid;
    if (vowelLength == VowelLength.short) return ThaiTone.high;
    return ThaiTone.falling;
  }

  return ThaiTone.mid; // Fallback
}

class ToneRuleMatrixWidget extends StatefulWidget {
  final String language;

  const ToneRuleMatrixWidget({super.key, this.language = 'en'});

  @override
  State<ToneRuleMatrixWidget> createState() => _ToneRuleMatrixWidgetState();
}

class _ToneRuleMatrixWidgetState extends State<ToneRuleMatrixWidget> {
  ConsonantClass _consonantClass = ConsonantClass.mid;
  SyllableType _syllableType = SyllableType.live;
  VowelLength _vowelLength = VowelLength.long;
  ToneMark _toneMark = ToneMark.none;

  String _getToneName(ThaiTone tone, String lang) {
    switch (tone) {
      case ThaiTone.mid:
        return AppTexts.toneMid(lang);
      case ThaiTone.low:
        return AppTexts.toneLow(lang);
      case ThaiTone.falling:
        return AppTexts.toneFalling(lang);
      case ThaiTone.high:
        return AppTexts.toneHigh(lang);
      case ThaiTone.rising:
        return AppTexts.toneRising(lang);
    }
  }

  String _getConsonantClassName(ConsonantClass c, String lang) {
    final isEn = AppTexts.isEnglish(lang);
    switch (c) {
      case ConsonantClass.high:
        final label = AppTexts.toneClassHigh(lang);
        return isEn ? label : '$label (High)';
      case ConsonantClass.mid:
        final label = AppTexts.toneClassMid(lang);
        return isEn ? label : '$label (Mid)';
      case ConsonantClass.low:
        final label = AppTexts.toneClassLow(lang);
        return isEn ? label : '$label (Low)';
    }
  }

  String _getSyllableTypeName(SyllableType s, String lang) {
    final isEn = AppTexts.isEnglish(lang);
    switch (s) {
      case SyllableType.live:
        final label = AppTexts.syllableLiveShort(lang);
        return isEn ? label : '$label (Live)';
      case SyllableType.dead:
        final label = AppTexts.syllableDeadShort(lang);
        return isEn ? label : '$label (Dead)';
    }
  }

  String _getVowelLengthName(VowelLength v, String lang) {
    final isEn = AppTexts.isEnglish(lang);
    switch (v) {
      case VowelLength.short:
        final label = AppTexts.vowelShort(lang);
        return isEn ? label : '$label (Short)';
      case VowelLength.long:
        final label = AppTexts.vowelLong(lang);
        return isEn ? label : '$label (Long)';
    }
  }

  String _getToneMarkName(ToneMark t, String lang) {
    final isEn = AppTexts.isEnglish(lang);
    switch (t) {
      case ToneMark.none:
        final label = AppTexts.toneMarkNone(lang);
        return isEn ? label : '$label (None)';
      case ToneMark.maiEk:
        return 'Mai Ek ( ่ )';
      case ToneMark.maiTho:
        return 'Mai Tho ( ้ )';
      case ToneMark.maiTri:
        return 'Mai Tri ( ๊ )';
      case ToneMark.maiChattawa:
        return 'Mai Chattawa ( ๋ )';
    }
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
    final resultTone = calculateTone(
      consonantClass: _consonantClass,
      syllableType: _syllableType,
      vowelLength: _vowelLength,
      toneMark: _toneMark,
    );
    final lang = widget.language;

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppTexts.toneCalculatorTitle(lang),
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),

              // Result Display
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _getToneColor(resultTone).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: _getToneColor(resultTone).withValues(alpha: 0.5)),
                ),
                child: Column(
                  children: [
                    Text(
                      AppTexts.resultingToneLabel(lang),
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _getToneName(resultTone, lang).toUpperCase(),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: _getToneColor(resultTone),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Inputs
              _buildDropdown<ConsonantClass>(
                label: AppTexts.consonantClassLabel(lang),
                value: _consonantClass,
                items: ConsonantClass.values,
                getName: (c) => _getConsonantClassName(c, lang),
                onChanged: (val) => setState(() => _consonantClass = val!),
              ),
              const SizedBox(height: 12),
              _buildDropdown<SyllableType>(
                label: AppTexts.syllableTypeLabel(lang),
                value: _syllableType,
                items: SyllableType.values,
                getName: (s) => _getSyllableTypeName(s, lang),
                onChanged: (val) => setState(() => _syllableType = val!),
              ),
              const SizedBox(height: 12),
              _buildDropdown<VowelLength>(
                label: AppTexts.vowelLengthLabel(lang),
                value: _vowelLength,
                items: VowelLength.values,
                getName: (v) => _getVowelLengthName(v, lang),
                onChanged: (val) => setState(() => _vowelLength = val!),
              ),
              const SizedBox(height: 12),
              _buildDropdown<ToneMark>(
                label: AppTexts.toneMarkLabel(lang),
                value: _toneMark,
                items: ToneMark.values,
                getName: (t) => _getToneMarkName(t, lang),
                onChanged: (val) => setState(() => _toneMark = val!),
              ),
              const SizedBox(height: 24),

              // Reference Matrix
              Text(
                AppTexts.referenceMatrixTitle(lang),
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              _buildReferenceMatrix(lang),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T value,
    required List<T> items,
    required String Function(T) getName,
    required void Function(T?) onChanged,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          flex: 2,
          child:
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        Expanded(
          flex: 3,
          child: DropdownButton<T>(
            isExpanded: true,
            value: value,
            onChanged: onChanged,
            items: items.map((item) {
              return DropdownMenuItem<T>(
                value: item,
                child: Text(getName(item)),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildReferenceMatrix(String lang) {
    final classHeader = AppTexts.matrixClassHeader(lang);
    final live = AppTexts.matrixLiveHeader(lang);
    final deadS = AppTexts.matrixDeadShortHeader(lang);
    final deadL = AppTexts.matrixDeadLongHeader(lang);
    final mid = AppTexts.toneClassMid(lang);
    final high = AppTexts.toneClassHigh(lang);
    final low = AppTexts.toneClassLow(lang);
    final toneMid = AppTexts.toneMid(lang);
    final toneLow = AppTexts.toneLow(lang);
    final toneFalling = AppTexts.toneFalling(lang);
    final toneHigh = AppTexts.toneHigh(lang);
    final toneRising = AppTexts.toneRising(lang);

    TableRow buildRow(
        String header, String r1, String r2, String r3, String r4, String r5) {
      return TableRow(
        children: [
          Padding(
              padding: const EdgeInsets.all(4),
              child: Text(header,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 12))),
          Padding(
              padding: const EdgeInsets.all(4),
              child: Text(r1,
                  style: const TextStyle(fontSize: 12),
                  textAlign: TextAlign.center)),
          Padding(
              padding: const EdgeInsets.all(4),
              child: Text(r2,
                  style: const TextStyle(fontSize: 12),
                  textAlign: TextAlign.center)),
          Padding(
              padding: const EdgeInsets.all(4),
              child: Text(r3,
                  style: const TextStyle(fontSize: 12),
                  textAlign: TextAlign.center)),
          Padding(
              padding: const EdgeInsets.all(4),
              child: Text(r4,
                  style: const TextStyle(fontSize: 12),
                  textAlign: TextAlign.center)),
          Padding(
              padding: const EdgeInsets.all(4),
              child: Text(r5,
                  style: const TextStyle(fontSize: 12),
                  textAlign: TextAlign.center)),
        ],
      );
    }

    return Table(
      border: TableBorder.all(color: Colors.grey.shade300),
      columnWidths: const {
        0: FlexColumnWidth(1.5),
        1: FlexColumnWidth(1),
        2: FlexColumnWidth(1),
        3: FlexColumnWidth(1),
        4: FlexColumnWidth(1),
        5: FlexColumnWidth(1),
      },
      children: [
        TableRow(
          decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.2)),
          children: [
            Padding(
                padding: const EdgeInsets.all(4),
                child: Text(classHeader,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 12))),
            Padding(
                padding: const EdgeInsets.all(4),
                child: Text(live,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 12),
                    textAlign: TextAlign.center)),
            Padding(
                padding: const EdgeInsets.all(4),
                child: Text(deadS,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 12),
                    textAlign: TextAlign.center)),
            Padding(
                padding: const EdgeInsets.all(4),
                child: Text(deadL,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 12),
                    textAlign: TextAlign.center)),
            const Padding(
                padding: EdgeInsets.all(4),
                child: Text('Mai Ek',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    textAlign: TextAlign.center)),
            const Padding(
                padding: EdgeInsets.all(4),
                child: Text('Mai Tho',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    textAlign: TextAlign.center)),
          ],
        ),
        buildRow(mid, toneMid, toneLow, toneLow, toneLow, toneFalling),
        buildRow(high, toneRising, toneLow, toneLow, toneLow, toneFalling),
        buildRow(low, toneMid, toneHigh, toneFalling, toneFalling, toneHigh),
      ],
    );
  }
}
