class TransactionEntity {
  final String id;
  final String walletId;
  final String categoryId;
  final double amount;
  final String type;
  final String description;
  final String? note;
  final DateTime date;
  final DateTime createdAt;

  const TransactionEntity({
    required this.id,
    required this.walletId,
    required this.categoryId,
    required this.amount,
    required this.type,
    required this.description,
    this.note,
    required this.date,
    required this.createdAt,
  });

  TransactionEntity copyWith({
    String? id,
    String? walletId,
    String? categoryId,
    double? amount,
    String? type,
    String? description,
    String? note,
    DateTime? date,
  }) {
    return TransactionEntity(
      id: id ?? this.id,
      walletId: walletId ?? this.walletId,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      description: description ?? this.description,
      note: note ?? this.note,
      date: date ?? this.date,
      createdAt: createdAt,
    );
  }
}
