import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../overview/application/overview_notifier.dart';
import '../../../overview/domain/entities/financial_summary.dart';
import '../../../../core/providers/providers.dart';

final _expenseByCategoryProvider =
    FutureProvider.family<List<Map<String, dynamic>>, DateRange>(
        (ref, period) async {
  final repo = ref.watch(transactionsRepositoryProvider);
  return repo.getByCategory(
    start:
        period.start ?? DateTime(DateTime.now().year, DateTime.now().month, 1),
    end: period.end ?? DateTime.now(),
    type: TransactionType.expense,
  );
});

final _incomeByCategoryProvider =
    FutureProvider.family<List<Map<String, dynamic>>, DateRange>(
        (ref, period) async {
  final repo = ref.watch(transactionsRepositoryProvider);
  return repo.getByCategory(
    start:
        period.start ?? DateTime(DateTime.now().year, DateTime.now().month, 1),
    end: period.end ?? DateTime.now(),
    type: TransactionType.income,
  );
});

final _dailyTotalsProvider =
    FutureProvider.family<List<Map<String, dynamic>>, DateRange>(
        (ref, period) async {
  final repo = ref.watch(transactionsRepositoryProvider);
  return repo.getDailyTotals(
    start:
        period.start ?? DateTime(DateTime.now().year, DateTime.now().month, 1),
    end: period.end ?? DateTime.now(),
  );
});

class AnalyticsPage extends ConsumerWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(selectedPeriodProvider);
    final summaryAsync = ref.watch(financialSummaryProvider);

    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _AnalyticsHeader(period: period, ref: ref),
            const SizedBox(height: 24),
            summaryAsync.when(
              loading: () => const Center(
                  child:
                      CircularProgressIndicator(color: AppColors.primary500)),
              error: (e, _) => Center(child: Text('Xato: $e')),
              data: (summary) {
                if (summary.isEmpty) {
                  return const EmptyState(
                    icon: Icons.bar_chart_rounded,
                    title: "Ma'lumot yo'q",
                    description:
                        "Analitika ko'rsatish uchun kamida bitta tranzaksiya qo'shing.",
                  );
                }
                return _AnalyticsContent(period: period, summary: summary);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _AnalyticsHeader extends StatelessWidget {
  const _AnalyticsHeader({required this.period, required this.ref});

  final DateRange period;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Moliyaviy Tahlil',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              period.start != null
                  ? DateFormatter.monthYear(period.start!)
                  : 'Joriy oy',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.textTertiary),
            ),
          ],
        ),
        const Spacer(),
        _MonthSelector(
            period: period,
            onChanged: (p) {
              ref.read(selectedPeriodProvider.notifier).state = p;
            }),
      ],
    );
  }
}

class _MonthSelector extends StatelessWidget {
  const _MonthSelector({required this.period, required this.onChanged});

  final DateRange period;
  final ValueChanged<DateRange> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _NavBtn(
          icon: Icons.chevron_left_rounded,
          onTap: () {
            final start = period.start ?? DateTime.now();
            final prev = DateTime(start.year, start.month - 1, 1);
            onChanged(DateRange(
              start: prev,
              end: DateTime(prev.year, prev.month + 1, 0, 23, 59, 59),
            ));
          },
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: Text(
            period.start != null
                ? DateFormatter.monthYear(period.start!)
                : 'Joriy oy',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
        ),
        const SizedBox(width: 8),
        _NavBtn(
          icon: Icons.chevron_right_rounded,
          onTap: () {
            final start = period.start ?? DateTime.now();
            final next = DateTime(start.year, start.month + 1, 1);
            if (next.isAfter(DateTime.now())) return;
            onChanged(DateRange(
              start: next,
              end: DateTime(next.year, next.month + 1, 0, 23, 59, 59),
            ));
          },
        ),
      ],
    );
  }
}

class _NavBtn extends StatefulWidget {
  const _NavBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_NavBtn> createState() => _NavBtnState();
}

class _NavBtnState extends State<_NavBtn> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: _hovered ? AppColors.bgElevated : AppColors.bgSurface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: Icon(widget.icon, size: 18, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

class _AnalyticsContent extends ConsumerWidget {
  const _AnalyticsContent({required this.period, required this.summary});

  final DateRange period;
  final FinancialSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dailyAsync = ref.watch(_dailyTotalsProvider(period));
    final expenseCatAsync = ref.watch(_expenseByCategoryProvider(period));
    final incomeCatAsync = ref.watch(_incomeByCategoryProvider(period));

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: dailyAsync.when(
                data: (data) => _CashFlowChart(data: data),
                loading: () => _ChartSkeleton(height: 280),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              flex: 2,
              child: _SummaryPanel(summary: summary),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: expenseCatAsync.when(
                data: (data) => _CategoryPieChart(
                  title: 'Xarajatlar taqsimoti',
                  data: data,
                  type: TransactionType.expense,
                ),
                loading: () => _ChartSkeleton(height: 320),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: incomeCatAsync.when(
                data: (data) => _CategoryPieChart(
                  title: 'Daromadlar taqsimoti',
                  data: data,
                  type: TransactionType.income,
                ),
                loading: () => _ChartSkeleton(height: 320),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CashFlowChart extends StatelessWidget {
  const _CashFlowChart({required this.data});

  final List<Map<String, dynamic>> data;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const _ChartCard(
        title: "Pul oqimi",
        child: _EmptyChartState(),
      );
    }

    final incomeSpots = <FlSpot>[];
    final expenseSpots = <FlSpot>[];

    for (int i = 0; i < data.length; i++) {
      final income = (data[i]['income'] as num?)?.toDouble() ?? 0;
      final expense = (data[i]['expense'] as num?)?.toDouble() ?? 0;
      incomeSpots.add(FlSpot(i.toDouble(), income));
      expenseSpots.add(FlSpot(i.toDouble(), expense));
    }

    final maxY = [
      ...incomeSpots.map((s) => s.y),
      ...expenseSpots.map((s) => s.y),
    ].fold(0.0, (a, b) => a > b ? a : b);

    return _ChartCard(
      title: 'Pul oqimi',
      subtitle: '${data.length} kunlik tahlil',
      child: SizedBox(
        height: 220,
        child: LineChart(
          LineChartData(
            backgroundColor: Colors.transparent,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (value) => const FlLine(
                color: Color(0xFF1E293B),
                strokeWidth: 1,
              ),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 60,
                  getTitlesWidget: (value, meta) => Text(
                    CurrencyFormatter.formatCompact(value),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontSize: 10,
                        ),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: (data.length / 5).ceilToDouble(),
                  getTitlesWidget: (value, meta) {
                    final idx = value.toInt();
                    if (idx < 0 || idx >= data.length) {
                      return const SizedBox.shrink();
                    }
                    final date = data[idx]['date'] as String;
                    final parts = date.split('-');
                    return Text(
                      parts.length >= 3 ? parts[2] : '',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontSize: 10,
                          ),
                    );
                  },
                ),
              ),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: false),
            minX: 0,
            maxX: (data.length - 1).toDouble(),
            minY: 0,
            maxY: maxY * 1.2,
            lineBarsData: [
              LineChartBarData(
                spots: incomeSpots,
                isCurved: true,
                color: AppColors.income,
                barWidth: 2,
                belowBarData: BarAreaData(
                  show: true,
                  color: AppColors.income.withOpacity(0.08),
                ),
                dotData: const FlDotData(show: false),
              ),
              LineChartBarData(
                spots: expenseSpots,
                isCurved: true,
                color: AppColors.expense,
                barWidth: 2,
                belowBarData: BarAreaData(
                  show: true,
                  color: AppColors.expense.withOpacity(0.08),
                ),
                dotData: const FlDotData(show: false),
              ),
            ],
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => AppColors.bgElevated,
                getTooltipItems: (touchedSpots) => touchedSpots.map((spot) {
                  final isIncome = spot.barIndex == 0;
                  return LineTooltipItem(
                    CurrencyFormatter.formatCompact(spot.y),
                    TextStyle(
                      color: isIncome ? AppColors.income : AppColors.expense,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryPieChart extends StatefulWidget {
  const _CategoryPieChart({
    required this.title,
    required this.data,
    required this.type,
  });

  final String title;
  final List<Map<String, dynamic>> data;
  final TransactionType type;

  @override
  State<_CategoryPieChart> createState() => _CategoryPieChartState();
}

class _CategoryPieChartState extends State<_CategoryPieChart> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) {
      return _ChartCard(
        title: widget.title,
        child: const _EmptyChartState(),
      );
    }

    final total =
        widget.data.fold<double>(0, (sum, d) => sum + (d['amount'] as double));

    return _ChartCard(
      title: widget.title,
      child: Row(
        children: [
          SizedBox(
            height: 200,
            width: 200,
            child: PieChart(
              PieChartData(
                sections: widget.data.asMap().entries.map((entry) {
                  final i = entry.key;
                  final d = entry.value;
                  final color = _parseColor(
                      d['color'] as String? ?? '#6B7280',
                      AppColors
                          .chartPalette[i % AppColors.chartPalette.length]);
                  final isTouch = i == _touchedIndex;
                  final pct =
                      total > 0 ? (d['amount'] as double) / total * 100 : 0.0;
                  return PieChartSectionData(
                    value: d['amount'] as double,
                    color: color,
                    radius: isTouch ? 90 : 80,
                    title: isTouch ? '${pct.toStringAsFixed(1)}%' : '',
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                    badgeWidget: null,
                  );
                }).toList(),
                sectionsSpace: 2,
                centerSpaceRadius: 45,
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {
                    setState(() {
                      _touchedIndex =
                          response?.touchedSection?.touchedSectionIndex ?? -1;
                    });
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: widget.data.take(6).toList().asMap().entries.map((e) {
                final i = e.key;
                final d = e.value;
                final color = _parseColor(d['color'] as String? ?? '#6B7280',
                    AppColors.chartPalette[i % AppColors.chartPalette.length]);
                final pct =
                    total > 0 ? (d['amount'] as double) / total * 100 : 0.0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _LegendItem(
                    color: color,
                    name: d['name'] as String? ?? 'Boshqa',
                    amount: d['amount'] as double,
                    percent: pct,
                    isHighlighted: i == _touchedIndex,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Color _parseColor(String hex, Color fallback) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return fallback;
    }
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.name,
    required this.amount,
    required this.percent,
    required this.isHighlighted,
  });

  final Color color;
  final String name;
  final double amount;
  final double percent;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: isHighlighted ? color.withOpacity(0.08) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              name,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isHighlighted
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                    fontWeight:
                        isHighlighted ? FontWeight.w600 : FontWeight.w400,
                  ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '${percent.toStringAsFixed(0)}%',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _SummaryPanel extends StatelessWidget {
  const _SummaryPanel({required this.summary});

  final FinancialSummary summary;

  @override
  Widget build(BuildContext context) {
    return _ChartCard(
      title: 'Oy xulosasi',
      child: Column(
        children: [
          _SummaryRow(
            label: 'Jami daromad',
            amount: summary.totalIncome,
            color: AppColors.income,
            icon: Icons.arrow_downward_rounded,
          ),
          const SizedBox(height: 12),
          _SummaryRow(
            label: 'Jami xarajat',
            amount: summary.totalExpense,
            color: AppColors.expense,
            icon: Icons.arrow_upward_rounded,
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          _SummaryRow(
            label: 'Sof balans',
            amount: summary.netBalance,
            color: summary.netBalance >= 0 ? AppColors.info : AppColors.danger,
            icon: Icons.account_balance_wallet_rounded,
            large: true,
          ),
          const SizedBox(height: 20),
          _SavingsRateBar(summary: summary),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
    this.large = false,
  });

  final String label;
  final double amount;
  final Color color;
  final IconData icon;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 14, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall,
              ),
              Text(
                CurrencyFormatter.formatCompact(amount.abs()),
                style: large
                    ? Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: color,
                        )
                    : Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SavingsRateBar extends StatelessWidget {
  const _SavingsRateBar({required this.summary});

  final FinancialSummary summary;

  @override
  Widget build(BuildContext context) {
    final rate = summary.totalIncome > 0
        ? (summary.netBalance / summary.totalIncome * 100).clamp(0.0, 100.0)
        : 0.0;

    final color = rate >= 50
        ? AppColors.success
        : rate >= 20
            ? AppColors.info
            : AppColors.warning;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Tejamkorlik darajasi',
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const Spacer(),
            Text(
              '${rate.toStringAsFixed(1)}%',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: rate / 100,
            minHeight: 8,
            backgroundColor: AppColors.bgElevated,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.child,
    this.subtitle,
  });

  final String title;
  final Widget child;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
              ),
              if (subtitle != null) ...[
                const SizedBox(width: 8),
                Text(
                  subtitle!,
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(color: AppColors.textTertiary),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

class _EmptyChartState extends StatelessWidget {
  const _EmptyChartState();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bar_chart_rounded,
                color: AppColors.textTertiary, size: 40),
            const SizedBox(height: 8),
            Text(
              "Ma'lumot yo'q",
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartSkeleton extends StatelessWidget {
  const _ChartSkeleton({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: const Center(
        child: CircularProgressIndicator(color: AppColors.primary500),
      ),
    );
  }
}
