import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction.dart';

enum DateRange { week, month, quarter }

extension DateRangeX on DateRange {
  int get days => switch (this) {
        DateRange.week => 7,
        DateRange.month => 30,
        DateRange.quarter => 90,
      };

  String get label => switch (this) {
        DateRange.week => '7 Hari',
        DateRange.month => '30 Hari',
        DateRange.quarter => '90 Hari',
      };
}

class FinanceProvider extends ChangeNotifier {
  static const _storageKey = 'budgeta_transactions';
  final SupabaseClient _supabase = Supabase.instance.client;
  final _uuid = const Uuid();

  final List<TransactionItem> _transactions = [];
  DateRange _range = DateRange.week;
  bool _isLoading = true;
  bool _hasError = false;
  String? _errorMessage;

  List<TransactionItem> get transactions => List.unmodifiable(_transactions);
  DateRange get range => _range;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  String? get errorMessage => _errorMessage;

  String? get _userId => _supabase.auth.currentUser?.id;

  void setRange(DateRange r) {
    _range = r;
    notifyListeners();
  }

  Future<void> load() async {
    _isLoading = true;
    _hasError = false;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = _supabase.auth.currentUser;
      _transactions.clear();

      if (user != null) {
        await _loadRemoteTransactions();
        await _saveLocalCache();
      } else {
        await _loadLocalTransactions();
      }

      _sort();
    } catch (e) {
      _hasError = true;
      _errorMessage = 'Tidak dapat memuat data keuangan saat ini.';
      if (_supabase.auth.currentUser != null) {
        await _loadLocalTransactions();
        _sort();
        _hasError = false;
        _errorMessage = null;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadLocalTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    _transactions.clear();
    if (raw != null) {
      final list = (jsonDecode(raw) as List)
          .map((e) => TransactionItem.fromJson(e as Map<String, dynamic>))
          .toList();
      _transactions.addAll(list);
    }
  }

  Future<void> _saveLocalCache() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(_transactions.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, raw);
  }

  Future<void> _loadRemoteTransactions() async {
    final uid = _userId;
    if (uid == null) return;

    final response = await _supabase
        .from('transactions')
        .select()
        .eq('user_id', uid)
        .order('transaction_date', ascending: false);

    final rows = response as List<dynamic>? ?? const [];
    final categoryMap = await _loadCategoryNames(uid);

    _transactions.clear();
    for (final row in rows) {
      final data = row as Map<String, dynamic>;
      final categoryId = data['category_id'] as String?;
      final categoryName = categoryId != null
          ? (categoryMap[categoryId] ?? 'Lainnya')
          : 'Lainnya';

      _transactions.add(
        TransactionItem(
          id: data['id'] as String,
          description: data['description'] as String,
          amount: (data['amount'] as num).toInt(),
          type: data['type'] == 'income'
              ? TransactionType.income
              : TransactionType.expense,
          category: categoryName,
          date: DateTime.parse(data['transaction_date'] as String),
          iconCodePoint: (data['icon_code_point'] as num?)?.toInt() ?? 0xe8d5,
        ),
      );
    }
  }

  Future<Map<String, String>> _loadCategoryNames(String uid) async {
    final response = await _supabase.from('categories').select('id, name').eq('user_id', uid);
    final rows = response as List<dynamic>? ?? const [];
    return {
      for (final row in rows)
        (row as Map<String, dynamic>)['id'] as String: (row['name'] as String?) ?? 'Lainnya',
    };
  }

  Future<void> _saveTransactionToCloud(TransactionItem item) async {
    try {
      final uid = _userId;
      if (uid == null) return;

      final categoryId = await _ensureCategoryForUser(uid, item.category, item.type.name);
      final accountId = await _ensureAccountForUser(uid);

      await _supabase.from('transactions').upsert({
        'id': item.id,
        'user_id': uid,
        'account_id': accountId,
        'category_id': categoryId,
        'description': item.description,
        'amount': item.amount,
        'type': item.type.name,
        'transaction_date': item.date.toIso8601String(),
        'note': item.description,
        'icon_code_point': item.iconCodePoint,
      }, onConflict: 'id');
    } catch (_) {
      // Ignore cloud write failures and keep local cache.
    }
  }

  Future<String?> _ensureCategoryForUser(String uid, String categoryName, String type) async {
    final existing = await _supabase
        .from('categories')
        .select('id')
        .eq('user_id', uid)
        .eq('name', categoryName)
        .maybeSingle();

    if (existing != null) {
      return existing['id'] as String?;
    }

    final inserted = await _supabase.from('categories').insert({
      'user_id': uid,
      'name': categoryName,
      'type': type,
      'icon_code_point': 0xe8d5,
    }).select('id').single();

    return inserted['id'] as String?;
  }

  Future<String?> _ensureAccountForUser(String uid) async {
    final existing = await _supabase
        .from('accounts')
        .select('id')
        .eq('user_id', uid)
        .order('created_at', ascending: true)
        .limit(1)
        .maybeSingle();

    if (existing != null) {
      return existing['id'] as String?;
    }

    final inserted = await _supabase.from('accounts').insert({
      'user_id': uid,
      'account_name': 'Cash',
      'account_type': 'cash',
      'balance': 0,
      'is_active': true,
    }).select('id').single();

    return inserted['id'] as String?;
  }

  Future<void> _deleteTransactionFromCloud(String id) async {
    try {
      await _supabase.from('transactions').delete().eq('id', id);
    } catch (_) {
      // Ignore cloud delete failures and keep local cache.
    }
  }

  void _sort() => _transactions.sort((a, b) => b.date.compareTo(a.date));

  // ----- CRUD -----
  Future<void> add(TransactionItem item) async {
    _transactions.add(item);
    _sort();
    notifyListeners();
    await _saveTransactionToCloud(item);
    await _saveLocalCache();
  }

  Future<void> update(TransactionItem item) async {
    final i = _transactions.indexWhere((t) => t.id == item.id);
    if (i != -1) {
      _transactions[i] = item;
      _sort();
      notifyListeners();
      await _saveTransactionToCloud(item);
      await _saveLocalCache();
    }
  }

  Future<void> delete(String id) async {
    _transactions.removeWhere((t) => t.id == id);
    notifyListeners();
    await _deleteTransactionFromCloud(id);
    await _saveLocalCache();
  }

  String newId() => _uuid.v4();

  // ----- Derived data -----
  List<TransactionItem> get _inRange {
    final cutoff = DateTime.now().subtract(Duration(days: _range.days));
    return _transactions.where((t) => t.date.isAfter(cutoff)).toList();
  }

  int get totalBalance => _transactions.fold(
      0,
      (sum, t) =>
          sum + (t.type == TransactionType.income ? t.amount : -t.amount));

  bool _isToday(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  int get todayIncome => _transactions
      .where((t) => _isToday(t.date) && t.type == TransactionType.income)
      .fold(0, (s, t) => s + t.amount);

  int get todayExpense => _transactions
      .where((t) => _isToday(t.date) && t.type == TransactionType.expense)
      .fold(0, (s, t) => s + t.amount);

  List<TransactionItem> get todayTransactions =>
      _transactions.where((t) => _isToday(t.date)).toList();

  /// Mengelompokkan transaksi dalam rentang per hari (terbaru dahulu).
  List<DayGroup> get groupedHistory {
    final map = <String, List<TransactionItem>>{};
    for (final t in _inRange) {
      final key = '${t.date.year}-${t.date.month}-${t.date.day}';
      map.putIfAbsent(key, () => []).add(t);
    }
    final groups = map.entries.map((e) {
      final d = e.value.first.date;
      return DayGroup(
        date: DateTime(d.year, d.month, d.day),
        dateLabel: _formatDateLabel(d),
        transactions: e.value,
      );
    }).toList();
    groups.sort((a, b) => b.date.compareTo(a.date));
    return groups;
  }

  /// Titik tren saldo kumulatif untuk rentang aktif.
  List<double> get trendSpots {
    final days = _range.days;
    final now = DateTime.now();
    final spots = <double>[];
    for (int i = days - 1; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final cumulative = _transactions
          .where((t) => !t.date.isAfter(DateTime(day.year, day.month, day.day, 23, 59, 59)))
          .fold<int>(
              0,
              (s, t) => s +
                  (t.type == TransactionType.income ? t.amount : -t.amount));
      spots.add(cumulative.toDouble());
    }
    return spots;
  }

  List<String> get trendLabels {
    const dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final days = _range.days;
    final now = DateTime.now();
    final labels = <String>[];
    for (int i = days - 1; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      labels.add(dayNames[day.weekday - 1]);
    }
    return labels;
  }

  static const _monthsId = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];
  static const _daysId = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'
  ];

  String _formatDateLabel(DateTime d) =>
      '${_daysId[d.weekday - 1]}, ${d.day} ${_monthsId[d.month - 1]} ${d.year}';
}
