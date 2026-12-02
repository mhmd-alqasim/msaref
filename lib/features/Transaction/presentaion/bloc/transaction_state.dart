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
  final List<TransactionEntity> transactions;
  const TransactionLoaded({required this.transactions});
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
