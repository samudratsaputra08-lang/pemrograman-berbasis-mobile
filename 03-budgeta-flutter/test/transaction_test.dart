import 'package:flutter_test/flutter_test.dart';
import 'package:budgeta/models/transaction.dart';

void main() {
  group('DayGroup', () {
    final base = DateTime(2025, 7, 2);
    final group = DayGroup(
      dateLabel: 'Rabu, 2 Juli 2025',
      date: base,
      transactions: [
        TransactionItem(
          id: '1',
          description: 'Gaji',
          amount: 1000000,
          type: TransactionType.income,
          category: 'Gaji',
          date: base,
        ),
        TransactionItem(
          id: '2',
          description: 'Grab',
          amount: 62500,
          type: TransactionType.expense,
          category: 'Transportasi',
          date: base,
        ),
      ],
    );

    test('menghitung total pemasukan', () {
      expect(group.income, 1000000);
    });

    test('menghitung total pengeluaran', () {
      expect(group.expense, 62500);
    });

    test('menghitung saldo', () {
      expect(group.balance, 937500);
    });
  });

  group('TransactionItem serialisasi', () {
    test('toJson lalu fromJson menghasilkan nilai yang sama', () {
      final item = TransactionItem(
        id: 'abc',
        description: 'Uang jajan',
        amount: 500000,
        type: TransactionType.income,
        category: 'Gaji',
        date: DateTime(2025, 7, 10),
        iconCodePoint: 0xe8d5,
      );
      final restored = TransactionItem.fromJson(item.toJson());
      expect(restored.id, item.id);
      expect(restored.description, item.description);
      expect(restored.amount, item.amount);
      expect(restored.type, item.type);
      expect(restored.category, item.category);
      expect(restored.date, item.date);
      expect(restored.iconCodePoint, item.iconCodePoint);
    });
  });
}
