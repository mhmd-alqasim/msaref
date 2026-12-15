import 'package:msaref/features/budget/domain/entities/budget_entity.dart';

class BudgetModel extends BudgetEntity {
  const BudgetModel({
    required super.id,
    required super.name,
    required super.amount,
    required super.period,
    required super.startDate,

    required super.endDate,
    required super.createdAt,
    required super.updatedAt,
  });
}
