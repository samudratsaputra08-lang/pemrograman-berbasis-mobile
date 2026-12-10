import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/transaction.dart';
import '../utils/currency.dart';

/// Layanan ekspor data ke CSV dan PDF.
class ExportService {
  Future<void> exportCsv(List<TransactionItem> items) async {
    final rows = <List<dynamic>>[
      ['Tanggal', 'Deskripsi', 'Kategori', 'Tipe', 'Jumlah'],
      ...items.map((t) => [
            t.date.toIso8601String(),
            t.description,
            t.category,
            t.type == TransactionType.income ? 'Pemasukan' : 'Pengeluaran',
            t.amount,
          ]),
    ];
    final csv = const ListToCsvConverter().convert(rows);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/budgeta_export.csv');
    await file.create(recursive: true);
    final bytes = utf8.encode(csv);
    await file.writeAsBytes(bytes, flush: true);
    await Share.shareXFiles(
      [XFile(file.path, name: 'budgeta_export.csv', mimeType: 'text/csv')],
      text: 'Ekspor data Budgeta',
    );
  }

  Future<void> exportPdf(List<TransactionItem> items) async {
    final doc = pw.Document();
    final income = items
        .where((t) => t.type == TransactionType.income)
        .fold<int>(0, (s, t) => s + t.amount);
    final expense = items
        .where((t) => t.type == TransactionType.expense)
        .fold<int>(0, (s, t) => s + t.amount);

    doc.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Header(level: 0, text: 'Laporan Keuangan Budgeta'),
          pw.Paragraph(
            text:
                'Pemasukan: ${formatRupiah(income)}   Pengeluaran: ${formatRupiah(expense)}   Saldo: ${formatRupiah(income - expense)}',
          ),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headers: ['Tanggal', 'Deskripsi', 'Kategori', 'Tipe', 'Jumlah'],
            data: items
                .map((t) => [
                      '${t.date.day}/${t.date.month}/${t.date.year}',
                      t.description,
                      t.category,
                      t.type == TransactionType.income
                          ? 'Pemasukan'
                          : 'Pengeluaran',
                      formatRupiah(t.amount),
                    ])
                .toList(),
          ),
        ],
      ),
    );

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/budgeta_laporan.pdf');
    await file.create(recursive: true);
    final pdfBytes = await doc.save();
    await file.writeAsBytes(pdfBytes, flush: true);
    await Share.shareXFiles(
      [XFile(file.path, name: 'budgeta_laporan.pdf', mimeType: 'application/pdf')],
      text: 'Laporan Budgeta (PDF)',
    );
  }
}
