import 'package:dartz/dartz.dart';
import 'package:msaref/core/error/failures.dart';
import 'package:msaref/features/transaction/domain/entities/transaction_entity.dart';

abstract class TransactionRepository {
  Future<Either<Failure, List<TransactionEntity>>> getTransactions(
    String walletId,
  );
  //مشان نجيب اخر خمس معاملات للHOME
  Future<Either<Failure, List<TransactionEntity>>> getRecentTransactions();

  Future<Either<Failure, List<TransactionEntity>>> getAllTransactions();

  Future<Either<Failure, Unit>> addTransaction(TransactionEntity transaction);
  Future<Either<Failure, Unit>> deleteTransaction(String id);
}
