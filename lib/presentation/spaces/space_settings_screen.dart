import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/space_model.dart';
import '../../data/repositories/space_repository.dart';
import '../shared/providers/auth_provider.dart';

final spaceProvider = FutureProvider.family<SpaceModel, String>((ref, spaceId) async {
  final repository = ref.watch(spaceRepositoryProvider);
  return repository.getById(spaceId);
});

class SpaceSettingsScreen extends ConsumerWidget {
  final String spaceId;

  const SpaceSettingsScreen({super.key, required this.spaceId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spaceAsync = ref.watch(spaceProvider(spaceId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: spaceAsync.when(
        data: (space) => _SpaceSettingsContent(space: space, spaceId: spaceId),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _SpaceSettingsContent extends StatelessWidget {
  final SpaceModel space;
  final String spaceId;

  const _SpaceSettingsContent({required this.space, required this.spaceId});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SpaceHeader(space: space),
        const SizedBox(height: 24),
        _SettingsSection(
          title: 'Opciones',
          children: [
            _SettingsTile(
              icon: Icons.receipt_long,
              title: 'Gastos',
              subtitle: 'Ver y gestionar gastos',
              onTap: () => context.push('/space/$spaceId/expenses'),
            ),
            _SettingsTile(
              icon: Icons.account_balance_wallet,
              title: 'Presupuesto',
              subtitle: 'Configurar límites de gasto',
              onTap: () => context.push('/space/$spaceId/budget'),
            ),
            _SettingsTile(
              icon: Icons.category,
              title: 'Categorías',
              subtitle: 'Gestionar categorías',
              onTap: () => context.push('/categories'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SettingsSection(
          title: 'Miembros',
          children: [
            _SettingsTile(
              icon: Icons.people,
              title: 'Gestionar Miembros',
              subtitle: '${space.members.length} miembros',
              onTap: () {},
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SettingsSection(
          title: 'Danger Zone',
          children: [
            _SettingsTile(
              icon: Icons.delete_outline,
              title: 'Eliminar Espacio',
              subtitle: 'Esta acción no se puede deshacer',
              textColor: Colors.red,
              onTap: () => _showDeleteDialog(context),
            ),
          ],
        ),
      ],
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Espacio'),
        content: const Text('¿Estás seguro de que quieres eliminar este espacio? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              context.go('/dashboard');
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _SpaceHeader extends StatelessWidget {
  final SpaceModel space;

  const _SpaceHeader({required this.space});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                space.type == 'personal' ? Icons.person : 
                space.type == 'couple' ? Icons.favorite : Icons.group,
                color: Theme.of(context).colorScheme.primary,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    space.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${space.type == 'personal' ? 'Personal' : space.type == 'couple' ? 'En Pareja' : 'Grupo'} · ${space.currency}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        Card(
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? textColor;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: textColor),
      title: Text(title, style: TextStyle(color: textColor)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
