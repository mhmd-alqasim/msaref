import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:msaref/features/category/presentation/bloc/category_cubit.dart';
import 'package:msaref/features/transaction/presentaion/bloc/transaction_cubit.dart';
import 'package:msaref/features/transaction/presentaion/widget/add_transaction_bottom_sheet.dart';
import 'package:msaref/features/transaction/presentaion/widget/wallet_selector_bottom_sheet.dart';
import 'package:msaref/features/wallet/domain/entities/wallet_entity.dart';
import 'package:msaref/injection_container.dart' as di;

Future<bool> showAddTransaction(BuildContext context) async {
  final wallet = await showModalBottomSheet<WalletEntity>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const WalletSelectorBottomSheet(),
  );
  if (wallet == null || !context.mounted) return false;

  final added = await showModalBottomSheet<bool>(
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
  return added == true;
}
