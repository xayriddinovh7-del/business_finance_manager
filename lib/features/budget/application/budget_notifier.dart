import 'dart:convert';
import 'dart:core' as categoryId;
import 'dart:core';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/entities/budget_goal.dart';
import '../../../core/providers/providers.dart';
import '../../categories/domain/entities/category.dart';
import '../../overview/application/overview_notifier.dart';

const _kBudgetKey = 'budget_goals_v1';

final _sharedPrefsProvider = FutureProvider<SharedPreferences>((ref) async {
  return SharedPreferences.getInstance();
});

final _rawBudgetGoalsProvider = FutureProvider<List<BudgetGoal>>((ref) async {
  final prefs = await ref.watch(_sharedPrefsProvider.future);
  final raw = prefs.getString(_kBudgetKey);
  if (raw == null) return [];
  final list = jsonDecode(raw) as List<dynamic>;
  return list
      .map((e) => BudgetGoal.fromJson(e as Map<String, dynamic>))
      .toList();
});

final budgetGoalsProvider = FutureProvider<List<BudgetGoal>>((ref) async {
  final goals = await ref.watch(_rawBudgetGoalsProvider.future);
  if (goals.isEmpty) return [];

  final period = ref.watch(selectedPeriodProvider);
  final repo = ref.watch(transactionsRepositoryProvider);

  final spent = await repo.getByCategory(
    start: period.start ?? DateTime(DateTime.now().year, DateTime.now().month, 1),
    end: period.end ?? DateTime.now(),
    type: TransactionType.expense,
  );

  final spentMap = <String, double>{
    for (final s in spent)
      s['categoryId'] as String: (s['amount'] as double),
  };

  return goals.map((g) => g.copyWith(
        spentAmount: spentMap[g.categoryId] ?? 0.0,
      )).toList();
});

final budgetSummaryProvider = Provider<AsyncValue<Map<String, double>>>((ref) {
  return ref.watch(budgetGoalsProvider).whenData((goals) {
    final totalLimit = goals.fold<double>(0, (s, g) => s + g.limitAmount);
    final totalSpent = goals.fold<double>(0, (s, g) => s + g.spentAmount);
    return {
      'totalLimit': totalLimit,
      'totalSpent': totalSpent,
      'remaining': (totalLimit - totalSpent).clamp(0, double.infinity),
    };
  });
});

class BudgetNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<SharedPreferences> get _prefs async =>
      SharedPreferences.getInstance();

  Future<List<BudgetGoal>> _loadGoals() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_kBudgetKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => BudgetGoal.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> _save(List<BudgetGoal> goals) async {
    final prefs = await _prefs;
    await prefs.setString(_kBudgetKey, jsonEncode(goals.map((g) => g.toJson()).toList()));
    ref.invalidate(_rawBudgetGoalsProvider);
    ref.invalidate(budgetGoalsProvider);
  }

 categoryId.
  Future<void> setBudget({
    required String categoryId,
    required String categoryName,
    required String categoryColor,
    required String categoryIcon,
    required double limit,
  }) async {
    final goals = await _loadGoals();
    final idx = goals.indexWhere((g) => g.categoryId == categoryId);
    final newGoal = BudgetGoal(
      categoryId: categoryId,
      categoryName: categoryName,
      categoryColor: categoryColor,
      categoryIcon: categoryIcon,
      limitAmount: limit,
    );
    if (idx >= 0) {
      goals[idx] = newGoal;
    } else {
      goals.add(newGoal);
    }
    await _save(goals);
  }

categoryId.
  Future<void> removeBudget(String categoryId) async {
    final goals = await _loadGoals();
    goals.removeWhere((g) => g.categoryId == categoryId);
    await _save(goals);
  }
}

final budgetNotifierProvider = NotifierProvider<BudgetNotifier, void>(
  BudgetNotifier.new,
);
