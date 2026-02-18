import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/expense_model.dart';
import '../../data/models/category_model.dart';
import '../../data/repositories/expense_repository.dart';
import '../../data/repositories/category_repository.dart';
import '../shared/providers/auth_provider.dart';

final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  final repository = ref.watch(categoryRepositoryProvider);
  return repository.getAll();
});

class AddExpenseScreen extends ConsumerStatefulWidget {
  final String spaceId;

  const AddExpenseScreen({super.key, required this.spaceId});

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  String _selectedCurrency = 'COP';
  String _selectedCategoryId = '';
  String _selectedPaymentMethod = 'cash';
  String _selectedType = 'personal';
  String _selectedSplitMethod = 'equal';
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  Future<void> _saveExpense() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una categoría')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final repository = ref.read(expenseRepositoryProvider);
      await repository.create(
        spaceId: widget.spaceId,
        amount: double.parse(_amountController.text),
        currency: _selectedCurrency,
        description: _descriptionController.text.trim(),
        categoryId: _selectedCategoryId,
        date: _selectedDate,
        paymentMethod: _selectedPaymentMethod,
        type: _selectedType,
        paidBy: 'current_user',
        splitMethod: _selectedSplitMethod,
      );
      if (mounted) {
        context.pop();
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
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agregar Gasto'),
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
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              decoration: InputDecoration(
                labelText: 'Monto',
                prefixText: _selectedCurrency == 'COP' ? '\$' : _selectedCurrency == 'USD' ? '\$' : '€',
                prefixStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Ingresa un monto';
                }
                if (double.tryParse(value) == null) {
                  return 'Monto inválido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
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
            const SizedBox(height: 24),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                hintText: '¿En qué gastaste?',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Ingresa una descripción';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            Text(
              'Categoría',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            categoriesAsync.when(
              data: (categories) => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: categories.map((cat) => _CategoryChip(
                  category: cat,
                  selected: _selectedCategoryId == cat.id,
                  onTap: () => setState(() => _selectedCategoryId = cat.id),
                )).toList(),
              ),
              loading: () => const CircularProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
            ),
            const SizedBox(height: 24),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Fecha'),
              subtitle: Text(
                '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: _selectDate,
            ),
            const Divider(),
            const SizedBox(height: 16),
            Text(
              'Método de pago',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                _PaymentMethodChip(
                  method: 'cash',
                  label: 'Efectivo',
                  icon: Icons.money,
                  selected: _selectedPaymentMethod == 'cash',
                  onTap: () => setState(() => _selectedPaymentMethod = 'cash'),
                ),
                _PaymentMethodChip(
                  method: 'card',
                  label: 'Tarjeta',
                  icon: Icons.credit_card,
                  selected: _selectedPaymentMethod == 'card',
                  onTap: () => setState(() => _selectedPaymentMethod = 'card'),
                ),
                _PaymentMethodChip(
                  method: 'transfer',
                  label: 'Transferencia',
                  icon: Icons.swap_horiz,
                  selected: _selectedPaymentMethod == 'transfer',
                  onTap: () => setState(() => _selectedPaymentMethod = 'transfer'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Tipo de gasto',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _TypeCard(
                    title: 'Personal',
                    icon: Icons.person,
                    selected: _selectedType == 'personal',
                    onTap: () => setState(() => _selectedType = 'personal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TypeCard(
                    title: 'Compartido',
                    icon: Icons.people,
                    selected: _selectedType == 'shared',
                    onTap: () => setState(() => _selectedType = 'shared'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : _saveExpense,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Guardar Gasto'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrencyChip extends StatelessWidget {
  final String currency;
  final bool selected;
  final VoidCallback onTap;

  const _CurrencyChip({required this.currency, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(currency),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: Theme.of(context).colorScheme.primary,
      labelStyle: TextStyle(color: selected ? Colors.white : null),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final CategoryModel category;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({required this.category, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(category.icon),
          const SizedBox(width: 4),
          Text(category.name),
        ],
      ),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
      checkmarkColor: Theme.of(context).colorScheme.primary,
    );
  }
}

class _PaymentMethodChip extends StatelessWidget {
  final String method;
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentMethodChip({
    required this.method,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 4),
          Text(label),
        ],
      ),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
      checkmarkColor: Theme.of(context).colorScheme.primary,
    );
  }
}

class _TypeCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _TypeCard({required this.title, required this.icon, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: selected ? 2 : 0,
      color: selected ? Theme.of(context).colorScheme.primary.withOpacity(0.1) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? Theme.of(context).colorScheme.primary : Colors.grey.shade300,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, size: 32, color: selected ? Theme.of(context).colorScheme.primary : Colors.grey),
              const SizedBox(height: 8),
              Text(title, style: TextStyle(fontWeight: selected ? FontWeight.bold : null)),
            ],
          ),
        ),
      ),
    );
  }
}
