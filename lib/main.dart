import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thajcina/data/repositories/story_content_repository.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/services/billing_service.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/onboarding_service.dart';
import 'package:thajcina/services/story_service.dart';
import 'package:thajcina/ui/screens/home_screen.dart';
import 'package:thajcina/ui/screens/onboarding_screen.dart';
import 'package:thajcina/ui/screens/welcome_splash_screen.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/theme/theme_provider.dart';
import 'package:thajcina/ui/widgets/toast_notification.dart';
import 'package:thajcina/services/notification_service.dart';
import 'package:thajcina/utils/language_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Google Fonts
  // GoogleFonts.sarabun();
  runApp(const ProviderScope(child: ThaiVocabApp()));
}

class ThaiVocabApp extends ConsumerWidget {
  const ThaiVocabApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Thai Vocab Pro',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      builder: (context, child) => ToastOverlay(child: child!),
      home: const _AppInitializer(),
    );
  }
}

class _AppInitializer extends ConsumerStatefulWidget {
  const _AppInitializer();

  @override
  ConsumerState<_AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends ConsumerState<_AppInitializer> {
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      // Initialize Billing
      await ref.read(billingProvider.notifier).init();

      // Initialize Notifications
      await ref.read(notificationServiceProvider).init();

      final prefs = await SharedPreferences.getInstance();
      final storedVersion = prefs.getString('synced_content_version');

      final repo = ref.read(vocabRepositoryProvider);

      if (storedVersion != kCurrentContentVersion) {
        await repo.initializeFromAssets();
        await prefs.setString('synced_content_version', kCurrentContentVersion);
      }

      // Legacy sentence reconciliation for upgrades from schema v5 or older (AUD-001)
      const migrationMarker = 'legacy_sentences_reconciled_v6';
      if (prefs.getBool(migrationMarker) != true) {
        final sentenceCount = await repo.getSentenceCount();
        if (sentenceCount == 0) {
          await repo.initializeFromAssets();
          await prefs.setString('synced_content_version', kCurrentContentVersion);
        }
        final report = await repo.reconcileLegacySentences();
        debugPrint('Legacy sentence reconciliation completed: $report');
        await prefs.setBool(migrationMarker, true);
      }

      // Initialize Story Curriculum
      await ref.read(storyContentRepositoryProvider).load();
      await ref.read(storyServiceProvider).reconcileUnlockedJournalEntries();

      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e, st) {
      debugPrint('Initialization error: $e\n$st');
      if (mounted) {
        setState(() {
          isLoading = false;
          errorMessage =
              AppTexts.unexpectedErrorRetry(ref.read(languageProvider));
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const WelcomeSplashScreen();
    }

    if (errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ),
      );
    }

    final onboardingState = ref.watch(onboardingProvider);

    return onboardingState.when(
      data: (hasSeen) =>
          hasSeen ? const HomeScreen() : const OnboardingScreen(),
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => const HomeScreen(), // Fallback to home on error
    );
  }
}
