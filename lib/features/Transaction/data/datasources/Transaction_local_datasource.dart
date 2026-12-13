import 'package:msaref/features/transaction/data/models/transaction_model.dart';

abstract class TransactionLocalDataSource {
  Future<List<TransactionModel>> getTransactions(String walletid);
  Future<TransactionModel?> getTransactionById(String id);
  Future<List<TransactionModel>> getRecentTransactions();
  Future<List<TransactionModel>> getAllTransactions();
  Future<void> addTransaction(TransactionModel model);
  Future<void> deleteTransaction(String id);
}
