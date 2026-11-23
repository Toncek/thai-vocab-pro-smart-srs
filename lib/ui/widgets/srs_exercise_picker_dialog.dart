import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/srs_exercise_preferences.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/utils/language_helper.dart';

/// Dialog allowing the user to pick which SRS exercise modes are active
/// in the upcoming study or practice session.
class SrsExercisePickerDialog extends ConsumerStatefulWidget {
  const SrsExercisePickerDialog({
    super.key,
    this.title,
  });

  final String? title;

  /// Shows the dialog and returns the selected [SrsExerciseType] set,
  /// or `null` if cancelled.
  static Future<Set<SrsExerciseType>?> show(
    BuildContext context,
    WidgetRef ref, {
    String? title,
  }) {
    return showDialog<Set<SrsExerciseType>>(
      context: context,
      builder: (_) => SrsExercisePickerDialog(title: title),
    );
  }

  @override
  ConsumerState<SrsExercisePickerDialog> createState() =>
      _SrsExercisePickerDialogState();
}

class _SrsExercisePickerDialogState
    extends ConsumerState<SrsExercisePickerDialog> {
  late Set<SrsExerciseType> _selected;
  bool _userModified = false;

  @override
  void initState() {
    super.initState();
    _selected = Set<SrsExerciseType>.from(
      ref.read(srsExercisePreferencesProvider),
    );
  }

  static String _selectLang(
    String lang, {
    required String sk,
    required String cz,
    required String en,
    required String th,
  }) {
    switch (lang) {
      case 'th':
        return th;
      case 'cs':
      case 'cz':
      case 'czph':
        return cz;
      case 'en':
      case 'enph':
        return en;
      case 'sk':
      case 'skph':
      default:
        return sk;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<Set<SrsExerciseType>>(srsExercisePreferencesProvider, (_, next) {
      if (!_userModified && mounted) {
        setState(() {
          _selected = Set<SrsExerciseType>.from(next);
        });
      }
    });

    final lang = ref.watch(languageProvider);
    final allSelected = _selected.length == SrsExerciseType.values.length;

    final effectiveTitle = widget.title ??
        _selectLang(
          lang,
          sk: 'Vyber typy cvičení',
          cz: 'Vyber typy cvičení',
          en: 'Choose exercises',
          th: 'เลือกประเภทแบบฝึกหัด',
        );

    final selectAllLabel = _selectLang(
      lang,
      sk: 'Vybrať všetko',
      cz: 'Vybrat vše',
      en: 'Select all',
      th: 'เลือกทั้งหมด',
    );

    final deselectAllLabel = _selectLang(
      lang,
      sk: 'Zrušiť všetko',
      cz: 'Zrušit vše',
      en: 'Deselect all',
      th: 'ยกเลิกทั้งหมด',
    );

    final startLabel = _selectLang(
      lang,
      sk: 'Začať',
      cz: 'Začít',
      en: 'Start',
      th: 'เริ่ม',
    );

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: context.themeSurface,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 420,
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      effectiveTitle,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: context.themeTextPrimary,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    key: const Key('srs_picker_toggle_all'),
                    onPressed: () {
                      setState(() {
                        _userModified = true;
                        if (allSelected) {
                          _selected.clear();
                        } else {
                          _selected = SrsExerciseType.values.toSet();
                        }
                      });
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      allSelected ? deselectAllLabel : selectAllLabel,
                      style: TextStyle(
                        color: context.themePrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final type in SrsExerciseType.values)
                        CheckboxListTile(
                          key: ValueKey('srs_exercise_checkbox_${type.name}'),
                          value: _selected.contains(type),
                          dense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 4),
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: context.themePrimary,
                          secondary: Icon(
                            type.icon,
                            color: context.themePrimary,
                            size: 22,
                          ),
                          title: Text(
                            type.label(lang),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: context.themeTextPrimary,
                            ),
                          ),
                          subtitle: Text(
                            type.description(lang),
                            style: TextStyle(
                              fontSize: 12,
                              color: context.themeTextSecondary,
                            ),
                          ),
                          onChanged: (checked) {
                            setState(() {
                              _userModified = true;
                              if (checked == true) {
                                _selected.add(type);
                              } else {
                                _selected.remove(type);
                              }
                            });
                          },
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('srs_picker_cancel'),
                      onPressed: () => Navigator.of(context).pop(null),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(AppTexts.cancel(lang)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      key: const Key('srs_picker_start'),
                      onPressed: _selected.isEmpty
                          ? null
                          : () async {
                              final chosen =
                                  Set<SrsExerciseType>.from(_selected);
                              await ref
                                  .read(srsExercisePreferencesProvider.notifier)
                                  .setEnabled(chosen);
                              if (context.mounted) {
                                Navigator.of(context).pop(chosen);
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.themePrimary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(startLabel),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
