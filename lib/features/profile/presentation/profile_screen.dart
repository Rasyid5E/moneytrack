import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/biometric_service.dart';
import '../../../core/security/secure_storage.dart';
import 'auth_provider.dart';

import 'package:go_router/go_router.dart';
import '../../../app/router/app_router.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final profile = session.activeProfile;
    if (profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CircleAvatar(
            radius: 40,
            child: Text(
              profile.displayName.characters.first.toUpperCase(),
              style: const TextStyle(fontSize: 28),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              profile.displayName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.account_balance_wallet_outlined),
                  title: const Text('Akun Keuangan'),
                  subtitle: const Text('Kelola akun & saldo awal'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(Routes.accounts),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: const Text('Kategori'),
                  subtitle: const Text('Atur kategori pemasukan & pengeluaran'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(Routes.categories),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.label_outline),
                  title: const Text('Tag'),
                  subtitle: const Text('Kelola label transaksi'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(Routes.tags),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          const Divider(),
          _BiometricTile(profileId: profile.id),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Kunci Aplikasi'),
            subtitle: const Text('Minta PIN saat dibuka kembali'),
            onTap: () {
              ref.read(authStateProvider.notifier).lock();
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'Keluar & Lupakan Profil',
              style: TextStyle(color: Colors.red),
            ),
            subtitle: const Text('Data tetap tersimpan di device'),
            onTap: () => _confirmLogout(context, ref),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar?'),
        content: const Text(
          'Anda harus memasukkan PIN lagi untuk masuk. '
          'Data keuangan TIDAK dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await ref.read(authStateProvider.notifier).logoutAndForget();
    }
  }
}

final _biometricEnabled = FutureProvider.autoDispose.family<bool, String>(
  (ref, id) => ref.watch(secureStorageProvider).isBiometricEnabled(id),
);

class _BiometricTile extends ConsumerWidget {
  final String profileId;
  const _BiometricTile({required this.profileId});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = _biometricEnabled(profileId);
    final enabled = ref.watch(provider);
    return SwitchListTile(
      secondary: const Icon(Icons.fingerprint),
      title: const Text('Biometrik'),
      subtitle: Text(
        enabled.hasError
            ? 'Pengaturan tidak dapat dibaca'
            : 'Buka dengan sidik jari / Face ID',
      ),
      value: enabled.valueOrNull ?? false,
      onChanged: enabled.isLoading || enabled.hasError
          ? null
          : (value) async {
              final bio = ref.read(biometricServiceProvider);
              final storage = ref.read(secureStorageProvider);
              if (value) {
                if (!await bio.isAvailable()) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Biometrik tidak tersedia di perangkat ini',
                        ),
                      ),
                    );
                  }
                  return;
                }
                if (!await bio.authenticate(
                  reason: 'Konfirmasi aktivasi biometrik',
                )) {
                  return;
                }
              }
              if (!context.mounted) return;
              try {
                await storage.setBiometricEnabled(profileId, value);
                if (context.mounted) ref.invalidate(provider);
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Pengaturan gagal disimpan')),
                  );
                }
              }
            },
    );
  }
}
