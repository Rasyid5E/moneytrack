import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/presentation/auth_provider.dart';

final _profiles = FutureProvider.autoDispose(
  (ref) => ref.watch(profileRepositoryProvider).getAll(),
);

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles =
        ref
            .watch(_profiles)
            .valueOrNull
            ?.where((p) => p.pinHash != null && p.pinSalt != null)
            .toList() ??
        [];
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Icon(
                Icons.account_balance_wallet_rounded,
                size: 96,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                'Selamat datang di\nMoneyTrack',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Catat keuangan pribadi & keluarga.\n'
                'Offline-first, aman, dan mudah.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => context.go(Routes.createProfile),
                child: const Text('Mulai'),
              ),
              const SizedBox(height: 12),
              if (profiles.isNotEmpty)
                TextButton(
                  onPressed: () async {
                    final id = await showModalBottomSheet<String>(
                      context: context,
                      builder: (context) => SafeArea(
                        child: ListView(
                          shrinkWrap: true,
                          children: [
                            for (final p in profiles)
                              ListTile(
                                leading: const Icon(Icons.person_outline),
                                title: Text(p.displayName),
                                onTap: () => Navigator.pop(context, p.id),
                              ),
                          ],
                        ),
                      ),
                    );
                    if (id != null && context.mounted) {
                      await ref
                          .read(authStateProvider.notifier)
                          .selectProfile(id);
                    }
                  },
                  child: const Text('Masuk dengan profil tersimpan'),
                ),
              TextButton(
                onPressed: () => _showAboutDialog(context),
                child: const Text('Tentang aplikasi'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tentang MoneyTrack'),
        content: const Text(
          'Aplikasi manajemen keuangan offline-first.\n'
          'Data tersimpan lokal di perangkat Anda.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}
