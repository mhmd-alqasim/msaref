import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:msaref/core/router/app_router.dart';
import 'package:msaref/features/category/domain/entities/category_entity.dart';
import 'package:msaref/features/category/presentation/bloc/category_cubit.dart';
import 'package:msaref/features/category/presentation/bloc/category_state.dart';
import 'package:msaref/features/transaction/domain/entities/transaction_entity.dart';
import 'package:msaref/features/transaction/presentaion/bloc/transaction_cubit.dart';
import 'package:msaref/features/transaction/presentaion/bloc/transaction_state.dart';
import 'package:msaref/features/transaction/presentaion/widget/transaction_tile.dart';
import 'package:msaref/features/wallet/domain/entities/wallet_entity.dart';
import 'package:msaref/features/wallet/presentation/bloc/wallet_cubit.dart';

class RecentTransactionsSection extends StatelessWidget {
  final List<WalletEntity> wallets;
  const RecentTransactionsSection({super.key, required this.wallets});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── العنوان + عرض المزيد ──────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'آخر المعاملات',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () async {
                  await Navigator.pushNamed(context, AppRouter.transactions);
                  if (context.mounted) {
                    context.read<TransactionCubit>().loadRecentTransaction();
                    context.read<WalletCubit>().loadWallets();
                  }
                },
                child: const Text('عرض المزيد'),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // ── المحتوى ────────────────────────────
          BlocBuilder<TransactionCubit, TransactionState>(
            builder: (context, state) {
              if (state is TransactionRecentLoaded) {
                if (state.transactions.isEmpty) {
                  return const _EmptyTransactions();
                }
                return _buildList(context, state.transactions);
              }
              if (state is TransactionLoading) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    List<TransactionEntity> transactions,
  ) {
    // الفئات من CategoryCubit
    final categoryState = context.watch<CategoryCubit>().state;
    final categories = categoryState is CategoryLoadedState
        ? categoryState.categories
        : <CategoryEntity>[];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final tx = transactions[index];
        return TransactionTile(
          transaction: tx,
          walletName: _walletName(tx.walletId),
          category: _category(categories, tx.categoryId),
        );
      },
    );
  }

  String _walletName(String walletId) {
    final match = wallets.where((w) => w.id == walletId);
    return match.isEmpty ? '—' : match.first.name;
  }

  CategoryEntity? _category(List<CategoryEntity> list, String id) {
    final match = list.where((c) => c.id == id);
    return match.isEmpty ? null : match.first;
  }
}

class _EmptyTransactions extends StatelessWidget {
  const _EmptyTransactions();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'لا توجد معاملات بعد',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.grey),
      ),
    );
  }
}
