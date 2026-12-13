import 'package:msaref/features/transaction/domain/entities/transaction_entity.dart';

abstract class TransactionState {
  const TransactionState();
}

class TransactionInitial extends TransactionState {
  const TransactionInitial();
}

class TransactionLoading extends TransactionState {
  const TransactionLoading();
}

class TransactionLoaded extends TransactionState {
  final List<TransactionEntity> all;
  final String? typeFilter;

  const TransactionLoaded({required this.all, this.typeFilter});

  List<TransactionEntity> get filtered => typeFilter == null
      ? all
      : all.where((t) => t.type == typeFilter).toList();

  double get totalIncome => all
      .where((t) => t.type == 'income')
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalExpense => all
      .where((t) => t.type == 'expense')
      .fold(0.0, (sum, t) => sum + t.amount);

  double get net => totalIncome - totalExpense;
}

class TransactionSuccess extends TransactionState {
  final String message;
  const TransactionSuccess({required this.message});
}

class TransactionRecentLoaded extends TransactionState {
  final List<TransactionEntity> transactions;
  const TransactionRecentLoaded({required this.transactions});
}

class TransactionError extends TransactionState {
  final String errorMessage;

  const TransactionError({required this.errorMessage});
}
