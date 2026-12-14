import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/database/smoke_test.dart';
import '../../../core/database/database_provider.dart';

/// Screen SEMENTARA untuk membuktikan DB berfungsi.
/// Hapus di pertemuan berikutnya setelah ada profile screen asli.
class DbSmokeTestScreen extends ConsumerStatefulWidget {
  const DbSmokeTestScreen({super.key});

  @override
  ConsumerState<DbSmokeTestScreen> createState() => _State();
}

class _State extends ConsumerState<DbSmokeTestScreen> {
  String _log = 'Tekan tombol untuk mulai test...';

  Future<void> _runTest() async {
    final db = ref.read(appDatabaseProvider);
    final log = await runDatabaseSmokeTest(db);
    if (mounted) setState(() => _log = log);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DB Smoke Test')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Test ini akan insert 1 profile + 1 workspace, '
              'query balik, lalu hapus lagi.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _runTest,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Jalankan Test'),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.textPrimary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _log,
                    style: const TextStyle(
                      color: AppColors.logText,
                      fontFamily: 'monospace',
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
