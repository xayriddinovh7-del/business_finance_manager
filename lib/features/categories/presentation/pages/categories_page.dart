import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../application/categories_notifier.dart';
import '../../domain/entities/category.dart';

const _colorOptions = [
  '#10B981', '#3B82F6', '#F59E0B', '#EF4444', '#8B5CF6',
  '#EC4899', '#06B6D4', '#84CC16', '#F97316', '#14B8A6',
];

const _iconOptions = [
  'trending_up', 'savings', 'attach_money', 'people', 'home_work',
  'local_shipping', 'campaign', 'bolt', 'inventory_2', 'school',
  'restaurant', 'local_gas_station', 'build', 'computer', 'medical_services',
];

final _iconMap = <String, IconData>{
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
  'more_horiz': Icons.more_horiz_rounded,
  'design_services': Icons.design_services_rounded,
};

class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CategoriesHeader(
              onAdd: () => _showAddDialog(context, ref),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: categoriesAsync.when(
                loading: () => const Center(
                  child:
                      CircularProgressIndicator(color: AppColors.primary500),
                ),
                error: (err, _) => Center(child: Text('Xato: $err')),
                data: (categories) {
                  if (categories.isEmpty) {
                    return EmptyState(
                      icon: Icons.category_rounded,
                      title: "Kategoriya yo'q",
                      description:
                          "Tranzaksiyalaringizni tartibli saqlash uchun\nkategoriya yarating.",
                      actionLabel: "Kategoriya qo'shish",
                      onAction: () => _showAddDialog(context, ref),
                    );
                  }
                  return _CategoriesContent(categories: categories);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => _AddCategoryDialog(
        onCreate: ({required name, required type, required color, required icon}) {
          ref.read(categoriesProvider.notifier).create(
                name: name,
                type: type,
                color: color,
                icon: icon,
              );
        },
      ),
    );
  }
}

class _CategoriesHeader extends StatelessWidget {
  const _CategoriesHeader({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Kategoriyalar',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                'Daromad va xarajatlarni tartiblashtirish',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textTertiary,
                    ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        ElevatedButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text("Yangi kategoriya"),
        ),
      ],
    );
  }
}

class _CategoriesContent extends StatelessWidget {
  const _CategoriesContent({required this.categories});

  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    final income = categories.where((c) => c.type == TransactionType.income).toList();
    final expense = categories.where((c) => c.type == TransactionType.expense).toList();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _CategorySection(
            title: 'Daromad kategoriyalari',
            subtitle: '${income.length} ta',
            categories: income,
            accentColor: AppColors.income,
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: _CategorySection(
            title: 'Xarajat kategoriyalari',
            subtitle: '${expense.length} ta',
            categories: expense,
            accentColor: AppColors.expense,
          ),
        ),
      ],
    );
  }
}

class _CategorySection extends StatelessWidget {
  const _CategorySection({
    required this.title,
    required this.subtitle,
    required this.categories,
    required this.accentColor,
  });

  final String title;
  final String subtitle;
  final List<Category> categories;
  final Color accentColor;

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
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    subtitle,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: categories.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        "Hali kategoriya yo'q",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textTertiary,
                            ),
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: categories.length,
                    itemBuilder: (_, i) => _CategoryItem(category: categories[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _CategoryItem extends ConsumerStatefulWidget {
  const _CategoryItem({required this.category});

  final Category category;

  @override
  ConsumerState<_CategoryItem> createState() => _CategoryItemState();
}

class _CategoryItemState extends ConsumerState<_CategoryItem> {
  bool _hovered = false;
  bool _deleting = false;

  @override
  Widget build(BuildContext context) {
    final cat = widget.category;
    final icon = _iconMap[cat.icon] ?? Icons.category_rounded;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        color: _hovered ? AppColors.bgElevated : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: cat.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: cat.color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cat.name,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                  ),
                  if (cat.isSystem)
                    Text(
                      'Tizim',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.textTertiary,
                            fontSize: 10,
                          ),
                    ),
                ],
              ),
            ),
            AnimatedOpacity(
              opacity: _hovered && !cat.isSystem ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 150),
              child: cat.isSystem
                  ? const SizedBox.shrink()
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _SmallBtn(
                          icon: Icons.delete_outline_rounded,
                          color: AppColors.danger,
                          isLoading: _deleting,
                          onTap: () => _delete(context, cat),
                        ),
                      ],
                    ),
            ),
            if (cat.isSystem)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.bgElevated,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Standart',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.textTertiary,
                        fontSize: 9,
                      ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _delete(BuildContext context, Category cat) {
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
          "'${cat.name}' kategoriyasi o'chiriladi.",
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
              setState(() => _deleting = true);
              await ref
                  .read(categoriesProvider.notifier)
                  .delete(cat.id);
              if (mounted) setState(() => _deleting = false);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text("O'chirish"),
          ),
        ],
      ),
    );
  }
}

class _SmallBtn extends StatelessWidget {
  const _SmallBtn({
    required this.icon,
    required this.color,
    required this.onTap,
    this.isLoading = false,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: isLoading
            ? Padding(
                padding: const EdgeInsets.all(7),
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              )
            : Icon(icon, size: 14, color: color),
      ),
    );
  }
}

class _AddCategoryDialog extends StatefulWidget {
  const _AddCategoryDialog({required this.onCreate});

  final void Function({
    required String name,
    required TransactionType type,
    required String color,
    required String icon,
  }) onCreate;

  @override
  State<_AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<_AddCategoryDialog> {
  final _nameController = TextEditingController();
  TransactionType _type = TransactionType.expense;
  String _color = _colorOptions[0];
  final String _icon = _iconOptions[0];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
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
                    "Yangi kategoriya",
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
              TextFormField(
                controller: _nameController,
                decoration:
                    const InputDecoration(labelText: 'Kategoriya nomi'),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              Text(
                "Turi",
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _TypeChip(
                    label: 'Daromad',
                    type: TransactionType.income,
                    selected: _type,
                    color: AppColors.income,
                    onTap: (t) => setState(() => _type = t),
                  ),
                  const SizedBox(width: 8),
                  _TypeChip(
                    label: 'Xarajat',
                    type: TransactionType.expense,
                    selected: _type,
                    color: AppColors.expense,
                    onTap: (t) => setState(() => _type = t),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                "Rang",
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _colorOptions.map((c) {
                  final colorVal =
                      Color(int.parse(c.replaceFirst('#', '0xFF')));
                  final isSelected = c == _color;
                  return GestureDetector(
                    onTap: () => setState(() => _color = c),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: colorVal,
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(
                                color: Colors.white,
                                width: 2,
                              )
                            : null,
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: colorVal.withValues(alpha: 0.5),
                                  blurRadius: 8,
                                )
                              ]
                            : null,
                      ),
                      child: isSelected
                          ? const Icon(Icons.check_rounded,
                              size: 14, color: Colors.white)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_nameController.text.isEmpty) return;
                    widget.onCreate(
                      name: _nameController.text,
                      type: _type,
                      color: _color,
                      icon: _icon,
                    );
                    Navigator.of(context).pop();
                  },
                  child: const Text('Saqlash'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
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

  @override
  Widget build(BuildContext context) {
    final isSelected = type == selected;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.1) : AppColors.bgElevated,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected
                  ? color.withValues(alpha: 0.4)
                  : const Color(0xFF334155),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: isSelected ? color : AppColors.textSecondary,
                  fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
          ),
        ),
      ),
    );
  }
}
