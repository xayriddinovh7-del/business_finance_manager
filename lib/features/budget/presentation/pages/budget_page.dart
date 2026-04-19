import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../categories/application/categories_notifier.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../overview/application/overview_notifier.dart';
import '../../../overview/domain/entities/financial_summary.dart';
import '../../application/budget_notifier.dart';
import '../../domain/entities/budget_goal.dart';

class BudgetPage extends ConsumerWidget {
  const BudgetPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgetAsync = ref.watch(budgetGoalsProvider);
    final period = ref.watch(selectedPeriodProvider);

    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _BudgetHeader(period: period, ref: ref),
            const SizedBox(height: 20),
            budgetAsync.when(
              loading: () => const _BudgetSummaryCardSkeleton(),
              error: (_, __) => const SizedBox.shrink(),
              data: (goals) => goals.isEmpty
                  ? const SizedBox.shrink()
                  : _BudgetSummaryCard(goals: goals),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: budgetAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.primary500),
                ),
                error: (e, _) => Center(child: Text('Xato: $e')),
                data: (goals) => goals.isEmpty
                    ? _BudgetEmptyState(
                        onAdd: () => _showSetBudgetDialog(context, ref, null),
                      )
                    : _BudgetGoalList(
                        goals: goals,
                        onEdit: (g) => _showSetBudgetDialog(context, ref, g),
                        onDelete: (g) => _confirmDelete(context, ref, g),
                        onAdd: () => _showSetBudgetDialog(context, ref, null),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSetBudgetDialog(
      BuildContext context, WidgetRef ref, BudgetGoal? existing) {
    showDialog(
      context: context,
      builder: (_) => _SetBudgetDialog(existing: existing, ref: ref),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, BudgetGoal goal) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF334155)),
        ),
        title: const Text("Byudjetni o'chirish"),
        content: Text(
          "'${goal.categoryName}' uchun byudjet o'chiriladi.",
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Bekor qilish'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(budgetNotifierProvider.notifier).removeBudget(goal.categoryId);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text("O'chirish"),
          ),
        ],
      ),
    );
  }
}


class _BudgetHeader extends StatelessWidget {
  const _BudgetHeader({required this.period, required this.ref});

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
              'Byudjet nazorati',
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
        ElevatedButton.icon(
          onPressed: () => showDialog(
            context: context,
            builder: (_) => _SetBudgetDialog(existing: null, ref: ref),
          ),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Byudjet qo\'shish'),
        ),
      ],
    );
  }
}


class _BudgetSummaryCard extends StatelessWidget {
  const _BudgetSummaryCard({required this.goals});

  final List<BudgetGoal> goals;

  @override
  Widget build(BuildContext context) {
    final totalLimit = goals.fold<double>(0, (s, g) => s + g.limitAmount);
    final totalSpent = goals.fold<double>(0, (s, g) => s + g.spentAmount);
    final overCount = goals.where((g) => g.isOverBudget).length;
    final warnCount = goals.where((g) => g.isWarning).length;
    final progress = totalLimit > 0 ? (totalSpent / totalLimit).clamp(0.0, 1.0) : 0.0;

    final barColor = progress >= 1.0
        ? AppColors.danger
        : progress >= 0.7
            ? AppColors.warning
            : AppColors.success;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            barColor.withValues(alpha: 0.08),
            AppColors.bgSurface,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryMetric(
                  label: 'Jami byudjet',
                  value: CurrencyFormatter.formatCompact(totalLimit),
                  color: AppColors.info,
                ),
              ),
              Expanded(
                child: _SummaryMetric(
                  label: 'Sarflangan',
                  value: CurrencyFormatter.formatCompact(totalSpent),
                  color: barColor,
                ),
              ),
              Expanded(
                child: _SummaryMetric(
                  label: 'Qolgan',
                  value: CurrencyFormatter.formatCompact(
                      (totalLimit - totalSpent).clamp(0, double.infinity)),
                  color: AppColors.success,
                ),
              ),
              if (overCount > 0 || warnCount > 0)
                Expanded(
                  child: _SummaryMetric(
                    label: 'Ogohlantirishlar',
                    value: overCount > 0
                        ? '$overCount ta oshib ketdi'
                        : '$warnCount ta chegarada',
                    color: overCount > 0 ? AppColors.danger : AppColors.warning,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Text(
                'Umumiy iste\'mol',
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(color: AppColors.textTertiary),
              ),
              const Spacer(),
              Text(
                '${(progress * 100).toStringAsFixed(1)}%',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: barColor,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedContainer(
            duration: AppConstants.animationNormal,
            height: 8,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: AppColors.bgElevated,
                valueColor: AlwaysStoppedAnimation(barColor),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(color: AppColors.textTertiary),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: color,
              ),
        ),
      ],
    );
  }
}

class _BudgetGoalList extends StatelessWidget {
  const _BudgetGoalList({
    required this.goals,
    required this.onEdit,
    required this.onDelete,
    required this.onAdd,
  });

  final List<BudgetGoal> goals;
  final ValueChanged<BudgetGoal> onEdit;
  final ValueChanged<BudgetGoal> onDelete;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 380,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.55,
            ),
            itemCount: goals.length + 1, // +1 for the "add" card
            itemBuilder: (context, i) {
              if (i == goals.length) {
                return _AddBudgetCard(onTap: onAdd);
              }
              return _BudgetGoalCard(
                goal: goals[i],
                onEdit: () => onEdit(goals[i]),
                onDelete: () => onDelete(goals[i]),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BudgetGoalCard extends StatefulWidget {
  const _BudgetGoalCard({
    required this.goal,
    required this.onEdit,
    required this.onDelete,
  });

  final BudgetGoal goal;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  State<_BudgetGoalCard> createState() => _BudgetGoalCardState();
}

class _BudgetGoalCardState extends State<_BudgetGoalCard>
    with SingleTickerProviderStateMixin {
  bool _hovered = false;
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _progressAnimation = Tween<double>(
      begin: 0,
      end: widget.goal.progress,
    ).animate(CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeOutCubic,
    ));
    _progressController.forward();
  }

  @override
  void didUpdateWidget(_BudgetGoalCard old) {
    super.didUpdateWidget(old);
    if (old.goal.progress != widget.goal.progress) {
      _progressAnimation = Tween<double>(
        begin: _progressAnimation.value,
        end: widget.goal.progress,
      ).animate(CurvedAnimation(
        parent: _progressController,
        curve: Curves.easeOutCubic,
      ));
      _progressController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  Color get _barColor {
    if (widget.goal.isOverBudget) return AppColors.danger;
    if (widget.goal.isWarning) return AppColors.warning;
    return AppColors.success;
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppColors.primary500;
    }
  }

  @override
  Widget build(BuildContext context) {
    final goal = widget.goal;
    final catColor = _parseColor(goal.categoryColor);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: AppConstants.animationFast,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _hovered
                ? catColor.withValues(alpha: 0.3)
                : const Color(0xFF1E293B),
          ),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: catColor.withValues(alpha: 0.08),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  )
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _CategoryIcon(color: catColor, icon: goal.categoryIcon),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.categoryName,
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Oylik limit',
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(color: AppColors.textTertiary),
                      ),
                    ],
                  ),
                ),
                _StatusBadge(goal: goal, barColor: _barColor),
              ],
            ),
            const Spacer(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sarflangan',
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: AppColors.textTertiary),
                    ),
                    Text(
                      CurrencyFormatter.formatCompact(goal.spentAmount),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: _barColor,
                          ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  'Limit: ${CurrencyFormatter.formatCompact(goal.limitAmount)}',
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(color: AppColors.textTertiary),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AnimatedBuilder(
              animation: _progressAnimation,
              builder: (context, _) => ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: _progressAnimation.value,
                  minHeight: 7,
                  backgroundColor: AppColors.bgElevated,
                  valueColor: AlwaysStoppedAnimation(_barColor),
                ),
              ),
            ),
            AnimatedCrossFade(
              duration: AppConstants.animationFast,
              crossFadeState: _hovered
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              firstChild: const SizedBox(height: 0),
              secondChild: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _SmallAction(
                      icon: Icons.edit_outlined,
                      label: 'Tahrirlash',
                      color: AppColors.info,
                      onTap: widget.onEdit,
                    ),
                    const SizedBox(width: 8),
                    _SmallAction(
                      icon: Icons.delete_outline_rounded,
                      label: "O'chirish",
                      color: AppColors.danger,
                      onTap: widget.onDelete,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryIcon extends StatelessWidget {
  const _CategoryIcon({required this.color, required this.icon});

  final Color color;
  final String icon;

  static const _iconMap = <String, IconData>{
    'trending_up': Icons.trending_up_rounded,
    'savings': Icons.savings_rounded,
    'attach_money': Icons.attach_money_rounded,
    'people': Icons.people_rounded,
    'home_work': Icons.home_work_rounded,
    'local_shipping': Icons.local_shipping_rounded,
    'campaign': Icons.campaign_rounded,
    'bolt': Icons.bolt_rounded,
    'inventory_2': Icons.inventory_2_rounded,
    'school': Icons.school_rounded,
    'restaurant': Icons.restaurant_rounded,
    'local_gas_station': Icons.local_gas_station_rounded,
    'build': Icons.build_rounded,
    'computer': Icons.computer_rounded,
    'medical_services': Icons.medical_services_rounded,
    'category': Icons.category_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        _iconMap[icon] ?? Icons.category_rounded,
        size: 20,
        color: color,
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.goal, required this.barColor});

  final BudgetGoal goal;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    final label = goal.isOverBudget
        ? 'Oshdi!'
        : goal.isWarning
            ? 'Diqqat'
            : 'Normal';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: barColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: barColor,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _SmallAction extends StatelessWidget {
  const _SmallAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddBudgetCard extends StatefulWidget {
  const _AddBudgetCard({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_AddBudgetCard> createState() => _AddBudgetCardState();
}

class _AddBudgetCardState extends State<_AddBudgetCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: AppConstants.animationFast,
          decoration: BoxDecoration(
            color: _hovered
                ? AppColors.primary500.withValues(alpha: 0.05)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _hovered
                  ? AppColors.primary500.withValues(alpha: 0.4)
                  : const Color(0xFF1E293B),
              width: _hovered ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary500.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.add_rounded,
                  color: AppColors.primary400,
                  size: 22,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Byudjet qo\'shish',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.primary400,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BudgetEmptyState extends StatelessWidget {
  const _BudgetEmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.savings_rounded,
      title: 'Byudjet belgilanmagan',
      description:
          'Xarajat kategoriyalari uchun oylik limitlar belgilang\n'
          'va moliyaviy intizomingizni kuchaytiring.',
      actionLabel: 'Byudjet qo\'shish',
      onAction: onAdd,
    );
  }
}

class _SetBudgetDialog extends ConsumerStatefulWidget {
  const _SetBudgetDialog({required this.existing, required this.ref});

  final BudgetGoal? existing;
  final WidgetRef ref;

  @override
  ConsumerState<_SetBudgetDialog> createState() => _SetBudgetDialogState();
}

class _SetBudgetDialogState extends ConsumerState<_SetBudgetDialog> {
  final _amountController = TextEditingController();
  Category? _selectedCategory;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      _amountController.text =
          widget.existing!.limitAmount.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = double.tryParse(
        _amountController.text.replaceAll(',', '').replaceAll(' ', ''));
    if (amount == null || amount <= 0) return;

    setState(() => _loading = true);

    final catId = widget.existing?.categoryId ?? _selectedCategory?.id;
    final catName =
        widget.existing?.categoryName ?? _selectedCategory?.name ?? '';
    final catColor = widget.existing?.categoryColor ??
        '#${_selectedCategory?.color.value.toRadixString(16).substring(2).toUpperCase() ?? '6B7280'}';
    final catIcon = widget.existing?.categoryIcon ?? _selectedCategory?.icon ?? 'category';

    if (catId == null) {
      setState(() => _loading = false);
      return;
    }

    await ref.read(budgetNotifierProvider.notifier).setBudget(
          categoryId: catId,
          categoryName: catName,
          categoryColor: catColor,
          categoryIcon: catIcon,
          limit: amount,
        );

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    final categoriesAsync = ref.watch(categoryByTypeProvider(TransactionType.expense));

    return Dialog(
      backgroundColor: AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFF334155)),
      ),
      child: SizedBox(
        width: 440,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.savings_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    isEditing
                        ? '${widget.existing!.categoryName} byudjetini tahrirlash'
                        : 'Yangi byudjet',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded,
                        color: AppColors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (!isEditing) ...[
                categoriesAsync.when(
                  data: (cats) => DropdownButtonFormField<Category>(
                    value: _selectedCategory,
                    isExpanded: true,
                    dropdownColor: AppColors.bgSurface,
                    decoration: const InputDecoration(
                      labelText: 'Xarajat kategoriyasi',
                      hintText: 'Tanlang...',
                    ),
                    items: cats
                        .map(
                          (c) => DropdownMenuItem<Category>(
                            value: c,
                            child: Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: c.color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(c.name),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (c) => setState(() => _selectedCategory = c),
                  ),
                  loading: () => const LinearProgressIndicator(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                autofocus: isEditing,
                decoration: const InputDecoration(
                  labelText: 'Oylik limit',
                  prefixText: "so'm ",
                  hintText: '0',
                ),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Bu kategoriya uchun oy ichida sarflash mo\'ljallangan maksimal summa.',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.textTertiary),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _save,
                  child: _loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : const Text('Saqlash'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BudgetSummaryCardSkeleton extends StatelessWidget {
  const _BudgetSummaryCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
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
