import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:msaref/features/transaction/presentaion/bloc/transaction_cubit.dart';

class FilterBar extends StatelessWidget {
  final String? selected;

  const FilterBar({super.key, required this.selected});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        const SizedBox(width: 8),

        _chip(context, label: 'الكل', value: null),
        const SizedBox(width: 8),
        _chip(context, label: 'الدخل', value: 'income'),
        const SizedBox(width: 8),
        _chip(context, label: 'المصروف', value: 'expense'),
      ],
    );
  }

  Widget _chip(
    BuildContext context, {
    required String label,
    required String? value,
  }) {
    return FilterChip(
      label: Text(label),
      selected: selected == value,
      showCheckmark: false,
      onSelected: (_) => context.read<TransactionCubit>().filterByType(
        value,
      ), // ✅ الأمر للـ Cubit
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
        side: BorderSide(color: Colors.grey.shade300),
      ),
    );
  }
}
