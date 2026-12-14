import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/presentation/empty_state.dart';
import '../../profile/presentation/auth_provider.dart';
import '../data/tag_repository.dart';
import 'category_provider.dart';

class TagManagementScreen extends ConsumerWidget {
  const TagManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tagsAsync = ref.watch(tagsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Tag')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTagDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: tagsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (tags) {
          if (tags.isEmpty) {
            return const EmptyState(
              icon: Icons.label_outline,
              title: 'Belum ada tag',
              subtitle:
                  'Tag membantu mengelompokkan transaksi '
                  'lintas kategori.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            itemCount: tags.length,
            itemBuilder: (_, i) => _TagTile(tag: tags[i]),
          );
        },
      ),
    );
  }

  static Future<void> _showTagDialog(
    BuildContext context,
    WidgetRef ref, {
    Tag? existing,
  }) async {
    var name = existing?.name ?? '';
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existing == null ? 'Tag Baru' : 'Edit Tag'),
        content: TextFormField(
          initialValue: name,
          onChanged: (v) => name = v,
          autofocus: true,
          maxLength: 32,
          decoration: const InputDecoration(labelText: 'Nama tag'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              final t = name.trim();
              if (t.isEmpty) return;
              Navigator.pop(context, t);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (!context.mounted || result == null) return;

    try {
      final repo = ref.read(tagRepositoryProvider);
      if (existing == null) {
        final ws = ref.read(sessionProvider).activeWorkspace;
        if (ws == null) return;
        await repo.create(workspaceId: ws.id, name: result);
      } else {
        await repo.update(
          id: existing.id,
          workspaceId: existing.workspaceId,
          name: result,
          color: existing.color,
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }
}

class _TagTile extends ConsumerWidget {
  final Tag tag;
  const _TagTile({required this.tag});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.label_outline),
        title: Text(tag.name),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Edit tag',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => TagManagementScreen._showTagDialog(
                context,
                ref,
                existing: tag,
              ),
            ),
            IconButton(
              tooltip: 'Hapus tag',
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Hapus tag?'),
                    content: Text(tag.name),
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
                if (context.mounted && ok == true) {
                  await ref
                      .read(tagRepositoryProvider)
                      .delete(tag.id, workspaceId: tag.workspaceId);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
