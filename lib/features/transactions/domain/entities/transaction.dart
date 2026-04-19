import 'package:equatable/equatable.dart';
import '../../../categories/domain/entities/category.dart';

enum TransactionSource { telegramBot, dashboard }

extension TransactionSourceX on TransactionSource {
  String get label =>
      this == TransactionSource.telegramBot ? 'Telegram Bot' : 'Dashboard';
  String get value =>
      this == TransactionSource.telegramBot ? 'telegram_bot' : 'dashboard';

  static TransactionSource fromString(String s) =>
      s == 'telegram_bot' ? TransactionSource.telegramBot : TransactionSource.dashboard;
}

class Transaction extends Equatable {
  const Transaction({
    required this.id,
    required this.amount,
    required this.type,
    this.category,
    this.categoryId,
    this.note,
    required this.date,
    required this.source,
    this.telegramUserId,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final double amount;
  final TransactionType type;
  final Category? category;
  final String? categoryId;
  final String? note;
  final DateTime date;
  final TransactionSource source;
  final String? telegramUserId;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isIncome => type == TransactionType.income;
  bool get isExpense => type == TransactionType.expense;

  @override
  List<Object?> get props => [id, amount, type, categoryId, note, date, source];
}
