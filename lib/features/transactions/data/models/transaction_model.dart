import '../../domain/entities/transaction.dart';
import '../../../categories/data/models/category_model.dart';
import '../../../categories/domain/entities/category.dart';

class TransactionModel extends Transaction {
  const TransactionModel({
    required super.id,
    required super.amount,
    required super.type,
    super.category,
    super.categoryId,
    super.note,
    required super.date,
    required super.source,
    super.telegramUserId,
    required super.createdAt,
    required super.updatedAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final categoryJson = json['categories'] as Map<String, dynamic>?;
    final category =
        categoryJson != null ? CategoryModel.fromJson(categoryJson) : null;

    return TransactionModel(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      type: TransactionTypeX.fromString(json['type'] as String),
      category: category,
      categoryId: json['category_id'] as String?,
      note: json['note'] as String?,
      date: DateTime.parse(json['date'] as String),
      source: TransactionSourceX.fromString(json['source'] as String? ?? 'dashboard'),
      telegramUserId: json['telegram_user_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'amount': amount,
        'type': type.value,
        'category_id': categoryId,
        'note': note,
        'date': '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
        'source': source.value,
        'telegram_user_id': telegramUserId,
      };
}
