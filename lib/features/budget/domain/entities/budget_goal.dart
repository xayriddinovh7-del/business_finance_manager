import 'package:equatable/equatable.dart';

class BudgetGoal extends Equatable {
  const BudgetGoal({
    required this.categoryId,
    required this.categoryName,
    required this.categoryColor,
    required this.categoryIcon,
    required this.limitAmount,
    this.spentAmount = 0.0,
  });

  final String categoryId;
  final String categoryName;
  final String categoryColor; 
  final String categoryIcon;
  final double limitAmount;
  final double spentAmount;

  double get remainingAmount => (limitAmount - spentAmount).clamp(0, double.infinity);
  double get progress => limitAmount > 0 ? (spentAmount / limitAmount).clamp(0.0, 1.0) : 0.0;
  bool get isOverBudget => spentAmount > limitAmount;
  bool get isWarning => !isOverBudget && progress >= 0.7;

  BudgetGoal copyWith({
    String? categoryId,
    String? categoryName,
    String? categoryColor,
    String? categoryIcon,
    double? limitAmount,
    double? spentAmount,
  }) {
    return BudgetGoal(
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      categoryColor: categoryColor ?? this.categoryColor,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      limitAmount: limitAmount ?? this.limitAmount,
      spentAmount: spentAmount ?? this.spentAmount,
    );
  }

  Map<String, dynamic> toJson() => {
        'categoryId': categoryId,
        'categoryName': categoryName,
        'categoryColor': categoryColor,
        'categoryIcon': categoryIcon,
        'limitAmount': limitAmount,
      };

  factory BudgetGoal.fromJson(Map<String, dynamic> json) => BudgetGoal(
        categoryId: json['categoryId'] as String,
        categoryName: json['categoryName'] as String,
        categoryColor: json['categoryColor'] as String? ?? '#6B7280',
        categoryIcon: json['categoryIcon'] as String? ?? 'category',
        limitAmount: (json['limitAmount'] as num).toDouble(),
      );

  @override
  List<Object?> get props => [categoryId, limitAmount, spentAmount];
}
