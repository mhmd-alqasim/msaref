import 'package:flutter/material.dart';
import 'package:msaref/features/category/domain/entities/category_entity.dart';
import 'package:msaref/features/transaction/domain/entities/transaction_entity.dart';

class TransactionTile extends StatelessWidget {
  final TransactionEntity transaction;
  final String walletName;
  final CategoryEntity? category;

  const TransactionTile({
    super.key,
    required this.transaction,
    required this.walletName,
    this.category,
  });

  bool get _isIncome => transaction.type == 'income';

  @override
  Widget build(BuildContext context) {
    final color = _isIncome ? Colors.green : Colors.red;
    final sign = _isIncome ? '+' : '-';
    final d = transaction.date;
    final dateText =
        '${d.year}-${d.month.toString().padLeft(2, '0')}'
        '-${d.day.toString().padLeft(2, '0')}';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        // ── السهم: نازل للمصروف، صاعد للدخل ──
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            _isIncome ? Icons.arrow_upward : Icons.arrow_downward,
            color: color,
            size: 20,
          ),
        ),

        // ── الوصف + أيقونة الفئة ──
        title: Row(
          children: [
            if (category != null) ...[
              Icon(category!.icon, size: 16, color: category!.color),
              const SizedBox(width: 6),
            ],
            Expanded(
              child: Text(
                transaction.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),

        // ── اسم المحفظة • التاريخ ──
        subtitle: Text(
          '$walletName • $dateText',
          style: const TextStyle(fontSize: 12),
        ),

        // ── المبلغ ──
        trailing: Text(
          '$sign${transaction.amount.toStringAsFixed(2)}',
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
