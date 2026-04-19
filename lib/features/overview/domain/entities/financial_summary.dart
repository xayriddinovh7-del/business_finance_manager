import 'package:equatable/equatable.dart';

class FinancialSummary extends Equatable {
  const FinancialSummary({
    required this.totalIncome,
    required this.totalExpense,
    required this.transactionCount,
    required this.period,
    this.previousPeriodIncome,
    this.previousPeriodExpense,
  });

  final double totalIncome;
  final double totalExpense;
  final int transactionCount;
  final DateRange period;
  final double? previousPeriodIncome;
  final double? previousPeriodExpense;

  double get netBalance => totalIncome - totalExpense;

  double? get incomeChangePercent {
    if (previousPeriodIncome == null || previousPeriodIncome == 0) return null;
    return ((totalIncome - previousPeriodIncome!) / previousPeriodIncome!) * 100;
  }

  double? get expenseChangePercent {
    if (previousPeriodExpense == null || previousPeriodExpense == 0) return null;
    return ((totalExpense - previousPeriodExpense!) / previousPeriodExpense!) * 100;
  }

  bool get isEmpty => transactionCount == 0;

  static const empty = FinancialSummary(
    totalIncome: 0,
    totalExpense: 0,
    transactionCount: 0,
    period: DateRange(start: null, end: null),
  );

  @override
  List<Object?> get props => [
        totalIncome, totalExpense, transactionCount, period,
        previousPeriodIncome, previousPeriodExpense,
      ];
}

class DateRange extends Equatable {
  const DateRange({required this.start, required this.end});

  final DateTime? start;
  final DateTime? end;

  static DateRange currentMonth() {
    final now = DateTime.now();
    return DateRange(
      start: DateTime(now.year, now.month, 1),
      end: DateTime(now.year, now.month + 1, 0, 23, 59, 59),
    );
  }

  static DateRange previousMonth() {
    final now = DateTime.now();
    final prev = DateTime(now.year, now.month - 1, 1);
    return DateRange(
      start: prev,
      end: DateTime(now.year, now.month, 0, 23, 59, 59),
    );
  }

  @override
  List<Object?> get props => [start, end];
}
