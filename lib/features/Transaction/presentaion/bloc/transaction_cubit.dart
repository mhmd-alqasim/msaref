import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:msaref/core/usecases/usecase.dart';
import 'package:msaref/core/utils/app_string.dart';
import 'package:msaref/features/transaction/domain/entities/transaction_entity.dart';
import 'package:msaref/features/transaction/domain/usecase/add_transaction_usecase.dart';
import 'package:msaref/features/transaction/domain/usecase/delete_transaction_usecase.dart';
import 'package:msaref/features/transaction/domain/usecase/get_all_transactions_usecase.dart';
import 'package:msaref/features/transaction/domain/usecase/get_recent_transactions_usecase.dart';
import 'package:msaref/features/transaction/domain/usecase/get_transactions_usecase.dart';
import 'package:msaref/features/transaction/presentaion/bloc/transaction_state.dart';
import 'package:uuid/uuid.dart';

class TransactionCubit extends Cubit<TransactionState> {
  final GetTransactionsUseCase _getTransactions;
  final AddTransactionUseCase _addTransaction;
  final DeleteTransactionUseCase _deleteTransaction;
  final GetRecentTransactionsUseCase _getRecentTransactions;
  final GetAllTransactionsUseCase _getAllTransactions;
  TransactionCubit({
    required this._getTransactions,
    required this._addTransaction,
    required this._deleteTransaction,
    required this._getRecentTransactions,
    required this._getAllTransactions,
  }) : super(const TransactionInitial());
  //================ load transactions
  Future loadTransaction(String walletid) async {
    emit(TransactionLoading());
    final result = await _getTransactions(walletid);
    result.fold(
      (failure) => emit(TransactionError(errorMessage: failure.message)),
      (transactions) =>
          emit(TransactionLoaded(all: transactions, typeFilter: null)),
    );
  }

  //=============== load recent transactions
  Future loadRecentTransaction() async {
    emit(TransactionLoading());
    final result = await _getRecentTransactions(const NoParams());
    result.fold(
      (failure) => emit(TransactionError(errorMessage: failure.message)),
      (transactions) =>
          emit(TransactionRecentLoaded(transactions: transactions)),
    );
  }

  //================ add transaction
  Future addTransaction({
    required String walletId,
    required String categoryId,
    required double amount,
    required String type,
    required String description,
    String? note,
  }) async {
    emit(const TransactionLoading());
    final transaction = TransactionEntity(
      id: const Uuid().v4(),
      walletId: walletId,
      categoryId: categoryId,
      amount: amount,
      type: type,
      description: description,
      note: note,
      date: DateTime.now(),
      createdAt: DateTime.now(),
    );
    final result = await _addTransaction(transaction);
    result.fold(
      (failure) => emit(TransactionError(errorMessage: failure.message)),
      (_) async {
        emit(const TransactionSuccess(message: AppStrings.transactionAdded));
      },
    );
  }

  //================ delete transaction
  Future deleteTransaction(String id) async {
    emit(TransactionLoading());
    final result = await _deleteTransaction(DeleteTransactionParams(id));
    result.fold(
      (failure) => emit(TransactionError(errorMessage: failure.message)),
      (_) async {
        emit(const TransactionSuccess(message: AppStrings.transactionDeleted));
        await loadAllTransactions();
      },
    );
  }

  //================ load all transactions
  Future loadAllTransactions() async {
    emit(const TransactionLoading());
    final result = await _getAllTransactions(const NoParams());
    result.fold(
      (failure) => emit(TransactionError(errorMessage: failure.message)),
      (transactions) =>
          emit(TransactionLoaded(all: transactions, typeFilter: null)),
    );
  }

  void filterByType(String? type) {
    final current = state;
    if (current is TransactionLoaded) {
      emit(TransactionLoaded(all: current.all, typeFilter: type));
    }
  }
}
