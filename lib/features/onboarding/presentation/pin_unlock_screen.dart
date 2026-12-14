import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/biometric_service.dart';
import '../../../core/security/secure_storage.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/presentation/auth_provider.dart';
import '../../profile/presentation/auth_state.dart';

class PinUnlockScreen extends ConsumerStatefulWidget {
  const PinUnlockScreen({super.key});

  @override
  ConsumerState<PinUnlockScreen> createState() => _PinUnlockScreenState();
}

class _PinUnlockScreenState extends ConsumerState<PinUnlockScreen> {
  final _pinCtrl = TextEditingController();
  bool _verifying = false;
  String? _error;
  int _failedAttempts = 0;
  int _seconds = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _tryBiometric();
  }

  Future<void> _tryBiometric() async {
    final authState = ref.read(authStateProvider);
    final profile = authState.maybeWhen(
      data: (s) => s is AuthNeedsPin ? s.profile : null,
      orElse: () => null,
    );
    if (profile == null) return;

    final storage = ref.read(secureStorageProvider);
    final biometricOn = await storage.isBiometricEnabled(profile.id);
    if (!mounted || !biometricOn) return;

    final bio = ref.read(biometricServiceProvider);
    if (!await bio.isAvailable()) return;

    final ok = await bio.authenticate(
      reason: 'Buka MoneyTrack untuk ${profile.displayName}',
    );
    if (ok && mounted && !_verifying) {
      await ref.read(authStateProvider.notifier).unlockWithProfile(profile);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pinCtrl.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_verifying) return;
    if (_pinCtrl.text.length != 6) {
      setState(() => _error = 'Masukkan 6 digit PIN');
      return;
    }
    final authState = ref.read(authStateProvider);
    final profile = authState.maybeWhen(
      data: (s) => s is AuthNeedsPin ? s.profile : null,
      orElse: () => null,
    );
    if (profile == null) return;

    setState(() {
      _verifying = true;
      _error = null;
    });

    try {
      final ok = await ref
          .read(profileRepositoryProvider)
          .verifyPin(profile.id, _pinCtrl.text);

      if (!mounted) return;
      if (!ok) {
        _pinCtrl.clear();
        setState(() {
          _failedAttempts++;
          _verifying = _failedAttempts >= 5;
          _error = _verifying
              ? 'Terlalu banyak percobaan.'
              : 'PIN salah (percobaan ke-$_failedAttempts)';
          if (_verifying) {
            _seconds = 30;
            _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
              setState(() {
                _seconds = 30 - timer.tick;
                if (_seconds <= 0) {
                  timer.cancel();
                  _failedAttempts = 0;
                  _verifying = false;
                  _error = null;
                }
              });
            });
          }
        });
        return;
      }

      await ref.read(authStateProvider.notifier).unlockWithProfile(profile);
      // Router akan auto-redirect
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _verifying = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final profile = authState.maybeWhen(
      data: (s) => s is AuthNeedsPin ? s.profile : null,
      orElse: () => null,
    );

    if (profile == null) {
      // Akan di-redirect router — tampilkan loading saja
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: box.maxHeight > 40 ? box.maxHeight - 40 : 0,
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Spacer(),
                    Icon(
                      Icons.lock_outline,
                      size: 64,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Halo, ${profile.displayName}',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Masukkan PIN untuk melanjutkan',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 32),
                    TextField(
                      controller: _pinCtrl,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      maxLength: 6,
                      autofocus: true,
                      enabled: !_verifying,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 24, letterSpacing: 12),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(counterText: ''),
                      onSubmitted: (_) => _verify(),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ],
                    const Spacer(),
                    FilledButton(
                      onPressed: _verifying ? null : _verify,
                      child: _seconds > 0
                          ? Text('Tunggu $_seconds detik')
                          : _verifying
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Buka'),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
