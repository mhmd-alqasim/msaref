import 'package:equatable/equatable.dart';

enum BudgetPeriod {
  weekly,
  monthly,
  yearly,
  custom;

  static BudgetPeriod fromName(String? value) {
    return BudgetPeriod.values.firstWhere(
      (e) => e.name == value,
      orElse: () => BudgetPeriod.monthly,
    );
  }
}

class BudgetEntity extends Equatable {
  final String id;
  final String name;
  final String? description;
  final double amount;

  final BudgetPeriod period;
  final DateTime startDate;
  final DateTime endDate;
  final String? categoryId;
  final String? walletId;
  final double alertThreshold;
  final String? currencyCode;
  final DateTime createdAt;
  final DateTime updatedAt;

  const BudgetEntity({
    required this.id,
    required this.name,
    this.description,
    required this.amount,
    required this.period,
    required this.startDate,
    required this.endDate,
    this.categoryId,
    this.walletId,
    this.alertThreshold = 0.8,
    this.currencyCode,
    required this.createdAt,
    required this.updatedAt,
  });

  // ---------- Helpers ----------
  bool get isActive {
    final now = DateTime.now();
    return !now.isBefore(startDate) && !now.isAfter(endDate);
  }

  bool get isExpired => DateTime.now().isAfter(endDate);

  /// عدد أيام الفترة (1 على الأقل لتفادي القسمة على صفر)
  int get durationInDays =>
      endDate.difference(startDate).inDays.clamp(1, 1000000);

  /// يحسب endDate تلقائيًا للفترات الثابتة
  static DateTime computeEndDate(DateTime start, BudgetPeriod period) {
    switch (period) {
      case BudgetPeriod.weekly:
        return start.add(const Duration(days: 7));
      case BudgetPeriod.monthly:
        return DateTime(start.year, start.month + 1, start.day);
      case BudgetPeriod.yearly:
        return DateTime(start.year + 1, start.month, start.day);
      case BudgetPeriod.custom:
        return start; // المستخدم يحدد endDate صراحةً
    }
  }

  // ---------- copyWith ----------

  static const _sentinel = Object();

  BudgetEntity copyWith({
    String? id,
    String? name,
    Object? description = _sentinel,
    double? amount,
    BudgetPeriod? period,
    DateTime? startDate,
    DateTime? endDate,
    Object? categoryId = _sentinel,
    Object? walletId = _sentinel,
    double? alertThreshold,
    bool? rollover,
    bool? isArchived,
    Object? currencyCode = _sentinel,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BudgetEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: identical(description, _sentinel)
          ? this.description
          : description as String?,
      amount: amount ?? this.amount,
      period: period ?? this.period,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      categoryId: identical(categoryId, _sentinel)
          ? this.categoryId
          : categoryId as String?,
      walletId: identical(walletId, _sentinel)
          ? this.walletId
          : walletId as String?,
      alertThreshold: alertThreshold ?? this.alertThreshold,

      currencyCode: identical(currencyCode, _sentinel)
          ? this.currencyCode
          : currencyCode as String?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    amount,
    period,
    startDate,
    endDate,
    categoryId,
    walletId,
    alertThreshold,
    currencyCode,
    createdAt,
    updatedAt,
  ];
}
