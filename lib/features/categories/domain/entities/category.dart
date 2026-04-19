import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum TransactionType { income, expense }

extension TransactionTypeX on TransactionType {
  String get label => this == TransactionType.income ? 'Daromad' : 'Xarajat';
  String get value => name;

  static TransactionType fromString(String s) =>
      s == 'income' ? TransactionType.income : TransactionType.expense;
}

class Category extends Equatable {
  const Category({
    required this.id,
    required this.name,
    required this.type,
    required this.color,
    required this.icon,
    required this.isSystem,
    required this.createdAt,
  });

  final String id;
  final String name;
  final TransactionType type;
  final Color color;
  final String icon;
  final bool isSystem;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, name, type, color, icon, isSystem];
}
