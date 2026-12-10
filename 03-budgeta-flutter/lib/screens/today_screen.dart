import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/finance_provider.dart';
import '../state/settings_provider.dart';
import '../widgets/add_transaction_sheet.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  void _openEditSheet(BuildContext context, transaction) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AddTransactionSheet(existing: transaction),
    );
  }

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ringkasan Keuangan'),
        actions: [
          IconButton(
            tooltip: 'Tema gelap/terang',
            icon: Icon(settings.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            onPressed: () => context.read<SettingsProvider>().toggle(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
        children: [
          if (finance.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (finance.hasError)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.error.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline_rounded, color: Colors.red),
                  const SizedBox(width: 10),
                  Expanded(child: Text(finance.errorMessage ?? 'Terjadi kesalahan.')),
                ],
              ),
            )
          else
            SummaryCard(
              total: finance.totalBalance,
              income: finance.todayIncome,
              expense: finance.todayExpense,
            ),
          const SizedBox(height: 22),
          Row(
            children: [
              const Text('Aktivitas hari ini', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const Spacer(),
              Text('${finance.todayTransactions.length} transaksi', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            ],
          ),
          const SizedBox(height: 12),
          if (finance.todayTransactions.isEmpty)
            EmptyStateCard(
              icon: Icons.receipt_long_rounded,
              title: 'Mulai catat keuangan kamu',
              subtitle: 'Tambahkan pemasukan atau pengeluaran pertama untuk melihat ringkasan harian yang lebih jelas.',
              actionLabel: 'Tambah transaksi',
              onAction: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                builder: (_) => const AddTransactionSheet(),
              ),
            )
          else
            ...finance.todayTransactions.map(
              (t) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TransactionTile(
                  transaction: t,
                  onEdit: () => _openEditSheet(context, t),
                  onDelete: () => context.read<FinanceProvider>().delete(t.id),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
