import 'package:dartz/dartz.dart';
import 'package:msaref/core/error/failures.dart';
import 'package:msaref/core/usecases/usecase.dart';
import 'package:msaref/features/Transaction/domain/entities/transaction_entity.dart';
import 'package:msaref/features/Transaction/domain/repositories/transaction_repository.dart';

class AddTransactionUseCase extends UseCase<Unit, TransactionEntity> {
  final TransactionRepository repository;
  AddTransactionUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(TransactionEntity params) {
    return repository.addTransaction(params);
  }
}
