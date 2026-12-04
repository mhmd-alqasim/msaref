import 'package:dartz/dartz.dart';
import 'package:msaref/core/error/exceptions.dart';
import 'package:msaref/core/error/failures.dart';
import 'package:msaref/features/transaction/data/datasources/transaction_local_datasource.dart';
import 'package:msaref/features/transaction/data/models/transaction_model.dart';
import 'package:msaref/features/transaction/domain/entities/transaction_entity.dart';
import 'package:msaref/features/transaction/domain/repositories/transaction_repository.dart';

class TransactionRepositoryImp extends TransactionRepository {
  final TransactionLocalDataSource data;
  TransactionRepositoryImp(this.data);
  @override
  Future<Either<Failure, Unit>> addTransaction(
    TransactionEntity transaction,
  ) async {
    try {
      final model = TransactionModel.fromEntity(transaction);
      await data.addTransaction(model);
      return Right(unit);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteTransaction(String id) async {
    try {
      await data.deleteTransaction(id);
      return Right(unit);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<TransactionEntity>>> getRecentTransactions(
    String walletId,
  ) async {
    try {
      final transactions = await data.getRecentTransactions(walletId);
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
      final transactions = await data.getTransactions(walletId);
      return Right(transactions);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }
}
