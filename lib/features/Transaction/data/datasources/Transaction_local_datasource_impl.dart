import 'package:msaref/core/database/database_helper.dart';
import 'package:msaref/core/error/exceptions.dart';
import 'package:msaref/core/utils/app_string.dart';
import 'package:msaref/features/transaction/data/datasources/transaction_local_datasource.dart';
import 'package:msaref/features/transaction/data/models/transaction_model.dart';

const String _transacionTable = 'transactions';

class TransactionLocalDataSourceImpl extends TransactionLocalDataSource {
  final DatabaseHelper databaseHelper;
  TransactionLocalDataSourceImpl(this.databaseHelper);

  @override
  Future<void> deleteTransaction(String id) {
    try {
      return databaseHelper.delete(
        _transacionTable,
        where: 'id=?',
        whereArgs: [id],
      );
    } catch (e) {
      throw CacheException(message: AppStrings.transactionDeleteError);
    }
  }

  @override
  Future<List<TransactionModel>> getRecentTransactions(String wallet) {
    try {
      final maps = databaseHelper.query(
        _transacionTable,
        where: 'wallet_id=?',
        whereArgs: [wallet],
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
        _transacionTable,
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
  Future<void> addTransaction(TransactionModel model) async {
    try {
      await databaseHelper.insert(_transacionTable, model.toMap());
    } catch (e) {
      throw CacheException(message: AppStrings.transactionAddError);
    }
  }
}
