import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/export_service.dart';
import '../state/finance_provider.dart';
import '../widgets/day_group_card.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/trend_chart_card.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Future<void> _export(BuildContext context, String type) async {
    final finance = context.read<FinanceProvider>();
    final service = ExportService();
    try {
      if (type == 'csv') {
        await service.exportCsv(finance.transactions);
      } else {
        await service.exportPdf(finance.transactions);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(type == 'csv' ? 'Data CSV berhasil diekspor' : 'Data PDF berhasil diekspor')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengekspor: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat & Analisis'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.ios_share_rounded),
            tooltip: 'Ekspor data',
            onSelected: (v) => _export(context, v),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'csv', child: Text('Ekspor CSV')),
              PopupMenuItem(value: 'pdf', child: Text('Ekspor PDF')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (finance.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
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
            const TrendChartCard(),
          const SizedBox(height: 24),
          Row(
            children: [
              const Text('Detail transaksi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const Spacer(),
              Text('${finance.groupedHistory.length} hari', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            ],
          ),
          const SizedBox(height: 12),
          if (finance.groupedHistory.isEmpty)
            const EmptyStateCard(
              icon: Icons.insights_rounded,
              title: 'Belum ada data histori',
              subtitle: 'Transaksi yang Anda tambah akan muncul di sini beserta tren keuangan Anda.',
              actionLabel: 'Tambah transaksi',
            )
          else
            ...finance.groupedHistory.map((group) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: DayGroupCard(group: group),
                )),
        ],
      ),
    );
  }
}
