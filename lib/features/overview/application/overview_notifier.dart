import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/entities/financial_summary.dart';
import '../../transactions/data/repositories/transactions_repository.dart';
import '../../../core/providers/providers.dart';

final selectedPeriodProvider =
    StateProvider<DateRange>((ref) => DateRange.currentMonth());

final financialSummaryProvider =
    FutureProvider<FinancialSummary>((ref) async {
  final repo = ref.watch(transactionsRepositoryProvider);
  final period = ref.watch(selectedPeriodProvider);
  final prevPeriod = DateRange.previousMonth();

  final current = await repo.getMonthlyTotals(
    start: period.start ?? DateTime(DateTime.now().year, DateTime.now().month, 1),
    end: period.end ?? DateTime.now(),
  );

  final previous = await repo.getMonthlyTotals(
    start: prevPeriod.start!,
    end: prevPeriod.end!,
  );

  final allTx = await repo.getAll(
    filter: TransactionsFilter(
      startDate: period.start,
      endDate: period.end,
    ),
  );

  return FinancialSummary(
    totalIncome: current['income'] ?? 0,
    totalExpense: current['expense'] ?? 0,
    transactionCount: allTx.length,
    period: period,
    previousPeriodIncome: previous['income'],
    previousPeriodExpense: previous['expense'],
  );
});

final analyticsDataProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(transactionsRepositoryProvider);
  final period = ref.watch(selectedPeriodProvider);

  final start = period.start ?? DateTime(DateTime.now().year, DateTime.now().month, 1);
  final end = period.end ?? DateTime.now();

  final dailyTotals = await repo.getDailyTotals(start: start, end: end);

  return {'dailyTotals': dailyTotals};
});
