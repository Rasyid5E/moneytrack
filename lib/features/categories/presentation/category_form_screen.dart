import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../profile/presentation/auth_provider.dart';
import '../data/category_repository.dart';
import '../domain/category_colors.dart';
import '../domain/category_icons.dart';
import '../domain/category_kind.dart';

class CategoryFormScreen extends ConsumerStatefulWidget {
  final String? categoryId;
  final String? initialType;
  const CategoryFormScreen({super.key, this.categoryId, this.initialType});

  @override
  ConsumerState<CategoryFormScreen> createState() => _State();
}

class _State extends ConsumerState<CategoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();

  String _type = CategoryKind.expense;
  String _icon = 'category';
  int _color = CategoryColors.palette.first.toARGB32();
  bool _loading = false;
  bool _initialized = false;
  String? _blocked;

  bool get _isEdit => widget.categoryId != null;

  @override
  void initState() {
    super.initState();
    if (CategoryKind.all.contains(widget.initialType)) {
      _type = widget.initialType!;
    }
    if (_isEdit) _loadExisting();
  }

  Future<void> _loadExisting() async {
    final workspace = ref.read(sessionProvider).activeWorkspace;
    if (workspace == null) return;
    final found = await ref
        .read(categoryRepositoryProvider)
        .findById(widget.categoryId!, workspace.id);
    if (!mounted) return;
    if (found == null || found.isSystem) {
      setState(
        () => _blocked = found == null
            ? 'Kategori tidak ditemukan'
            : 'Kategori sistem tidak bisa diubah',
      );
      return;
    }

    setState(() {
      _nameCtrl.text = found.name;
      _type = found.type;
      _icon = found.icon ?? 'category';
      _color = found.color ?? CategoryColors.palette.first.toARGB32();
      _initialized = true;
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _chooseIcon() async {
    FocusScope.of(context).unfocus();
    final choice = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) {
        var query = '';
        return StatefulBuilder(
          builder: (context, refresh) {
            final icons = CategoryIcons.names
                .where(
                  (n) =>
                      n
                          .replaceAll('_', ' ')
                          .contains(query.replaceAll('_', ' ')) ||
                      (n == 'local_cafe' && 'kopi'.contains(query)),
                )
                .toList();
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                0,
                20,
                MediaQuery.viewInsetsOf(context).bottom + 12,
              ),
              child: SizedBox(
                height: MediaQuery.sizeOf(context).height * .52,
                child: Column(
                  children: [
                    TextField(
                      decoration: const InputDecoration(
                        labelText: 'Cari ikon',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (v) =>
                          refresh(() => query = v.trim().toLowerCase()),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: icons.isEmpty
                          ? const Center(child: Text('Ikon tidak ditemukan'))
                          : GridView.extent(
                              maxCrossAxisExtent: 68,
                              children: [
                                for (final icon in icons)
                                  IconButton(
                                    tooltip: icon,
                                    icon: Icon(CategoryIcons.fromName(icon)),
                                    isSelected: icon == _icon,
                                    style: IconButton.styleFrom(
                                      backgroundColor: icon == _icon
                                          ? Theme.of(
                                              context,
                                            ).colorScheme.primaryContainer
                                          : null,
                                    ),
                                    onPressed: () =>
                                        Navigator.pop(context, icon),
                                  ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    if (mounted && choice != null) setState(() => _icon = choice);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus kategori?'),
        content: Text(_nameCtrl.text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (!mounted || ok != true) return;
    setState(() => _loading = true);
    try {
      await ref
          .read(categoryRepositoryProvider)
          .delete(
            widget.categoryId!,
            workspaceId: ref.read(sessionProvider).activeWorkspace!.id,
          );
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _submit() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final repo = ref.read(categoryRepositoryProvider);
      if (_isEdit) {
        await repo.update(
          id: widget.categoryId!,
          workspaceId: ref.read(sessionProvider).activeWorkspace!.id,
          name: _nameCtrl.text,
          icon: _icon,
          color: _color,
        );
      } else {
        final workspace = ref.read(sessionProvider).activeWorkspace;
        if (workspace == null) {
          throw CategoryException('Tidak ada workspace aktif');
        }
        await repo.create(
          workspaceId: workspace.id,
          name: _nameCtrl.text,
          type: _type,
          icon: _icon,
          color: _color,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (_isEdit && _initialized)
            IconButton(
              tooltip: 'Hapus kategori',
              onPressed: _loading ? null : _delete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
        title: Text(_isEdit ? 'Edit Kategori' : 'Kategori Baru'),
      ),
      body: _blocked != null
          ? Center(child: Text(_blocked!))
          : !_initialized && _isEdit
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Preview
                    Center(
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Color(_color).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          CategoryIcons.fromName(_icon),
                          size: 40,
                          color: Color(_color),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _nameCtrl,
                      autofocus: !_isEdit,
                      textCapitalization: TextCapitalization.words,
                      maxLength: 32,
                      decoration: const InputDecoration(
                        labelText: 'Nama Kategori',
                        prefixIcon: Icon(Icons.label_outline),
                      ),
                      validator: (v) =>
                          (v?.trim() ?? '').isEmpty ? 'Nama wajib diisi' : null,
                    ),
                    if (!_isEdit) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Tipe',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: CategoryKind.expense,
                            label: Text('Pengeluaran'),
                            icon: Icon(Icons.arrow_downward),
                          ),
                          ButtonSegment(
                            value: CategoryKind.income,
                            label: Text('Pemasukan'),
                            icon: Icon(Icons.arrow_upward),
                          ),
                        ],
                        selected: {_type},
                        onSelectionChanged: (s) =>
                            setState(() => _type = s.first),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Text(
                      'Warna',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: CategoryColors.palette.map((c) {
                        final selected = c.toARGB32() == _color;
                        return InkWell(
                          key: ValueKey(c.toARGB32()),
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => setState(() => _color = c.toARGB32()),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                              border: selected
                                  ? Border.all(color: Colors.black, width: 2.5)
                                  : null,
                            ),
                            child: selected
                                ? const Icon(
                                    Icons.check,
                                    size: 20,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        CategoryIcons.fromName(_icon),
                        color: Color(_color),
                      ),
                      title: const Text('Ikon'),
                      subtitle: Text(_icon.replaceAll('_', ' ')),
                      trailing: const Icon(Icons.expand_more),
                      onTap: _chooseIcon,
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
                          : Text(_isEdit ? 'Simpan' : 'Buat Kategori'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
