import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:msaref/core/utils/empty_state.dart';
import 'package:msaref/features/category/domain/entities/category_entity.dart';
import 'package:msaref/features/category/presentation/bloc/category_cubit.dart';
import 'package:msaref/features/category/presentation/bloc/category_state.dart';
import 'package:msaref/features/transaction/domain/entities/transaction_entity.dart';
import 'package:msaref/features/transaction/presentaion/bloc/transaction_cubit.dart';
import 'package:msaref/features/transaction/presentaion/bloc/transaction_state.dart';
import 'package:msaref/features/transaction/presentaion/widget/dismissible_transaction.dart';
import 'package:msaref/features/transaction/presentaion/widget/filter_bar.dart';
import 'package:msaref/features/transaction/presentaion/widget/show_add_transaction.dart';
import 'package:msaref/features/transaction/presentaion/widget/summary_card.dart';
import 'package:msaref/features/wallet/domain/entities/wallet_entity.dart';
import 'package:msaref/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:msaref/features/wallet/presentation/bloc/wallet_state.dart';

class TransactionsPage extends StatelessWidget {
  const TransactionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _Transactionview();
  }
}

class _Transactionview extends StatelessWidget {
  const _Transactionview();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: colorScheme.primary,
        child: const Icon(Icons.add, color: Colors.white),

        onPressed: () async {
          final added = await showAddTransaction(context);
          if (added && context.mounted) {
            context.read<WalletCubit>().loadWallets();
            context.read<TransactionCubit>().loadAllTransactions();
          }
        },
      ),
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'المعاملات',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: BlocConsumer<TransactionCubit, TransactionState>(
        buildWhen: (_, s) => s is TransactionLoaded || s is TransactionLoading,
        listener: (context, state) {
          if (state is TransactionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
          }
          if (state is TransactionError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is TransactionLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is TransactionLoaded) {
            return _buildContext(context, state);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildContext(BuildContext context, TransactionLoaded state) {
    final walletState = context.watch<WalletCubit>().state;
    final wallets = walletState is WalletLoaded
        ? walletState.wallets
        : <WalletEntity>[];

    final categoryState = context.watch<CategoryCubit>().state;
    final categories = categoryState is CategoryLoadedState
        ? categoryState.categories
        : <CategoryEntity>[];

    final grouped = _groupByDate(state.filtered);
    return RefreshIndicator(
      onRefresh: () async {
        await context.read<TransactionCubit>().loadAllTransactions();
      },
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: SummaryCard(state: state)),
          SliverToBoxAdapter(child: FilterBar(selected: state.typeFilter)),
          if (state.filtered.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.receipt_long_rounded,
                title: 'لا يوجد معاملات',
                text: 'ابدأ بإضافة أول معاملة لك',
              ),
            )
          else
            ..._buildGroupedSlivers(context, grouped, wallets, categories),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
        physics: const AlwaysScrollableScrollPhysics(),
      ),
    );
  }

  List<Widget> _buildGroupedSlivers(
    BuildContext context,
    Map<String, List<TransactionEntity>> grouped,
    List<WalletEntity> wallets,
    List<CategoryEntity> categories,
  ) {
    final slivers = <Widget>[];

    for (final entry in grouped.entries) {
      slivers.add(SliverToBoxAdapter(child: _DateHeader(label: entry.key)));
      slivers.add(
        SliverList.separated(
          itemCount: entry.value.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, i) {
            final tx = entry.value[i];
            return DismissibleTransaction(
              transaction: tx,
              walletName: _walletName(wallets, tx.walletId),
              category: _category(categories, tx.categoryId),
            );
          },
        ),
      );
    }
    return slivers;
  }

  String _walletName(List<WalletEntity> wallets, String id) {
    final match = wallets.where((w) => w.id == id);
    return match.isEmpty ? '—' : match.first.name;
  }

  CategoryEntity? _category(List<CategoryEntity> list, String id) {
    final match = list.where((c) => c.id == id);
    return match.isEmpty ? null : match.first;
  }
}

class _DateHeader extends StatelessWidget {
  final String label;
  const _DateHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade600,
          fontSize: 13,
        ),
      ),
    );
  }
}

Map<String, List<TransactionEntity>> _groupByDate(
  List<TransactionEntity> txns,
) {
  final sorted = [...txns]..sort((a, b) => b.date.compareTo(a.date));
  final map = <String, List<TransactionEntity>>{};
  for (final t in sorted) {
    map.putIfAbsent(_dateLabel(t.date), () => []).add(t);
  }
  return map;
}

String _dateLabel(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final d = DateTime(date.year, date.month, date.day);
  final diff = today.difference(d).inDays;
  if (diff == 0) return 'اليوم';
  if (diff == 1) return 'أمس';
  if (diff < 7) return 'منذ $diff أيام';
  return '${date.day}/${date.month}/${date.year}';
}
