import 'package:flutter/material.dart';

enum TransactionType { income, expense }

class TransactionItem {
  final String id;
  final String description;
  final int amount;
  final TransactionType type;
  final String category;
  final DateTime date;
  final int iconCodePoint;

  const TransactionItem({
    required this.id,
    required this.description,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.iconCodePoint = 0xe8d5, // swap_horiz
  });

  IconData get icon => IconData(iconCodePoint, fontFamily: 'MaterialIcons');

  TransactionItem copyWith({
    String? description,
    int? amount,
    TransactionType? type,
    String? category,
    DateTime? date,
    int? iconCodePoint,
  }) {
    return TransactionItem(
      id: id,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      date: date ?? this.date,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'description': description,
    'amount': amount,
    'type': type.name,
    'category': category,
    'date': date.toIso8601String(),
    'iconCodePoint': iconCodePoint,
  };

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      id: json['id'] as String,
      description: json['description'] as String,
      amount: (json['amount'] as num).toInt(),
      type: TransactionType.values
          .firstWhere((e) => e.name == json['type'], orElse: () => TransactionType.expense),
      category: json['category'] as String? ?? 'Lainnya',
      date: DateTime.parse(json['date'] as String),
      iconCodePoint: (json['iconCodePoint'] as num?)?.toInt() ?? 0xe8d5,
    );
  }
}

class DayGroup {
  final String dateLabel;
  final DateTime date;
  final List<TransactionItem> transactions;

  const DayGroup({
    required this.dateLabel,
    required this.date,
    required this.transactions,
  });

  int get income => transactions
      .where((t) => t.type == TransactionType.income)
      .fold(0, (sum, t) => sum + t.amount);

  int get expense => transactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0, (sum, t) => sum + t.amount);

  int get balance => income - expense;
}

/// Kategori default beserta ikonnya.
class Categories {
  static const Map<String, IconData> all = {
    'Makanan': Icons.restaurant,
    'Transportasi': Icons.directions_car,
    'Gaji': Icons.payments,
    'Hiburan': Icons.movie,
    'Belanja': Icons.shopping_bag,
    'Tagihan': Icons.receipt_long,
    'Lainnya': Icons.category,
  };

  static const IconData defaultIcon = Icons.swap_horiz;

  static IconData iconFor(String category) =>
      all[category] ?? defaultIcon;
}