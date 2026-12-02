import 'package:dartz/dartz.dart';
import 'package:msaref/core/error/failures.dart';
import 'package:msaref/core/usecases/usecase.dart';
import 'package:msaref/features/transaction/domain/repositories/transaction_repository.dart';

class DeleteTransactionParams {
  final String id;
  const DeleteTransactionParams(this.id);
}

class DeleteTransactionUseCase extends UseCase<Unit, DeleteTransactionParams> {
  final TransactionRepository repository;
  DeleteTransactionUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(DeleteTransactionParams params) {
    return repository.deleteTransaction(params.id);
  }
}
