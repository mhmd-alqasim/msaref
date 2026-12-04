import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:msaref/features/category/presentation/bloc/category_cubit.dart';
import 'package:msaref/features/transaction/presentaion/bloc/transaction_cubit.dart';
import 'package:msaref/features/transaction/presentaion/widget/add_transaction_bottom_sheet.dart';
import 'package:msaref/features/wallet/domain/entities/wallet_entity.dart';
import 'package:msaref/features/wallet/presentation/bloc/wallet_cubit.dart';
import 'package:msaref/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:msaref/injection_container.dart' as di;

class WalletSelectorBottomSheet extends StatelessWidget {
  const WalletSelectorBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocProvider(
      create: (_) => di.sl<WalletCubit>()..loadWallets(),
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.background,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Handle ─────────────────────────────
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            const SizedBox(height: 16),

            // ── العنوان ────────────────────────────
            Text(
              'اختر المحفظة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colorScheme.onBackground,
              ),
            ),

            const SizedBox(height: 16),

            // ── قائمة المحافظ ──────────────────────
            BlocBuilder<WalletCubit, WalletState>(
              builder: (context, state) {
                if (state is WalletLoading) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(),
                  );
                }

                if (state is WalletLoaded) {
                  if (state.wallets.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(32),
                      child: Text('لا توجد محافظ - أضف محفظة أولاً'),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.wallets.length,
                    itemBuilder: (context, index) {
                      final wallet = state.wallets[index];
                      return _WalletItem(wallet: wallet);
                    },
                  );
                }

                return const SizedBox.shrink();
              },
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ── Wallet Item ───────────────────────────────────────
class _WalletItem extends StatelessWidget {
  final WalletEntity wallet;
  const _WalletItem({required this.wallet});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      onTap: () => _openAddTransaction(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: CircleAvatar(
        backgroundColor: colorScheme.primary.withOpacity(0.1),
        child: Icon(Icons.account_balance_wallet, color: colorScheme.primary),
      ),
      title: Text(
        wallet.name,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        '${wallet.currency} ${wallet.balance.toStringAsFixed(2)}',
        style: TextStyle(
          color: wallet.balance >= 0 ? Colors.green : Colors.red,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: colorScheme.onBackground.withOpacity(0.5),
      ),
    );
  }

  void _openAddTransaction(BuildContext context) {
    Navigator.pop(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => di.sl<TransactionCubit>()),
          BlocProvider(create: (_) => di.sl<CategoryCubit>()..loadCategory()),
        ],
        child: AddTransactionBottomSheet(walletId: wallet.id),
      ),
    );
  }
}
