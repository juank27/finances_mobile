import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/expense_model.dart';
import '../../data/repositories/expense_repository.dart';

final expenseDetailProvider = FutureProvider.family<ExpenseModel, String>((ref, expenseId) async {
  final repository = ref.watch(expenseRepositoryProvider);
  return repository.getById(expenseId);
});

class ExpenseDetailScreen extends ConsumerWidget {
  final String expenseId;

  const ExpenseDetailScreen({super.key, required this.expenseId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expenseAsync = ref.watch(expenseDetailProvider(expenseId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del Gasto'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _showDeleteDialog(context, ref),
          ),
        ],
      ),
      body: expenseAsync.when(
        data: (expense) => _ExpenseDetailContent(expense: expense),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Gasto'),
        content: const Text('¿Estás seguro de que quieres eliminar este gasto?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              context.pop();
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _ExpenseDetailContent extends StatelessWidget {
  final ExpenseModel expense;

  const _ExpenseDetailContent({required this.expense});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  '${expense.currency} ${expense.amount.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  expense.description,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _DetailSection(
          title: 'Detalles',
          children: [
            _DetailRow(label: 'Fecha', value: _formatDate(expense.date)),
            _DetailRow(label: 'Categoría', value: expense.categoryId),
            _DetailRow(label: 'Método de pago', value: _formatPaymentMethod(expense.paymentMethod)),
            _DetailRow(label: 'Tipo', value: expense.type == 'personal' ? 'Personal' : 'Compartido'),
            if (expense.isRecurring)
              _DetailRow(label: 'Recurrente', value: expense.recurrenceRule ?? 'Sí'),
          ],
        ),
        if (expense.type == 'shared') ...[
          const SizedBox(height: 16),
          _DetailSection(
            title: 'División',
            children: [
              _DetailRow(label: 'Método', value: _formatSplitMethod(expense.splitMethod)),
            ],
          ),
        ],
        const SizedBox(height: 16),
        _DetailSection(
          title: 'Información',
          children: [
            _DetailRow(label: 'Registrado por', value: expense.createdBy),
            _DetailRow(label: 'Fecha de creación', value: _formatDate(expense.createdAt ?? DateTime.now())),
          ],
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatPaymentMethod(String method) {
    switch (method) {
      case 'cash':
        return 'Efectivo';
      case 'card':
        return 'Tarjeta';
      case 'transfer':
        return 'Transferencia';
      default:
        return 'Otro';
    }
  }

  String _formatSplitMethod(String method) {
    switch (method) {
      case 'equal':
        return 'Equalitaria';
      case 'percentage':
        return 'Porcentajes';
      case 'fixed':
        return 'Montos fijos';
      default:
        return method;
    }
  }
}

class _DetailSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _DetailSection({required this.title, required this.children});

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

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      trailing: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
    );
  }
}
