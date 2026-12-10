import 'package:intl/intl.dart';

/// Memformat angka menjadi format Rupiah dengan pemisah ribuan titik.
/// Contoh: 545974 -> "Rp 545.974".
String formatRupiah(num value) {
  final formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  return formatter.format(value);
}
