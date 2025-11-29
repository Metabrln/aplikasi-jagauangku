import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import '../db/database_helper.dart';

// -------------------------------------------------------------------
// --- Halaman Edit Pemasukan (STATEFUL) ---
// -------------------------------------------------------------------

class EditPemasukanScreen extends StatefulWidget {
  // Properti untuk menampung data transaksi yang akan diedit
  final Transaction? transaction; // Dibuat opsional, tapi idealnya selalu ada

  const EditPemasukanScreen({super.key, this.transaction});

  @override
  State<EditPemasukanScreen> createState() => _EditPemasukanScreenState();
}

class _EditPemasukanScreenState extends State<EditPemasukanScreen> {
  // Controller untuk menangani input form
  final _keteranganController = TextEditingController();
  final _jumlahController = TextEditingController();
  final _tanggalController = TextEditingController();

  // State untuk menyimpan tanggal yang dipilih (DateTime)
  DateTime? _selectedDate;

  // ID dari transaksi yang sedang diedit (Diperlukan untuk fungsi update)
  int? _transactionId;

  @override
  void initState() {
    super.initState();
    // Inisialisasi controller dengan data transaksi yang diterima
    if (widget.transaction != null) {
      final transaction = widget.transaction!;
      _transactionId = transaction.id;
      _keteranganController.text = transaction.title;

      // Mengubah jumlah (double) menjadi string tanpa format mata uang
      _jumlahController.text = transaction.amount.toStringAsFixed(0);

      _selectedDate = transaction.date;
      _tanggalController.text = DateFormat('dd MMMM yyyy').format(transaction.date);
    }
  }

  @override
  void dispose() {
    _keteranganController.dispose();
    _jumlahController.dispose();
    _tanggalController.dispose();
    super.dispose();
  }

  /// Fungsi untuk menampilkan Date Picker dan memperbarui input tanggal
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2030),
      helpText: 'Pilih Tanggal Pemasukan',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _tanggalController.text = DateFormat('dd MMMM yyyy').format(picked);
      });
    }
  }

  /// Fungsi untuk mengupdate data transaksi ke database
  Future<void> _updateTransaction() async {
    final title = _keteranganController.text.trim();
    final amountText = _jumlahController.text.trim().replaceAll('.', '');
    final date = _selectedDate;

    // --- Validasi Input ---
    if (_transactionId == null || title.isEmpty || amountText.isEmpty || date == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data tidak valid atau ID hilang.')),
      );
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jumlah harus berupa angka positif.')),
      );
      return;
    }

    // --- Pembuatan Model Update ---
    final updatedTransaction = Transaction(
      id: _transactionId,
      title: title,
      type: "Pemasukan", // Tipe tetap Pemasukan
      date: date,
      amount: amount,
    );

    try {
      await DatabaseHelper.instance.update(updatedTransaction);

      // Pemberitahuan sukses
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pemasukan berhasil diperbarui!')),
      );

      // Kembali ke halaman sebelumnya dan kirim sinyal refresh (true)
      Navigator.pop(context, true);

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui data: $e')),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    // Tampilkan pesan error jika data awal tidak ada
    if (widget.transaction == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Error Edit'),
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text("Error: Data transaksi tidak ditemukan.", style: TextStyle(color: Colors.red)),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Data Pemasukan'),
        backgroundColor: const Color(0xFF6A99E8),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Input Keterangan ---
            const Text(
              'Keterangan',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            const SizedBox(height: 8),
            _buildInputField(controller: _keteranganController),
            const SizedBox(height: 25),

            // --- Input Jumlah ---
            const Text(
              'Jumlah (Rp)',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            const SizedBox(height: 8),
            _buildInputField(
              controller: _jumlahController,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 25),

            // --- Input Tanggal ---
            const Text(
              'Tanggal',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            const SizedBox(height: 8),
            _buildDateField(context),
            const SizedBox(height: 50),

            // --- Tombol Edit Data Pemasukan ---
            _buildSubmitButton(context),
          ],
        ),
      ),
    );
  }

  /// Membangun TextField standar
  Widget _buildInputField({
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: const InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          hintText: '',
        ),
      ),
    );
  }

  /// Membangun input Tanggal dengan ikon kalender
  Widget _buildDateField(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: _tanggalController,
        readOnly: true,
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          hintText: 'Pilih Tanggal',
          suffixIcon: IconButton(
            icon: const Icon(Icons.calendar_today, color: Colors.black54),
            onPressed: () {
              _selectDate(context);
            },
          ),
        ),
      ),
    );
  }

  /// Membangun tombol submit besar
  Widget _buildSubmitButton(BuildContext context) {
    return Center(
      child: ElevatedButton(
        onPressed: _updateTransaction, // Panggil fungsi update
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6A99E8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
          elevation: 5,
        ),
        child: const Text(
          'Edit Data Pemasukan',
          style: TextStyle(fontSize: 18, color: Colors.white),
        ),
      ),
    );
  }
}