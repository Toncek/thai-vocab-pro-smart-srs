import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/models/study_workload.dart';
import 'package:thajcina/services/onboarding_service.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/models/access_tier.dart';
import 'package:thajcina/services/billing_service.dart';
import 'package:thajcina/services/language_provider.dart';
import 'dart:async';

import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/theme/theme_provider.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/services/app_settings_service.dart';
import 'package:thajcina/services/tts_service.dart';
import 'package:thajcina/ui/screens/notification_settings_screen.dart';
import 'package:thajcina/ui/widgets/cloud_backup_section.dart';

class AboutScreen extends ConsumerStatefulWidget {
  const AboutScreen({super.key});

  @override
  ConsumerState<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends ConsumerState<AboutScreen> {
  bool _isResyncing = false;
  String? _resyncStatusMessage;
  bool? _resyncSuccess;

  Future<void> _handleResync() async {
    final lang = ref.read(languageProvider);
    setState(() {
      _isResyncing = true;
      _resyncStatusMessage = null;
      _resyncSuccess = null;
    });

    try {
      final repo = ref.read(vocabRepositoryProvider);
      final report = await repo.resyncFromAssets();

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('synced_content_version', kCurrentContentVersion);

      // Reload story curriculum
      await ref.read(storyContentRepositoryProvider).load();

      // Invalidate relevant providers to force fresh UI data
      ref.invalidate(storyContentRepositoryProvider);
      ref.invalidate(homeChaptersProvider);
      ref.invalidate(scriptModulesProvider);
      ref.invalidate(selectedChaptersStatsProvider);
      ref.invalidate(studyWorkloadProvider);

      final detailText = AppTexts.resyncCurriculumReport(
        lang,
        chapters: report.chaptersCount,
        words: report.wordsCount,
        sentences: report.sentencesCount,
      );
      final successMsg =
          '${AppTexts.resyncCurriculumSuccess(lang)} ($detailText)';

      if (mounted) {
        setState(() {
          _isResyncing = false;
          _resyncStatusMessage = successMsg;
          _resyncSuccess = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(successMsg),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e, st) {
      debugPrint('Curriculum re-sync failed: $e\n$st');
      final errorMsg = AppTexts.resyncCurriculumError(lang);
      if (mounted) {
        setState(() {
          _isResyncing = false;
          _resyncStatusMessage = errorMsg;
          _resyncSuccess = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _importChapter(BuildContext context) async {
    // Request permission on older Androids, though file picker often works via intent anyway.
    if (Platform.isAndroid) {
      if (await Permission.storage.request().isDenied) {
        // Just try anyway, SAF might not need this permission depending on Android version.
      }
    }

    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result == null || result.files.single.path == null) {
        return; // User canceled
      }

      final file = File(result.files.single.path!);
      final jsonString = await file.readAsString();

      // Basic validation before passing to repository
      final data = jsonDecode(jsonString) as Map<String, dynamic>;

      if (!data.containsKey('id') ||
          !data.containsKey('name') ||
          !data.containsKey('words')) {
        throw const FormatException('Neplatný formát súboru');
      }

      final words = data['words'] as List<dynamic>;
      for (final rawWord in words) {
        final w = rawWord as Map<String, dynamic>;
        if (!w.containsKey('cz') ||
            !w.containsKey('th') ||
            !w.containsKey('czph')) {
          throw const FormatException('Neplatný formát súboru');
        }
      }

      final repo = ref.read(vocabRepositoryProvider);
      await repo.upsertChapterFromJson(jsonString);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                '✅ Kapitola ${data['name']} načítaná — ${words.length} slov'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Neplatný formát súboru'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final lang = ref.watch(languageProvider);

    return Scaffold(
      backgroundColor: context.themeBackground,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () {
            final route = ModalRoute.of(context);
            if (route != null) {
              Navigator.of(context).removeRoute(route);
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
        title: Text(AppTexts.settings(lang)),
        backgroundColor: context.themeBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  const _InteractiveMascot(),
                  const SizedBox(height: 16),
                  Text(
                    'สวัสดี',
                    style: GoogleFonts.sarabun(
                      fontSize: 32,
                      fontWeight: FontWeight.w600,
                      color: context.themePrimary,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Text(
              AppTexts.language(lang),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: context.themeTextPrimary,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                style: SegmentedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
                segments: const [
                  ButtonSegment(
                    value: 'sk',
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Slovenčina'),
                    ),
                  ),
                  ButtonSegment(
                    value: 'cs',
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Čeština'),
                    ),
                  ),
                  ButtonSegment(
                    value: 'en',
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('English'),
                    ),
                  ),
                  ButtonSegment(
                    value: 'th',
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('ไทย'),
                    ),
                  ),
                ],
                selected: {lang},
                onSelectionChanged: (Set<String> newSelection) {
                  ref
                      .read(languageProvider.notifier)
                      .setLanguage(newSelection.first);
                },
              ),
            ),
            const SizedBox(height: 24),
            const CloudBackupSection(),
            const SizedBox(height: 32),
            Text(
              AppTexts.appearance(lang),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: context.themeTextPrimary,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                style: SegmentedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                segments: [
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: const Icon(Icons.brightness_auto, size: 18),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(AppTexts.themeSystem(lang)),
                    ),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: const Icon(Icons.light_mode, size: 18),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(AppTexts.themeLight(lang)),
                    ),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: const Icon(Icons.dark_mode, size: 18),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(AppTexts.themeDark(lang)),
                    ),
                  ),
                ],
                selected: {themeMode},
                onSelectionChanged: (Set<ThemeMode> newSelection) {
                  ref
                      .read(themeModeProvider.notifier)
                      .setThemeMode(newSelection.first);
                },
              ),
            ),
            const SizedBox(height: 32),
            Text(
              AppTexts.dataHeader(lang),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: context.themeTextPrimary,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _importChapter(context),
                icon: const Icon(Icons.folder_open),
                label: Text(lang == 'sk'
                    ? 'Načítať kapitoly zo súboru'
                    : 'Načíst kapitoly ze souboru'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                key: const ValueKey('resync_curriculum_button'),
                onPressed: _isResyncing ? null : _handleResync,
                icon: _isResyncing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync),
                label: Text(
                  _isResyncing
                      ? AppTexts.resyncCurriculumLoading(lang)
                      : AppTexts.resyncCurriculumButton(lang),
                ),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ),
            if (_resyncStatusMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                key: const ValueKey('resync_feedback_box'),
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (_resyncSuccess == true ? Colors.green : Colors.red)
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: (_resyncSuccess == true ? Colors.green : Colors.red)
                        .withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _resyncSuccess == true
                          ? Icons.check_circle_outline
                          : Icons.error_outline,
                      color: _resyncSuccess == true ? Colors.green : Colors.red,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _resyncStatusMessage!,
                        style: TextStyle(
                          color: _resyncSuccess == true
                              ? (Theme.of(context).brightness == Brightness.dark
                                  ? Colors.greenAccent
                                  : Colors.green.shade800)
                              : (Theme.of(context).brightness == Brightness.dark
                                  ? Colors.redAccent
                                  : Colors.red.shade800),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 32),
            Text(
              AppTexts.learningHeader(lang),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: context.themeTextPrimary,
                  ),
            ),
            const SizedBox(height: 16),
            Consumer(
              builder: (context, ref, child) {
                final settingsAsync = ref.watch(appSettingsStateProvider);
                return settingsAsync.when(
                  data: (settings) => Column(
                    children: [
                      SwitchListTile(
                        title: Text(
                          AppTexts.autoPlayThaiLabel(lang),
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: context.themeTextPrimary,
                                  ),
                        ),
                        value: settings.autoPlayThaiOnReveal,
                        activeTrackColor: context.themePrimary,
                        onChanged: (bool value) {
                          ref
                              .read(appSettingsStateProvider.notifier)
                              .setAutoPlayThaiOnReveal(value);
                        },
                        contentPadding: EdgeInsets.zero,
                      ),
                      SwitchListTile(
                        title: Text(
                          AppTexts.soundEffectsToggle(lang),
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: context.themeTextPrimary,
                                  ),
                        ),
                        secondary: Icon(Icons.volume_up_rounded,
                            color: context.themePrimary),
                        value: settings.soundEffectsEnabled,
                        activeTrackColor: context.themePrimary,
                        onChanged: (bool value) {
                          ref
                              .read(appSettingsStateProvider.notifier)
                              .setSoundEffectsEnabled(value);
                        },
                        contentPadding: EdgeInsets.zero,
                      ),
                      SwitchListTile(
                        title: Text(
                          AppTexts.hapticsToggle(lang),
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: context.themeTextPrimary,
                                  ),
                        ),
                        secondary:
                            Icon(Icons.vibration, color: context.themePrimary),
                        value: settings.hapticsEnabled,
                        activeTrackColor: context.themePrimary,
                        onChanged: (bool value) {
                          ref
                              .read(appSettingsStateProvider.notifier)
                              .setHapticsEnabled(value);
                        },
                        contentPadding: EdgeInsets.zero,
                      ),
                      SwitchListTile(
                        title: Text(
                          AppTexts.reverseCardDirectionLabel(lang),
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: context.themeTextPrimary,
                                  ),
                        ),
                        subtitle: Text(
                          AppTexts.reverseCardDirectionSubtitle(lang),
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: context.themeTextSecondary,
                                  ),
                        ),
                        secondary:
                            Icon(Icons.swap_horiz, color: context.themePrimary),
                        value: settings.reverseCardDirection,
                        activeTrackColor: context.themePrimary,
                        onChanged: (bool value) {
                          ref
                              .read(appSettingsStateProvider.notifier)
                              .setReverseCardDirection(value);
                        },
                        contentPadding: EdgeInsets.zero,
                      ),
                      SwitchListTile(
                        key: const ValueKey('writing_games_switch'),
                        title: Text(
                          AppTexts.writingGamesLabel(lang),
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: context.themeTextPrimary,
                                  ),
                        ),
                        subtitle: Text(
                          AppTexts.writingGamesSubtitle(lang),
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: context.themeTextSecondary,
                                  ),
                        ),
                        secondary: Icon(Icons.edit_outlined,
                            color: context.themePrimary),
                        value: settings.writingGamesEnabled,
                        activeTrackColor: context.themePrimary,
                        onChanged: (bool value) {
                          ref
                              .read(appSettingsStateProvider.notifier)
                              .setWritingGamesEnabled(value);
                        },
                        contentPadding: EdgeInsets.zero,
                      ),
                      ListTile(
                        title: Text(AppTexts.testThaiVoice(lang),
                            style:
                                Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      color: context.themeTextPrimary,
                                    )),
                        leading: Icon(Icons.record_voice_over,
                            color: context.themePrimary),
                        onTap: () {
                          ref.read(ttsServiceProvider).speak('สวัสดีครับ');
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(AppTexts.voiceTested(lang))),
                          );
                        },
                        contentPadding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, st) => const SizedBox.shrink(),
                );
              },
            ),
            const SizedBox(height: 32),
            Text(
              AppTexts.notificationsHeader(lang),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: context.themeTextPrimary,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NotificationSettingsScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.notifications_active),
                label: Text(AppTexts.notificationSettingsButton(lang)),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              AppTexts.aboutApp(lang),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: context.themeTextPrimary,
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              lang == 'sk'
                  ? 'Táto aplikácia je navrhnutá pre Čechov a Slovákov na efektívne učenie sa thajských slovíčok. Funguje plne offline a využíva metódu rozloženého opakovania (Spaced Repetition System - SRS), vďaka ktorej si slovíčka zapamätáte natrvalo.'
                  : 'Tato aplikace je navržena pro Čechy a Slováky k efektivnímu učení thajských slovíček. Funguje plně offline a využívá metodu rozloženého opakování (Spaced Repetition System - SRS), díky které si slovíčka zapamatujete natrvalo.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: context.themeTextSecondary,
                    height: 1.5,
                  ),
            ),
            const SizedBox(height: 32),
            Text(
              lang == 'sk' ? 'O autorovi' : 'O autorovi',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: context.themeTextPrimary,
                  ),
            ),
            const SizedBox(height: 16),
            _AuthorEasterEggWidget(lang: lang),
            const SizedBox(height: 32),
            Text(
              lang == 'sk' ? 'Pomoc' : 'Pomoc',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: context.themeTextPrimary,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await ref.read(onboardingProvider.notifier).resetOnboarding();
                  if (context.mounted) {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  }
                },
                icon: const Icon(Icons.help_outline),
                label: Text(lang == 'sk'
                    ? 'Zobraziť úvodnú inštruktáž'
                    : 'Zobrazit úvodní instruktáž'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  side: BorderSide(color: context.themePrimary),
                  foregroundColor: context.themePrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum MascotState {
  idle,
  blink,
  bow,
  rare,
  secret,
  themeLight,
  themeDark,
  themeSystem
}

class _InteractiveMascot extends ConsumerStatefulWidget {
  const _InteractiveMascot();

  @override
  ConsumerState<_InteractiveMascot> createState() => _InteractiveMascotState();
}

class _InteractiveMascotState extends ConsumerState<_InteractiveMascot>
    with SingleTickerProviderStateMixin {
  MascotState _state = MascotState.idle;
  Timer? _stateTimer;
  Timer? _comboTimer;
  int _tapCount = 0;

  late AnimationController _animController;
  late Animation<double> _spinAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _spinAnimation =
        CurvedAnimation(parent: _animController, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _stateTimer?.cancel();
    _comboTimer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  void _setStateWithTimeout(MascotState newState, Duration timeout) {
    if (_state == MascotState.secret) return;
    setState(() => _state = newState);
    _stateTimer?.cancel();
    _stateTimer = Timer(timeout, () {
      if (mounted && _state != MascotState.secret) {
        setState(() => _state = MascotState.idle);
      }
    });
  }

  void _handleTap() {
    if (_state == MascotState.secret) return;

    _tapCount++;
    _comboTimer?.cancel();
    _comboTimer = Timer(const Duration(milliseconds: 400), () {
      _tapCount = 0;
    });

    if (_tapCount >= 5) {
      _tapCount = 0;
      _stateTimer?.cancel();
      setState(() => _state = MascotState.secret);
      _animController.forward(from: 0).then((_) {
        if (mounted) {
          setState(() => _state = MascotState.idle);
          _animController.reset();
        }
      });
    } else if (_tapCount == 2) {
      _setStateWithTimeout(MascotState.bow, const Duration(milliseconds: 500));
    } else {
      _setStateWithTimeout(
          MascotState.blink, const Duration(milliseconds: 200));
    }
  }

  void _handleLongPress() {
    if (_state == MascotState.secret) return;
    _tapCount = 0;
    _setStateWithTimeout(MascotState.rare, const Duration(milliseconds: 1000));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ThemeMode>(themeModeProvider, (previous, next) {
      if (previous == next) return;
      if (next == ThemeMode.light) {
        _setStateWithTimeout(
            MascotState.themeLight, const Duration(milliseconds: 600));
      } else if (next == ThemeMode.dark) {
        _setStateWithTimeout(
            MascotState.themeDark, const Duration(milliseconds: 600));
      } else {
        _setStateWithTimeout(
            MascotState.themeSystem, const Duration(milliseconds: 600));
      }
    });

    String imagePath = 'assets/mascot/idle.png';
    double scale = 1.0;
    double opacity = 1.0;
    Offset offset = Offset.zero;

    switch (_state) {
      case MascotState.idle:
        imagePath = 'assets/mascot/idle.png';
        break;
      case MascotState.blink:
        imagePath = 'assets/mascot/blink.png';
        break;
      case MascotState.bow:
        imagePath = 'assets/mascot/bow.png';
        break;
      case MascotState.rare:
      case MascotState.secret:
      case MascotState.themeLight:
        imagePath = 'assets/mascot/rare.png';
        if (_state == MascotState.themeLight) scale = 1.2;
        break;
      case MascotState.themeDark:
        imagePath = 'assets/mascot/blink.png';
        opacity = 0.6;
        offset = const Offset(0, 0.1);
        break;
      case MascotState.themeSystem:
        imagePath = 'assets/mascot/idle.png';
        scale = 1.1;
        break;
    }

    Widget mascotImage = Image.asset(
      imagePath,
      width: 64,
      height: 64,
      color: context.themePrimary,
      gaplessPlayback: true,
    );

    if (_state == MascotState.secret) {
      mascotImage = RotationTransition(
        turns: _spinAnimation,
        child: mascotImage,
      );
    }

    mascotImage = AnimatedSlide(
      offset: offset,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      child: AnimatedOpacity(
        opacity: opacity,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        child: AnimatedScale(
          scale: scale,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          child: mascotImage,
        ),
      ),
    );

    return GestureDetector(
      onTap: _handleTap,
      onLongPress: _handleLongPress,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 104,
        height: 104,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.light
              ? const Color(0xFFFEF3C7)
              : const Color(0xFFCCFBF1).withValues(alpha: 0.1),
          shape: BoxShape.circle,
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.light
                ? const Color(0xFFFDE68A)
                : context.themePrimary.withValues(alpha: 0.5),
            width: 2,
          ),
        ),
        alignment: Alignment.center,
        child: mascotImage,
      ),
    );
  }
}

class _AuthorEasterEggWidget extends StatefulWidget {
  final String lang;

  const _AuthorEasterEggWidget({required this.lang});

  @override
  State<_AuthorEasterEggWidget> createState() => _AuthorEasterEggWidgetState();
}

class _AuthorEasterEggWidgetState extends State<_AuthorEasterEggWidget> {
  int _tapCount = 0;
  bool _showEasterEgg = false;
  Timer? _comboTimer;
  Timer? _hideTimer;

  @override
  void dispose() {
    _comboTimer?.cancel();
    _hideTimer?.cancel();
    super.dispose();
  }

  void _handleTap() {
    if (_showEasterEgg) return;

    _tapCount++;
    _comboTimer?.cancel();
    _comboTimer = Timer(const Duration(milliseconds: 500), () {
      _tapCount = 0;
    });

    if (_tapCount >= 7) {
      _tapCount = 0;
      setState(() {
        _showEasterEgg = true;
      });
      _hideTimer?.cancel();
      _hideTimer = Timer(const Duration(seconds: 5), () {
        if (mounted) {
          setState(() {
            _showEasterEgg = false;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: _handleTap,
          behavior: HitTestBehavior.opaque,
          child: Text(
            'Anton Škápik',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: context.themeTextPrimary,
                ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.lang == 'en'
              ? 'I am a language enthusiast who wanted to create a modern and fast app for expats and travelers in Thailand.'
              : (widget.lang == 'sk'
                  ? 'Som nadšenec do jazykov, ktorý chcel vytvoriť modernú a rýchlu aplikáciu pre slovenskú a českú komunitu expatov a cestovateľov v Thajsku.'
                  : 'Jsem nadšenec do jazyků, který chtěl vytvořit moderní a rychlou aplikaci pro slovenskou a českou komunitu expatů a cestovatelů v Thajsku.'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: context.themeTextSecondary,
                height: 1.5,
              ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Icon(Icons.email_outlined,
                color: context.themeTextSecondary, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'anton.skapik@gmail.com',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: context.themePrimary,
                      fontWeight: FontWeight.w600,
                    ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (Widget child, Animation<double> animation) {
            return SizeTransition(
              sizeFactor: animation,
              child: FadeTransition(opacity: animation, child: child),
            );
          },
          child: _showEasterEgg
              ? Padding(
                  key: const ValueKey('easter_egg'),
                  padding: const EdgeInsets.only(top: 16.0),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: context.themePrimary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '☕',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            widget.lang == 'en'
                                ? 'Coding, Thailand and the energy of a language nerd. Thanks for using the app! 🇹🇭'
                                : (widget.lang == 'sk'
                                    ? 'Kódovanie, Thajsko a energia jazykového nerda. Vďaka, že používate aplikáciu! 🇹🇭'
                                    : 'Kódování, Thajsko a energie jazykového nerda. Díky, že používáte aplikaci! 🇹🇭'),
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: context.themeTextPrimary,
                                  height: 1.5,
                                  fontStyle: FontStyle.italic,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : const SizedBox.shrink(key: ValueKey('empty')),
        ),
      ],
    );
  }
}

class _SubscriptionCard extends StatefulWidget {
  final bool isPremium;
  final String lang;
  final BillingState billing;

  const _SubscriptionCard({
    required this.isPremium,
    required this.lang,
    required this.billing,
  });

  @override
  State<_SubscriptionCard> createState() => _SubscriptionCardState();
}

class _SubscriptionCardState extends State<_SubscriptionCard> {
  bool _isLongPressed = false;
  Timer? _timer;

  void _handleLongPress() {
    if (_isLongPressed) return;
    setState(() => _isLongPressed = true);
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _isLongPressed = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: _handleLongPress,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.themePrimary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          boxShadow: _isLongPressed
              ? [
                  BoxShadow(
                    color: context.themePrimary.withValues(alpha: 0.3),
                    blurRadius: 12,
                    spreadRadius: 2,
                  )
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                    return ScaleTransition(scale: animation, child: child);
                  },
                  child: Icon(
                    _isLongPressed
                        ? Icons.auto_awesome
                        : (widget.isPremium ? Icons.star : Icons.lock_outline),
                    key: ValueKey<bool>(_isLongPressed),
                    color: context.themePrimary,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  widget.isPremium
                      ? (widget.lang == 'en'
                          ? 'Premium account'
                          : (widget.lang == 'sk'
                              ? 'Prémiový účet'
                              : 'Prémiový účet'))
                      : (widget.billing.tier == AccessTier.core
                          ? (widget.lang == 'en' ? 'Core account' : 'Core účet')
                          : (widget.lang == 'en'
                              ? 'Free version'
                              : (widget.lang == 'sk'
                                  ? 'Bezplatná verzia'
                                  : 'Bezplatná verze'))),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: context.themeTextPrimary,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
