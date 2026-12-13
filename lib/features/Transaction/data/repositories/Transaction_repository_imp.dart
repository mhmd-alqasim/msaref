import 'package:dartz/dartz.dart';
import 'package:msaref/core/error/exceptions.dart';
import 'package:msaref/core/error/failures.dart';
import 'package:msaref/features/transaction/data/datasources/transaction_local_datasource.dart';
import 'package:msaref/features/transaction/data/models/transaction_model.dart';
import 'package:msaref/features/transaction/domain/entities/transaction_entity.dart';
import 'package:msaref/features/transaction/domain/repositories/transaction_repository.dart';
import 'package:msaref/features/wallet/data/datasources/wallet_local_datasource.dart';

class TransactionRepositoryImp extends TransactionRepository {
  final TransactionLocalDataSource dataSource;
  final WalletLocalDatasource walletData;
  TransactionRepositoryImp({
    required this.dataSource,
    required this.walletData,
  });
  @override
  Future<Either<Failure, Unit>> addTransaction(
    TransactionEntity transaction,
  ) async {
    try {
      if (transaction.type == 'expense') {
        final wallet = await walletData.getWalletById(transaction.walletId);
        if (wallet == null) {
          return Left(CacheFailure('المحفظة غير موجودة'));
        }
        if (wallet.balance < transaction.amount) {
          return const Left(
            ValidationFailure('الرصيد غير كافٍ'), // ← نرجع Failure
          );
        }
      }
      final model = TransactionModel.fromEntity(transaction);
      await dataSource.addTransaction(model);
      await _updateWalletBalance(transaction);
      return const Right(unit);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteTransaction(String id) async {
    try {
      // ① اجلب المعاملة قبل حذفها
      final transaction = await dataSource.getTransactionById(id);
      if (transaction == null) {
        return const Left(CacheFailure('المعاملة غير موجودة'));
      }

      // ② احذفها
      await dataSource.deleteTransaction(id);

      // ③ اعكس أثرها على الرصيد
      final wallet = await walletData.getWalletById(transaction.walletId);
      if (wallet != null) {
        final newBalance = transaction.type == 'income'
            ? wallet.balance - transaction.amount
            : wallet.balance + transaction.amount;

        await walletData.updateBalance(
          walletId: wallet.id,
          newBalance: newBalance,
        );
      }

      return const Right(unit);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<TransactionEntity>>>
  getRecentTransactions() async {
    try {
      final transactions = await dataSource.getRecentTransactions();
      return Right(transactions);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<TransactionEntity>>> getTransactions(
    String walletId,
  ) async {
    try {
      final transactions = await dataSource.getTransactions(walletId);
      return Right(transactions);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<TransactionEntity>>> getAllTransactions() async {
    try {
      final transactions = await dataSource.getAllTransactions();
      return Right(transactions);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  Future<void> _updateWalletBalance(TransactionEntity transaction) async {
    final walletMap = await walletData.getWalletById(transaction.walletId);
    if (walletMap == null) return;
    final currentBalance = walletMap.balance;

    final newbalance = transaction.type == 'income'
        ? currentBalance + transaction.amount
        : currentBalance - transaction.amount;

    await walletData.updateBalance(
      walletId: transaction.walletId,
      newBalance: newbalance,
    );
  }
}
