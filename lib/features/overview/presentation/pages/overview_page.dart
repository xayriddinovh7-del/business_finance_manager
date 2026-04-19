import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/routing/app_router.dart';
import '../../application/overview_notifier.dart';
import '../../domain/entities/financial_summary.dart';
import '../../../transactions/application/transactions_notifier.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../widgets/metric_card.dart';
import '../widgets/quick_add_form.dart';

class OverviewPage extends ConsumerWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(financialSummaryProvider);
    final recentAsync = ref.watch(recentTransactionsProvider);

    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: summaryAsync.when(
        loading: () => const _LoadingOverview(),
        error: (err, _) => Center(
          child: Text('Xato: $err',
              style: Theme.of(context).textTheme.bodyMedium),
        ),
        data: (summary) => _OverviewContent(
          summary: summary,
          recentAsync: recentAsync,
          ref: ref,
        ),
      ),
    );
  }
}

class _OverviewContent extends StatelessWidget {
  const _OverviewContent({
    required this.summary,
    required this.recentAsync,
    required this.ref,
  });

  final FinancialSummary summary;
  final AsyncValue<List<Transaction>> recentAsync;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.sizeOf(context).width < 1100;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (summary.isEmpty) ...[
            const OnboardingBanner(),
            const SizedBox(height: 24),
          ],
          _PeriodHeader(summary: summary, ref: ref),
          const SizedBox(height: 20),
          _MetricGrid(summary: summary),
          const SizedBox(height: 24),
          if (isNarrow) ...[
            QuickAddForm(
              onSuccess: () {
                ref.invalidate(financialSummaryProvider);
                ref.invalidate(recentTransactionsProvider);
              },
            ),
            const SizedBox(height: 24),
            _RecentActivity(recentAsync: recentAsync),
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 5,
                  child: QuickAddForm(
                    onSuccess: () {
                      ref.invalidate(financialSummaryProvider);
                      ref.invalidate(recentTransactionsProvider);
                    },
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  flex: 4,
                  child: _RecentActivity(recentAsync: recentAsync),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _PeriodHeader extends StatelessWidget {
  const _PeriodHeader({required this.summary, required this.ref});

  final FinancialSummary summary;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final period = summary.period;
    final label = period.start != null
        ? DateFormatter.monthYear(period.start!)
        : 'Joriy oy';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Moliyaviy Sog\'lom',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textTertiary,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        _HealthScore(summary: summary),
      ],
    );
  }
}

class _HealthScore extends StatelessWidget {
  const _HealthScore({required this.summary});

  final FinancialSummary summary;

  @override
  Widget build(BuildContext context) {
    if (summary.isEmpty) return const SizedBox.shrink();

    final ratio = summary.totalIncome > 0
        ? (summary.netBalance / summary.totalIncome * 100).clamp(-100, 100)
        : 0.0;

    final (label, color) = ratio >= 50
        ? ('Zo\'r', AppColors.success)
        : ratio >= 20
            ? ('Yaxshi', AppColors.primary400)
            : ratio >= 0
                ? ("Muvozanat", AppColors.warning)
                : ('Ehtiyot', AppColors.danger);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.summary});

  final FinancialSummary summary;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 600;
    final isTablet = width >= 600 && width < 1100;

    final cards = [
      MetricCard(
        label: 'JAMI DAROMAD',
        amount: summary.totalIncome,
        icon: Icons.trending_up_rounded,
        gradient: AppColors.incomeGradient,
        iconBg: AppColors.income,
        changePercent: summary.incomeChangePercent,
      ),
      MetricCard(
        label: 'JAMI XARAJAT',
        amount: summary.totalExpense,
        icon: Icons.trending_down_rounded,
        gradient: AppColors.expenseGradient,
        iconBg: AppColors.expense,
        changePercent: summary.expenseChangePercent != null
            ? -summary.expenseChangePercent!
            : null,
      ),
      MetricCard(
        label: 'SOF BALANS',
        amount: summary.netBalance,
        icon: Icons.account_balance_wallet_rounded,
        gradient: AppColors.netPositiveGradient,
        iconBg: AppColors.info,
        changePercent: null,
      ),
      _TransactionCountCard(count: summary.transactionCount),
    ];

    if (isMobile) {
      return Column(
        children: cards
            .map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: c,
                ))
            .toList(),
      );
    }

    if (isTablet) {
      return GridView.count(
        shrinkWrap: true,
        crossAxisCount: 2,
        childAspectRatio: 1.5,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        physics: const NeverScrollableScrollPhysics(),
        children: cards,
      );
    }

    return Row(
      children: cards
          .map((c) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: c,
                ),
              ))
          .toList(),
    );
  }
}

class _TransactionCountCard extends StatelessWidget {
  const _TransactionCountCard({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return MetricCard(
      label: 'TRANZAKSIYALAR',
      amount: count.toDouble(),
      icon: Icons.receipt_long_rounded,
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
      ),
      iconBg: const Color(0xFF8B5CF6),
      changePercent: null,
    );
  }
}

class _RecentActivity extends StatelessWidget {
  const _RecentActivity({required this.recentAsync});

  final AsyncValue<List<Transaction>> recentAsync;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Text(
                  'So\'nggi faoliyat',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => context.go(AppRoutes.transactions),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Hammasini ko\'rish'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          recentAsync.when(
            loading: () => const _RecentActivitySkeleton(),
            error: (_, __) => const _RecentActivityEmpty(),
            data: (txs) => txs.isEmpty
                ? const _RecentActivityEmpty()
                : Column(
                    children: txs
                        .take(8)
                        .map((tx) => _ActivityItem(transaction: tx))
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ActivityItem extends StatefulWidget {
  const _ActivityItem({required this.transaction});

  final Transaction transaction;

  @override
  State<_ActivityItem> createState() => _ActivityItemState();
}

class _ActivityItemState extends State<_ActivityItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final tx = widget.transaction;
    final isIncome = tx.isIncome;
    final color = isIncome ? AppColors.income : AppColors.expense;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        color: _hovered ? AppColors.bgElevated : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                isIncome
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_upward_rounded,
                size: 16,
                color: color,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tx.category?.name ?? 'Kategoriyasiz',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    DateFormatter.relative(tx.date),
                    style: Theme.of(context).textTheme.labelSmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${isIncome ? '+' : '-'}${CurrencyFormatter.formatCompact(tx.amount)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentActivityEmpty extends StatelessWidget {
  const _RecentActivityEmpty();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 40),
      child: EmptyState(
        icon: Icons.receipt_long_rounded,
        title: 'Tranzaksiya yo\'q',
        description: "Hozircha hech qanday tranzaksiya\nqo'shilmagan.",
        compact: true,
      ),
    );
  }
}

class _RecentActivitySkeleton extends StatelessWidget {
  const _RecentActivitySkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        5,
        (i) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.bgElevated,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 100,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.bgElevated,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 60,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.bgElevated,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingOverview extends StatelessWidget {
  const _LoadingOverview();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.primary500),
    );
  }
}
