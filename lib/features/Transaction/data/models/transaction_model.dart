import 'package:msaref/features/transaction/domain/entities/transaction_entity.dart';

class TransactionModel extends TransactionEntity {
  const TransactionModel({
    required super.id,
    required super.walletId,
    required super.categoryId,
    required super.amount,
    required super.type,
    required super.description,
    super.note,
    required super.date,
    required super.createdAt,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as String,
      walletId: map['wallet_id'] as String,
      categoryId: map['category_id'] as String,
      amount: map['amount'] as double,
      type: map['type'] as String,
      description: map['description'] as String,
      note: map['note'] as String?,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'wallet_id': walletId,
      'category_id': categoryId,
      'amount': amount,
      'type': type,
      'description': description,
      'note': note,
      'date': date.millisecondsSinceEpoch,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory TransactionModel.fromEntity(TransactionEntity e) {
    return TransactionModel(
      id: e.id,
      walletId: e.walletId,
      categoryId: e.categoryId,
      amount: e.amount,
      type: e.type,
      description: e.description,
      note: e.note,
      date: e.date,
      createdAt: e.createdAt,
    );
  }
}
