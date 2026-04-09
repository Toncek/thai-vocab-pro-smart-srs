import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thai_vocab_pro/ui/theme/app_theme.dart';
import 'package:thai_vocab_pro/ui/theme/theme_provider.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeNotifierProvider);

    return Scaffold(
      backgroundColor: context.themeBackground,
      appBar: AppBar(
        title: const Text('O aplikácii'),
        backgroundColor: context.themeBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: context.themePrimary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.menu_book,
                  size: 64,
                  color: context.themePrimary,
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'O projekte',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: context.themeTextPrimary,
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              'Táto aplikácia je navrhnutá pre Čechov a Slovákov na efektívne učenie sa thajských slovíčok. Funguje plne offline a využíva metódu rozloženého opakovania (Spaced Repetition System - SRS), vďaka ktorej si slovíčka zapamätáte natrvalo.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: context.themeTextSecondary,
                    height: 1.5,
                  ),
            ),
            const SizedBox(height: 32),
            Text(
              'O autorovi',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: context.themeTextPrimary,
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              'Anton Škápik',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: context.themeTextPrimary,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Som nadšenec do jazykov, ktorý chcel vytvoriť modernú a rýchlu aplikáciu pre slovenskú a českú komunitu expatov a cestovateľov v Thajsku.',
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
                Text(
                  'anton.skapik@gmail.com',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: context.themePrimary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Text(
              'Vzhľad',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: context.themeTextPrimary,
                  ),
            ),
            const SizedBox(height: 16),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto),
                  label: Text('Systém'),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode),
                  label: Text('Svetlá'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode),
                  label: Text('Tmavá'),
                ),
              ],
              selected: {themeMode},
              onSelectionChanged: (Set<ThemeMode> newSelection) {
                ref
                    .read(themeModeNotifierProvider.notifier)
                    .setThemeMode(newSelection.first);
              },
            ),
          ],
        ),
      ),
    );
  }
}
