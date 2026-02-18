import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/space_model.dart';
import '../../data/repositories/space_repository.dart';

final createSpaceProvider = Provider((ref) => SpaceRepository(ref.watch(apiClientProvider)));
import '../shared/providers/auth_provider.dart';

class CreateSpaceScreen extends ConsumerStatefulWidget {
  const CreateSpaceScreen({super.key});

  @override
  ConsumerState<CreateSpaceScreen> createState() => _CreateSpaceScreenState();
}

class _CreateSpaceScreenState extends ConsumerState<CreateSpaceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _selectedType = 'personal';
  String _selectedCurrency = 'COP';
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _createSpace() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final repository = ref.read(spaceRepositoryProvider);
      await repository.create(
        name: _nameController.text.trim(),
        type: _selectedType,
        currency: _selectedCurrency,
      );
      if (mounted) {
        context.go('/dashboard');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear Espacio'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '¿Qué tipo de espacio quieres crear?',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 24),
            _SpaceTypeCard(
              type: 'personal',
              title: 'Personal',
              description: 'Gestiona tus finanzas individuales',
              icon: Icons.person,
              selected: _selectedType == 'personal',
              onTap: () => setState(() => _selectedType = 'personal'),
            ),
            const SizedBox(height: 12),
            _SpaceTypeCard(
              type: 'couple',
              title: 'En Pareja',
              description: 'Comparte gastos con tu pareja',
              icon: Icons.favorite,
              selected: _selectedType == 'couple',
              onTap: () => setState(() => _selectedType = 'couple'),
            ),
            const SizedBox(height: 12),
            _SpaceTypeCard(
              type: 'group',
              title: 'Grupo',
              description: 'Para roommates, amigos o familia',
              icon: Icons.group,
              selected: _selectedType == 'group',
              onTap: () => setState(() => _selectedType = 'group'),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nombre del espacio',
                hintText: 'Ej: Mis Gastos, Casa, Viaje...',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Por favor ingresa un nombre';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            Text(
              'Moneda',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _CurrencyChip(
                  currency: 'COP',
                  selected: _selectedCurrency == 'COP',
                  onTap: () => setState(() => _selectedCurrency = 'COP'),
                ),
                const SizedBox(width: 8),
                _CurrencyChip(
                  currency: 'USD',
                  selected: _selectedCurrency == 'USD',
                  onTap: () => setState(() => _selectedCurrency = 'USD'),
                ),
                const SizedBox(width: 8),
                _CurrencyChip(
                  currency: 'EUR',
                  selected: _selectedCurrency == 'EUR',
                  onTap: () => setState(() => _selectedCurrency = 'EUR'),
                ),
              ],
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : _createSpace,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Crear Espacio'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpaceTypeCard extends StatelessWidget {
  final String type;
  final String title;
  final String description;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SpaceTypeCard({
    required this.type,
    required this.title,
    required this.description,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: selected ? 2 : 0,
      color: selected ? Theme.of(context).colorScheme.primary.withOpacity(0.1) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? Theme.of(context).colorScheme.primary : Colors.grey.shade300,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: selected
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: selected ? Colors.white : Colors.grey.shade600,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Icon(
                  Icons.check_circle,
                  color: Theme.of(context).colorScheme.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurrencyChip extends StatelessWidget {
  final String currency;
  final bool selected;
  final VoidCallback onTap;

  const _CurrencyChip({
    required this.currency,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(currency),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: Theme.of(context).colorScheme.primary,
      labelStyle: TextStyle(
        color: selected ? Colors.white : null,
        fontWeight: selected ? FontWeight.bold : null,
      ),
    );
  }
}
