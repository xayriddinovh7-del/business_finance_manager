import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/application/categories_notifier.dart';
import '../../application/transactions_notifier.dart';
import '../../data/repositories/transactions_repository.dart';
import '../../domain/entities/transaction.dart';

class TransactionsPage extends ConsumerStatefulWidget {
  const TransactionsPage({super.key});

  @override
  ConsumerState<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends ConsumerState<TransactionsPage> {
  final _searchController = TextEditingController();
  TransactionType? _typeFilter;
  String? _categoryFilter;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilter() {
    ref.read(transactionsFilterProvider.notifier).state = TransactionsFilter(
      type: _typeFilter,
      categoryId: _categoryFilter,
      startDate: _startDate,
      endDate: _endDate,
    );
  }

  void _clearFilters() {
    setState(() {
      _typeFilter = null;
      _categoryFilter = null;
      _startDate = null;
      _endDate = null;
      _searchController.clear();
    });
    ref.read(transactionsFilterProvider.notifier).state =
        const TransactionsFilter();
  }

  @override
  Widget build(BuildContext context) {
    final txAsync = ref.watch(transactionsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final hasFilters = _typeFilter != null ||
        _categoryFilter != null ||
        _startDate != null ||
        _endDate != null;

    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _TransactionsHeader(
              txAsync: txAsync,
              onAdd: () => _showAddDialog(context),
            ),
            const SizedBox(height: 20),
            _FilterBar(
              typeFilter: _typeFilter,
              categoryFilter: _categoryFilter,
              startDate: _startDate,
              endDate: _endDate,
              categoriesAsync: categoriesAsync,
              hasFilters: hasFilters,
              onTypeChanged: (t) {
                setState(() => _typeFilter = t);
                _applyFilter();
              },
              onCategoryChanged: (c) {
                setState(() => _categoryFilter = c);
                _applyFilter();
              },
              onStartDateChanged: (d) {
                setState(() => _startDate = d);
                _applyFilter();
              },
              onEndDateChanged: (d) {
                setState(() => _endDate = d);
                _applyFilter();
              },
              onClear: _clearFilters,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: txAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(
                      color: AppColors.primary500),
                ),
                error: (err, _) => Center(
                  child: Text('Xato: $err'),
                ),
                data: (txs) => txs.isEmpty
                    ? EmptyState(
                        icon: Icons.receipt_long_rounded,
                        title: hasFilters
                            ? 'Hech narsa topilmadi'
                            : "Tranzaksiya yo'q",
                        description: hasFilters
                            ? "Filtrlaringizga mos tranzaksiya topilmadi.\nFiltrlarni tozalang."
                            : "Telegram bot orqali ovoz xabari yuboring\nyoki quyidagi tugmani bosib qo'shing.",
                        actionLabel: hasFilters
                            ? 'Filtrlarni tozalash'
                            : "Tranzaksiya qo'shish",
                        onAction: hasFilters
                            ? _clearFilters
                            : () => _showAddDialog(context),
                      )
                    : _TransactionList(transactions: txs),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const _AddTransactionDialog(),
    );
  }
}

class _TransactionsHeader extends StatelessWidget {
  const _TransactionsHeader({required this.txAsync, required this.onAdd});

  final AsyncValue<List<Transaction>> txAsync;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final count = txAsync.valueOrNull?.length ?? 0;
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tranzaksiyalar',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              '$count ta yozuv',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textTertiary,
                  ),
            ),
          ],
        ),
        const Spacer(),
        ElevatedButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text("Qo'shish"),
        ),
      ],
    );
  }
}

class _FilterBar extends ConsumerWidget {
  const _FilterBar({
    required this.typeFilter,
    required this.categoryFilter,
    required this.startDate,
    required this.endDate,
    required this.categoriesAsync,
    required this.hasFilters,
    required this.onTypeChanged,
    required this.onCategoryChanged,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
    required this.onClear,
  });

  final TransactionType? typeFilter;
  final String? categoryFilter;
  final DateTime? startDate;
  final DateTime? endDate;
  final AsyncValue<List<Category>> categoriesAsync;
  final bool hasFilters;
  final ValueChanged<TransactionType?> onTypeChanged;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<DateTime?> onStartDateChanged;
  final ValueChanged<DateTime?> onEndDateChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Row(
        children: [
          const Icon(Icons.filter_list_rounded,
              color: AppColors.textTertiary, size: 18),
          const SizedBox(width: 12),
          _TypeFilterChips(current: typeFilter, onChanged: onTypeChanged),
          const SizedBox(width: 12),
          const _VerticalDivider(),
          const SizedBox(width: 12),
          categoriesAsync.when(
            data: (cats) => _CategoryFilter(
              categories: cats,
              selected: categoryFilter,
              onChanged: onCategoryChanged,
            ),
            loading: () => const SizedBox(width: 120, height: 32),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(width: 12),
          const _VerticalDivider(),
          const SizedBox(width: 12),
          _DateRangeFilter(
            start: startDate,
            end: endDate,
            onStartChanged: onStartDateChanged,
            onEndChanged: onEndDateChanged,
          ),
          if (hasFilters) ...[
            const Spacer(),
            TextButton.icon(
              onPressed: onClear,
              icon: const Icon(Icons.close_rounded, size: 14),
              label: const Text('Tozalash'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textTertiary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TypeFilterChips extends StatelessWidget {
  const _TypeFilterChips({required this.current, required this.onChanged});

  final TransactionType? current;
  final ValueChanged<TransactionType?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _FilterChip(
          label: 'Hammasi',
          isSelected: current == null,
          onTap: () => onChanged(null),
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: 6),
        _FilterChip(
          label: 'Daromad',
          isSelected: current == TransactionType.income,
          onTap: () => onChanged(
            current == TransactionType.income ? null : TransactionType.income,
          ),
          color: AppColors.income,
        ),
        const SizedBox(width: 6),
        _FilterChip(
          label: 'Xarajat',
          isSelected: current == TransactionType.expense,
          onTap: () => onChanged(
            current == TransactionType.expense ? null : TransactionType.expense,
          ),
          color: AppColors.expense,
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.color,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? color.withOpacity(0.4) : const Color(0xFF334155),
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: isSelected ? color : AppColors.textTertiary,
                fontWeight:
                    isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
        ),
      ),
    );
  }
}

class _CategoryFilter extends StatelessWidget {
  const _CategoryFilter({
    required this.categories,
    required this.selected,
    required this.onChanged,
  });

  final List<Category> categories;
  final String? selected;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          value: selected,
          isExpanded: true,
          hint: Text(
            'Kategoriya',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.textTertiary,
                ),
          ),
          dropdownColor: AppColors.bgSurface,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
          icon: const Icon(Icons.keyboard_arrow_down_rounded,
              color: AppColors.textTertiary, size: 16),
          items: [
            const DropdownMenuItem<String?>(
              value: null,
              child: Text('Barchasi'),
            ),
            ...categories.map(
              (cat) => DropdownMenuItem<String?>(
                value: cat.id,
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: cat.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(cat.name, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ),
            ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _DateRangeFilter extends StatelessWidget {
  const _DateRangeFilter({
    required this.start,
    required this.end,
    required this.onStartChanged,
    required this.onEndChanged,
  });

  final DateTime? start;
  final DateTime? end;
  final ValueChanged<DateTime?> onStartChanged;
  final ValueChanged<DateTime?> onEndChanged;

  String _fmt(DateTime? d) {
    if (d == null) return 'Sana';
    return '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: start ?? DateTime.now(),
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
            );
            onStartChanged(d);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF334155)),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.calendar_today_rounded,
                    size: 12, color: AppColors.textTertiary),
                const SizedBox(width: 4),
                Text(
                  _fmt(start),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: start != null
                            ? AppColors.textSecondary
                            : AppColors.textTertiary,
                      ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text('—',
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: AppColors.textTertiary)),
        ),
        GestureDetector(
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: end ?? DateTime.now(),
              firstDate: start ?? DateTime(2020),
              lastDate: DateTime.now(),
            );
            onEndChanged(d);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF334155)),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.calendar_today_rounded,
                    size: 12, color: AppColors.textTertiary),
                const SizedBox(width: 4),
                Text(
                  _fmt(end),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: end != null
                            ? AppColors.textSecondary
                            : AppColors.textTertiary,
                      ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 20,
      color: const Color(0xFF334155),
    );
  }
}

class _TransactionList extends StatelessWidget {
  const _TransactionList({required this.transactions});

  final List<Transaction> transactions;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        children: [
          _TableHeader(),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              itemCount: transactions.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, indent: 20, endIndent: 20),
              itemBuilder: (context, i) =>
                  _TransactionRow(transaction: transactions[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 200,
            child: Text(
              'Kategoriya',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.textTertiary,
                    letterSpacing: 0.5,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              'Izoh',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.textTertiary,
                    letterSpacing: 0.5,
                  ),
            ),
          ),
          SizedBox(
            width: 80,
            child: Text(
              'Manba',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.textTertiary,
                    letterSpacing: 0.5,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(
            width: 80,
            child: Text(
              'Sana',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.textTertiary,
                    letterSpacing: 0.5,
                  ),
              textAlign: TextAlign.right,
            ),
          ),
          SizedBox(
            width: 130,
            child: Text(
              'Summa',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.textTertiary,
                    letterSpacing: 0.5,
                  ),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 72),
        ],
      ),
    );
  }
}

class _TransactionRow extends ConsumerStatefulWidget {
  const _TransactionRow({required this.transaction});

  final Transaction transaction;

  @override
  ConsumerState<_TransactionRow> createState() => _TransactionRowState();
}

class _TransactionRowState extends ConsumerState<_TransactionRow> {
  bool _hovered = false;
  bool _isDeleting = false;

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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            SizedBox(
              width: 200,
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      isIncome
                          ? Icons.arrow_downward_rounded
                          : Icons.arrow_upward_rounded,
                      size: 14,
                      color: color,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tx.category?.name ?? 'Kategoriyasiz',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimary,
                                  ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: isIncome
                                ? AppColors.incomeBg
                                : AppColors.expenseBg,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            isIncome ? 'Daromad' : 'Xarajat',
                            style:
                                Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: color,
                                      fontSize: 10,
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Text(
                tx.note ?? '—',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: tx.note != null
                          ? AppColors.textSecondary
                          : AppColors.textTertiary,
                    ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(
              width: 80,
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: tx.source == TransactionSource.telegramBot
                        ? const Color(0xFF1A3550)
                        : AppColors.bgElevated,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    tx.source == TransactionSource.telegramBot ? 'Bot' : 'Web',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: tx.source == TransactionSource.telegramBot
                              ? const Color(0xFF29B6F6)
                              : AppColors.textTertiary,
                          fontSize: 10,
                        ),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 80,
              child: Text(
                DateFormatter.short(tx.date),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textTertiary,
                    ),
                textAlign: TextAlign.right,
              ),
            ),
            SizedBox(
              width: 130,
              child: Text(
                '${isIncome ? '+' : '-'}${CurrencyFormatter.formatCompact(tx.amount)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                textAlign: TextAlign.right,
              ),
            ),
            SizedBox(
              width: 72,
              child: AnimatedOpacity(
                opacity: _hovered ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 150),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _ActionBtn(
                      icon: Icons.edit_outlined,
                      color: AppColors.info,
                      tooltip: 'Tahrirlash',
                      onTap: () => _showEditDialog(context, tx),
                    ),
                    const SizedBox(width: 4),
                    _ActionBtn(
                      icon: Icons.delete_outline_rounded,
                      color: AppColors.danger,
                      tooltip: "O'chirish",
                      isLoading: _isDeleting,
                      onTap: () => _confirmDelete(context, tx),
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

  void _showEditDialog(BuildContext context, Transaction tx) {
    showDialog(
      context: context,
      builder: (_) => _EditTransactionDialog(transaction: tx),
    );
  }

  void _confirmDelete(BuildContext context, Transaction tx) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF334155)),
        ),
        title: const Text("O'chirilsinmi?"),
        content: Text(
          "Bu tranzaksiya butunlay o'chirib tashlanadi.",
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Bekor qilish'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              setState(() => _isDeleting = true);
              await ref
                  .read(transactionsProvider.notifier)
                  .remove(tx.id);
              if (mounted) setState(() => _isDeleting = false);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text("O'chirish"),
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatefulWidget {
  const _ActionBtn({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
    this.isLoading = false,
  });

  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;
  final bool isLoading;

  @override
  State<_ActionBtn> createState() => _ActionBtnState();
}

class _ActionBtnState extends State<_ActionBtn> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.isLoading ? null : widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: _hovered
                  ? widget.color.withOpacity(0.15)
                  : widget.color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(6),
            ),
            child: widget.isLoading
                ? Padding(
                    padding: const EdgeInsets.all(6),
                    child: CircularProgressIndicator(
                      strokeWidth: 1.5,
                      valueColor:
                          AlwaysStoppedAnimation(widget.color),
                    ),
                  )
                : Icon(widget.icon, size: 14, color: widget.color),
          ),
        ),
      ),
    );
  }
}

class _AddTransactionDialog extends ConsumerStatefulWidget {
  const _AddTransactionDialog();

  @override
  ConsumerState<_AddTransactionDialog> createState() =>
      _AddTransactionDialogState();
}

class _AddTransactionDialogState
    extends ConsumerState<_AddTransactionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  TransactionType _type = TransactionType.expense;
  Category? _category;
  DateTime _date = DateTime.now();
  bool _loading = false;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final amount = double.parse(
        _amountController.text.replaceAll(',', '').replaceAll(' ', ''));
    await ref.read(transactionsProvider.notifier).add(
          amount: amount,
          type: _type,
          categoryId: _category?.id,
          note: _noteController.text.isEmpty ? null : _noteController.text,
          date: _date,
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoryByTypeProvider(_type));

    return Dialog(
      backgroundColor: AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFF334155)),
      ),
      child: SizedBox(
        width: 460,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      "Tranzaksiya qo'shish",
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
                const SizedBox(height: 20),
                Row(
                  children: [
                    _buildTypeChip(TransactionType.income, 'Daromad',
                        AppColors.income),
                    const SizedBox(width: 8),
                    _buildTypeChip(TransactionType.expense, 'Xarajat',
                        AppColors.expense),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Summa',
                    prefixText: "so'm ",
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Majburiy';
                    final clean =
                        v.replaceAll(',', '').replaceAll(' ', '');
                    if (double.tryParse(clean) == null || double.parse(clean) <= 0) {
                      return "Noto'g'ri";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                categoriesAsync.when(
                  data: (cats) => DropdownButtonFormField<Category>(
                    value: _category,
                    isExpanded: true,
                    dropdownColor: AppColors.bgSurface,
                    decoration: const InputDecoration(labelText: 'Kategoriya'),
                    hint: const Text('Tanlang...'),
                    items: cats
                        .map((c) => DropdownMenuItem<Category>(
                              value: c,
                              child: Text(c.name),
                            ))
                        .toList(),
                    onChanged: (c) => setState(() => _category = c),
                  ),
                  loading: () => const LinearProgressIndicator(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _noteController,
                  decoration:
                      const InputDecoration(labelText: 'Izoh (ixtiyoriy)'),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    child: _loading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation(Colors.white),
                            ),
                          )
                        : const Text('Saqlash'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTypeChip(TransactionType t, String label, Color color) {
    final selected = _type == t;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _type = t;
          _category = null;
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? color.withOpacity(0.12) : AppColors.bgElevated,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color:
                  selected ? color.withOpacity(0.4) : const Color(0xFF334155),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color:
                      selected ? color : AppColors.textSecondary,
                  fontWeight:
                      selected ? FontWeight.w600 : FontWeight.w400,
                ),
          ),
        ),
      ),
    );
  }
}

class _EditTransactionDialog extends ConsumerStatefulWidget {
  const _EditTransactionDialog({required this.transaction});

  final Transaction transaction;

  @override
  ConsumerState<_EditTransactionDialog> createState() =>
      _EditTransactionDialogState();
}

class _EditTransactionDialogState
    extends ConsumerState<_EditTransactionDialog> {
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late TransactionType _type;
  late DateTime _date;
  Category? _category;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final tx = widget.transaction;
    _amountController =
        TextEditingController(text: tx.amount.toStringAsFixed(0));
    _noteController = TextEditingController(text: tx.note ?? '');
    _type = tx.type;
    _date = tx.date;
    _category = tx.category;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    final amount = double.tryParse(
        _amountController.text.replaceAll(',', '').replaceAll(' ', ''));
    await ref.read(transactionsProvider.notifier).edit(
          id: widget.transaction.id,
          amount: amount,
          type: _type,
          categoryId: _category?.id,
          note: _noteController.text.isEmpty ? null : _noteController.text,
          date: _date,
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFF334155)),
      ),
      child: SizedBox(
        width: 460,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Tranzaksiyani tahrirlash',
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
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Summa',
                  prefixText: "so'm ",
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                decoration:
                    const InputDecoration(labelText: 'Izoh (ixtiyoriy)'),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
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
