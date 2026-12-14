import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/rupiah_input_formatter.dart';
import '../../profile/presentation/auth_provider.dart';
import '../data/account_repository.dart';
import '../domain/account_type.dart';

class AccountFormScreen extends ConsumerStatefulWidget {
  /// Jika null → mode create. Jika ada → mode edit.
  final String? accountId;

  const AccountFormScreen({super.key, this.accountId});

  @override
  ConsumerState<AccountFormScreen> createState() => _State();
}

class _State extends ConsumerState<AccountFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _balanceCtrl = TextEditingController(text: 'Rp 0');

  AccountType _type = AccountType.cash;
  bool _loading = false;
  bool _initialized = false;
  bool _missing = false;

  bool get _isEdit => widget.accountId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) _loadExisting();
  }

  Future<void> _loadExisting() async {
    final account = await ref
        .read(accountRepositoryProvider)
        .findById(
          widget.accountId!,
          workspaceId: ref.read(sessionProvider).activeWorkspace!.id,
        );
    if (!mounted) return;
    if (account == null) {
      setState(() => _missing = true);
      return;
    }
    setState(() {
      _nameCtrl.text = account.name;
      _balanceCtrl.text = CurrencyFormatter.format(account.openingBalance);
      _type = AccountType.fromCode(account.type);
      _initialized = true;
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _balanceCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final repo = ref.read(accountRepositoryProvider);
      final balance = CurrencyFormatter.parse(_balanceCtrl.text) ?? 0;

      if (_isEdit) {
        await repo.update(
          id: widget.accountId!,
          workspaceId: ref.read(sessionProvider).activeWorkspace!.id,
          name: _nameCtrl.text,
          type: _type.code,
          openingBalance: balance,
        );
      } else {
        final workspace = ref.read(sessionProvider).activeWorkspace;
        if (workspace == null) throw AccountException('Tidak ada workspace');
        await repo.create(
          workspaceId: workspace.id,
          name: _nameCtrl.text,
          type: _type.code,
          openingBalance: balance,
        );
      }

      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Arsipkan akun?'),
        content: const Text(
          'Akun tidak dihapus permanen — hanya dinonaktifkan. '
          'Histori transaksi tetap aman.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Arsipkan'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref
          .read(accountRepositoryProvider)
          .archive(
            widget.accountId!,
            workspaceId: ref.read(sessionProvider).activeWorkspace!.id,
          );
      if (mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Akun' : 'Akun Baru'),
        actions: [
          if (_isEdit && _initialized)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _loading ? null : _confirmDelete,
              tooltip: 'Arsipkan',
            ),
        ],
      ),
      body: _missing
          ? const Center(child: Text("Akun tidak ditemukan"))
          : !_initialized && _isEdit
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    TextFormField(
                      controller: _nameCtrl,
                      autofocus: !_isEdit,
                      textCapitalization: TextCapitalization.words,
                      maxLength: 32,
                      decoration: const InputDecoration(
                        labelText: 'Nama Akun',
                        hintText: 'Contoh: BCA Utama',
                        prefixIcon: Icon(Icons.label_outline),
                      ),
                      validator: (v) {
                        if ((v?.trim() ?? '').isEmpty) {
                          return 'Nama wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Tipe Akun',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: AccountType.values.map((t) {
                        final selected = _type == t;
                        return ChoiceChip(
                          avatar: Icon(
                            t.icon,
                            size: 18,
                            color: selected
                                ? Theme.of(
                                    context,
                                  ).colorScheme.onSecondaryContainer
                                : null,
                          ),
                          label: Text(t.label),
                          selected: selected,
                          onSelected: (_) => setState(() => _type = t),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _balanceCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [RupiahInputFormatter()],
                      decoration: const InputDecoration(
                        labelText: 'Saldo Awal',
                        prefixIcon: Icon(Icons.payments_outlined),
                        helperText: 'Saldo yang ada di akun ini saat ini',
                      ),
                      validator: (v) {
                        final n = CurrencyFormatter.parse(v ?? '');
                        if (n == null) return 'Masukkan nominal';
                        if (n < 0) return 'Saldo tidak boleh negatif';
                        return null;
                      },
                    ),
                    const SizedBox(height: 28),
                    FilledButton(
                      onPressed: _loading ? null : _submit,
                      child: _loading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(_isEdit ? 'Simpan' : 'Buat Akun'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
