import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../state/finance_provider.dart';
import '../theme/app_theme.dart';

class AddTransactionSheet extends StatefulWidget {
  final TransactionItem? existing;
  const AddTransactionSheet({super.key, this.existing});

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  late TransactionType _type;
  late TextEditingController _descController;
  late TextEditingController _amountController;
  String? _category;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _type = e?.type ?? TransactionType.income;
    _descController = TextEditingController(text: e?.description ?? '');
    _amountController = TextEditingController(text: e == null ? '' : e.amount.toString());
    _category = e?.category;
  }

  @override
  void dispose() {
    _descController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _save() {
    final amount = int.tryParse(_amountController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    if (_descController.text.trim().isEmpty || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Isi deskripsi dan jumlah yang valid.')));
      return;
    }
    final finance = context.read<FinanceProvider>();
    final category = _category ?? 'Lainnya';
    final icon = Categories.iconFor(category).codePoint;

    if (widget.existing == null) {
      finance.add(TransactionItem(
        id: finance.newId(),
        description: _descController.text.trim(),
        amount: amount,
        type: _type,
        category: category,
        date: DateTime.now(),
        iconCodePoint: icon,
      ));
    } else {
      finance.update(widget.existing!.copyWith(
        description: _descController.text.trim(),
        amount: amount,
        type: _type,
        category: category,
        iconCodePoint: icon,
      ));
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isEdit = widget.existing != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 16),
            Text(isEdit ? 'Edit Transaksi' : 'Tambah Transaksi Baru', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(isEdit ? 'Perbarui rincian transaksi yang sudah ada.' : 'Catat pemasukan dan pengeluaran dengan cepat.', style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
            const SizedBox(height: 20),
            _segmentControl(),
            const SizedBox(height: 18),
            _label('Deskripsi'),
            TextField(controller: _descController, decoration: const InputDecoration(hintText: 'Masukkan deskripsi')),
            const SizedBox(height: 14),
            _label('Jumlah'),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(hintText: 'Masukkan jumlah', prefixText: 'Rp '),
            ),
            const SizedBox(height: 14),
            _label('Kategori'),
            DropdownButtonFormField<String>(
              value: _category,
              isExpanded: true,
              hint: const Text('Pilih Kategori'),
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
              items: Categories.all.keys.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _category = v),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: Text(isEdit ? 'Simpan Perubahan' : 'Simpan Transaksi'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
      );

  Widget _segmentControl() {
    return Row(
      children: [
        Expanded(
          child: _segmentButton(
            label: 'Pemasukan',
            selected: _type == TransactionType.income,
            selectedColor: AppColors.income,
            onTap: () => setState(() => _type = TransactionType.income),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _segmentButton(
            label: 'Pengeluaran',
            selected: _type == TransactionType.expense,
            selectedColor: AppColors.expense,
            onTap: () => setState(() => _type = TransactionType.expense),
          ),
        ),
      ],
    );
  }

  Widget _segmentButton({required String label, required bool selected, required Color selectedColor, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? selectedColor : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(label, style: TextStyle(color: selected ? Colors.white : Colors.black54, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
