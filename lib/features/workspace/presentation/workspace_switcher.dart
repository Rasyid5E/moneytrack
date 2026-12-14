import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/router/app_router.dart';
import '../../../core/database/app_database.dart';
import '../../profile/presentation/auth_provider.dart';
import '../data/workspace_repository.dart';

final profileWorkspacesProvider = FutureProvider.autoDispose<List<Workspace>>((
  ref,
) async {
  final session = ref.watch(sessionProvider);
  final profile = session.activeProfile;
  if (profile == null) return [];
  return ref.watch(workspaceRepositoryProvider).forProfile(profile.id);
});

class WorkspaceSwitcher extends ConsumerWidget {
  const WorkspaceSwitcher({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(sessionProvider).activeWorkspace;
    final options = ref.watch(profileWorkspacesProvider);
    if (active == null) return const SizedBox.shrink();
    final list = options.valueOrNull ?? [active];
    return PopupMenuButton<String>(
      tooltip: 'Pilih workspace',
      onSelected: (id) async {
        if (id == 'add') {
          context.push(Routes.createWorkspace);
          return;
        }
        await ref
            .read(authStateProvider.notifier)
            .switchWorkspace(list.firstWhere((ws) => ws.id == id));
      },
      itemBuilder: (_) => [
        for (final ws in list)
          PopupMenuItem(
            value: ws.id,
            child: Row(
              children: [
                Icon(
                  ws.type == 'family'
                      ? Icons.family_restroom
                      : Icons.person_outline,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(ws.name)),
                if (ws.id == active.id) const Icon(Icons.check, size: 18),
              ],
            ),
          ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'add',
          child: Row(
            children: [
              Icon(Icons.add),
              SizedBox(width: 8),
              Flexible(child: Text('Tambah Workspace')),
            ],
          ),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * .32,
              ),
              child: Text(active.name, overflow: TextOverflow.ellipsis),
            ),
            const Icon(Icons.expand_more),
          ],
        ),
      ),
    );
  }
}
