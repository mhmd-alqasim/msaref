import 'package:msaref/features/transaction/data/models/transaction_model.dart';

abstract class TransactionLocalDataSource {
  Future<List<TransactionModel>> getTransactions(String walletid);
  Future<List<TransactionModel>> getRecentTransactions(String walletid);

  Future<void> addTransaction(TransactionModel model);
  Future<void> deleteTransaction(String id);
}
