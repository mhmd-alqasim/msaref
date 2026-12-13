import 'package:msaref/core/database/database_helper.dart';
import 'package:msaref/core/error/exceptions.dart';
import 'package:msaref/core/utils/app_string.dart';
import 'package:msaref/features/transaction/data/datasources/transaction_local_datasource.dart';
import 'package:msaref/features/transaction/data/models/transaction_model.dart';

const String _transactionsTable = 'transactions';

class TransactionLocalDataSourceImpl extends TransactionLocalDataSource {
  final DatabaseHelper databaseHelper;
  TransactionLocalDataSourceImpl(this.databaseHelper);

  @override
  Future<List<TransactionModel>> getRecentTransactions() {
    try {
      final maps = databaseHelper.query(
        _transactionsTable,
        orderBy: 'created_at DESC',
        limit: 5,
      );

      return maps.then(
        (list) => list.map((map) => TransactionModel.fromMap(map)).toList(),
      );
    } catch (e) {
      throw CacheException(message: AppStrings.transactionLoadError);
    }
  }

  @override
  Future<List<TransactionModel>> getTransactions(String wallet) {
    try {
      final maps = databaseHelper.query(
        _transactionsTable,
        where: 'wallet_id=?',
        whereArgs: [wallet],
        orderBy: 'created_at DESC',
      );

      return maps.then(
        (list) => list.map((map) => TransactionModel.fromMap(map)).toList(),
      );
    } catch (e) {
      throw CacheException(message: AppStrings.transactionLoadError);
    }
  }

  @override
  Future<TransactionModel?> getTransactionById(String id) async {
    try {
      final maps = await databaseHelper.query(
        _transactionsTable,
        where: 'id = ?',
        whereArgs: [id],
      );
      if (maps.isEmpty) return null;
      return TransactionModel.fromMap(maps.first);
    } catch (e) {
      throw CacheException(message: AppStrings.transactionLoadError);
    }
  }

  @override
  Future<void> addTransaction(TransactionModel model) async {
    try {
      await databaseHelper.insert(_transactionsTable, model.toMap());
    } catch (e) {
      throw CacheException(message: AppStrings.transactionAddError);
    }
  }

  @override
  Future<List<TransactionModel>> getAllTransactions() async {
    try {
      final maps = await databaseHelper.query(
        _transactionsTable,
        orderBy: 'date DESC, created_at DESC',
      );
      return maps.map((map) => TransactionModel.fromMap(map)).toList();
    } catch (e) {
      throw CacheException(message: AppStrings.transactionLoadError);
    }
  }

  @override
  Future<void> deleteTransaction(String id) {
    try {
      return databaseHelper.delete(
        _transactionsTable,
        where: 'id=?',
        whereArgs: [id],
      );
    } catch (e) {
      throw CacheException(message: AppStrings.transactionDeleteError);
    }
  }
}
