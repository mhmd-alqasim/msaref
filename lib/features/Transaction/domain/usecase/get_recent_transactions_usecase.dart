import 'package:dartz/dartz.dart';
import 'package:msaref/core/error/failures.dart';
import 'package:msaref/core/usecases/usecase.dart';
import 'package:msaref/features/Transaction/domain/entities/transaction_entity.dart';
import 'package:msaref/features/Transaction/domain/repositories/transaction_repository.dart';

class GetRecentTransactionsUseCase
    extends UseCase<List<TransactionEntity>, String> {
  final TransactionRepository repository;
  GetRecentTransactionsUseCase(this.repository);

  @override
  Future<Either<Failure, List<TransactionEntity>>> call(String walletId) {
    return repository.getRecentTransactions(walletId);
  }
}
