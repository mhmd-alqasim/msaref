import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:msaref/features/category/domain/entities/category_entity.dart';
import 'package:msaref/features/transaction/domain/entities/transaction_entity.dart';
import 'package:msaref/features/transaction/presentaion/bloc/transaction_cubit.dart';
import 'package:msaref/features/transaction/presentaion/widget/transaction_tile.dart';

class DismissibleTransaction extends StatelessWidget {
  final TransactionEntity transaction;
  final String walletName;
  final CategoryEntity? category;

  const DismissibleTransaction({
    super.key,
    required this.transaction,
    required this.walletName,
    this.category,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(transaction.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmDelete(context),
      onDismissed: (_) =>
          context.read<TransactionCubit>().deleteTransaction(transaction.id),
      background: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      child: TransactionTile(
        transaction: transaction,
        walletName: walletName,
        category: category,
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف المعاملة'),
        content: const Text('هل أنت متأكد من حذف هذه المعاملة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    return res ?? false;
  }
}
