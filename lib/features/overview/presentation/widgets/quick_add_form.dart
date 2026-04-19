import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/application/categories_notifier.dart';
import '../../../transactions/application/transactions_notifier.dart';

class QuickAddForm extends ConsumerStatefulWidget {
  const QuickAddForm({super.key, this.onSuccess});

  final VoidCallback? onSuccess;

  @override
  ConsumerState<QuickAddForm> createState() => _QuickAddFormState();
}

class _QuickAddFormState extends ConsumerState<QuickAddForm>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  TransactionType _type = TransactionType.income;
  Category? _selectedCategory;
  DateTime _date = DateTime.now();
  bool _isSubmitting = false;

  late AnimationController _successController;

  @override
  void initState() {
    super.initState();
    _successController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    _successController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final rawAmount = _amountController.text.replaceAll(',', '').replaceAll(' ', '');
    final amount = double.tryParse(rawAmount) ?? 0;

    try {
      await ref.read(transactionsProvider.notifier).add(
            amount: amount,
            type: _type,
            categoryId: _selectedCategory?.id,
            note: _noteController.text.isEmpty ? null : _noteController.text,
            date: _date,
          );

      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _amountController.clear();
          _noteController.clear();
          _selectedCategory = null;
          _date = DateTime.now();
        });
        _successController.forward(from: 0);
        widget.onSuccess?.call();
        _showSuccessSnackbar(amount);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Xato: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  void _showSuccessSnackbar(double amount) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        backgroundColor: AppColors.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFF334155)),
        ),
        content: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.successBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.check_rounded,
                color: AppColors.success,
                size: 16,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Tranzaksiya saqlandi!',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoryByTypeProvider(_type));

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FormHeader(type: _type, onTypeChange: (t) {
            setState(() {
              _type = t;
              _selectedCategory = null;
            });
          }),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: _AmountField(controller: _amountController),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: categoriesAsync.when(
                          data: (cats) => _CategoryDropdown(
                            categories: cats,
                            selected: _selectedCategory,
                            onChanged: (c) =>
                                setState(() => _selectedCategory = c),
                          ),
                          loading: () => const _FieldSkeleton(),
                          error: (_, __) => const _FieldSkeleton(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: _NoteField(controller: _noteController),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: _DatePickerField(
                          date: _date,
                          onChanged: (d) => setState(() => _date = d),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SubmitButton(
                    isLoading: _isSubmitting,
                    type: _type,
                    onTap: _submit,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormHeader extends StatelessWidget {
  const _FormHeader({required this.type, required this.onTypeChange});

  final TransactionType type;
  final ValueChanged<TransactionType> onTypeChange;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF1E293B))),
      ),
      child: Row(
        children: [
          const Icon(Icons.add_circle_outline_rounded,
              color: AppColors.textSecondary, size: 18),
          const SizedBox(width: 10),
          Text(
            "Tez qo'shish",
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
          ),
          const Spacer(),
          _TypeToggle(selected: type, onChanged: onTypeChange),
        ],
      ),
    );
  }
}

class _TypeToggle extends StatelessWidget {
  const _TypeToggle({required this.selected, required this.onChanged});

  final TransactionType selected;
  final ValueChanged<TransactionType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ToggleChip(
            label: 'Daromad',
            type: TransactionType.income,
            selected: selected,
            color: AppColors.income,
            onTap: onChanged,
          ),
          _ToggleChip(
            label: 'Xarajat',
            type: TransactionType.expense,
            selected: selected,
            color: AppColors.expense,
            onTap: onChanged,
          ),
        ],
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({
    required this.label,
    required this.type,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final TransactionType type;
  final TransactionType selected;
  final Color color;
  final ValueChanged<TransactionType> onTap;

  bool get _isSelected => type == selected;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(type),
      child: AnimatedContainer(
        duration: AppConstants.animationFast,
        margin: const EdgeInsets.all(3),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: _isSelected ? color.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: _isSelected
              ? Border.all(color: color.withOpacity(0.4))
              : null,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: _isSelected ? color : AppColors.textTertiary,
                fontWeight:
                    _isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
        ),
      ),
    );
  }
}

class _AmountField extends StatelessWidget {
  const _AmountField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[\d,\s]')),
      ],
      decoration: const InputDecoration(
        labelText: 'Summa',
        hintText: '0',
        prefixText: "so'm ",
        prefixStyle: TextStyle(color: AppColors.textSecondary),
      ),
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Summani kiriting';
        final clean = v.replaceAll(',', '').replaceAll(' ', '');
        final amount = double.tryParse(clean);
        if (amount == null || amount <= 0) return "Noto'g'ri summa";
        return null;
      },
    );
  }
}

class _CategoryDropdown extends StatelessWidget {
  const _CategoryDropdown({
    required this.categories,
    required this.selected,
    required this.onChanged,
  });

  final List<Category> categories;
  final Category? selected;
  final ValueChanged<Category?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<Category>(
      value: selected,
      isExpanded: true,
      dropdownColor: AppColors.bgSurface,
      decoration: const InputDecoration(labelText: 'Kategoriya'),
      hint: Text(
        'Tanlang...',
        style: Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(color: AppColors.textTertiary),
      ),
      items: categories.map((cat) {
        return DropdownMenuItem(
          value: cat,
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: cat.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  cat.name,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }
}

class _NoteField extends StatelessWidget {
  const _NoteField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: const InputDecoration(
        labelText: 'Izoh (ixtiyoriy)',
        hintText: "Masalan: Mart oyi ijara to'lovi",
      ),
    );
  }
}

class _DatePickerField extends StatelessWidget {
  const _DatePickerField({required this.date, required this.onChanged});

  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: Theme.of(context).colorScheme.copyWith(
                      surface: AppColors.bgSurface,
                    ),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) onChanged(picked);
      },
      borderRadius: BorderRadius.circular(10),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Sana',
          suffixIcon: Icon(Icons.calendar_month_rounded,
              size: 18, color: AppColors.textSecondary),
        ),
        child: Text(
          '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}

class _SubmitButton extends StatefulWidget {
  const _SubmitButton({
    required this.isLoading,
    required this.type,
    required this.onTap,
  });

  final bool isLoading;
  final TransactionType type;
  final VoidCallback onTap;

  @override
  State<_SubmitButton> createState() => _SubmitButtonState();
}

class _SubmitButtonState extends State<_SubmitButton> {
  bool _hovered = false;

  Color get _color => widget.type == TransactionType.income
      ? AppColors.income
      : AppColors.expense;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.isLoading ? null : widget.onTap,
        child: AnimatedContainer(
          duration: AppConstants.animationFast,
          width: double.infinity,
          height: 44,
          decoration: BoxDecoration(
            color: _hovered && !widget.isLoading
                ? _color.withOpacity(0.85)
                : _color,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: _color.withOpacity(0.3),
                blurRadius: _hovered ? 16 : 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: widget.isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(Colors.white),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add_rounded,
                          color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        widget.type == TransactionType.income
                            ? 'Daromad qo\'shish'
                            : 'Xarajat qo\'shish',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _FieldSkeleton extends StatelessWidget {
  const _FieldSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF334155)),
      ),
    );
  }
}
