import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Digunakan untuk memformat tanggal
import '../models/transaction_model.dart';
import '../db/database_helper.dart';

// -------------------------------------------------------------------
// --- Halaman Tambah Pemasukan (STATEFUL) ---
// -------------------------------------------------------------------

class TambahPemasukanScreen extends StatefulWidget {
  const TambahPemasukanScreen({super.key});

  @override
  State<TambahPemasukanScreen> createState() => _TambahPemasukanScreenState();
}

class _TambahPemasukanScreenState extends State<TambahPemasukanScreen> {
  // Controller untuk menangani input form
  final _keteranganController = TextEditingController();
  final _jumlahController = TextEditingController();
  final _tanggalController = TextEditingController();

  // State untuk menyimpan tanggal yang dipilih (DateTime)
  DateTime? _selectedDate;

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
        // Format tanggal ke string untuk ditampilkan di TextField
        _tanggalController.text = DateFormat('dd MMMM yyyy').format(picked);
      });
    }
  }

  /// Fungsi untuk menyimpan data transaksi baru ke database
  Future<void> _saveTransaction() async {
    final title = _keteranganController.text.trim();
    final amountText = _jumlahController.text.trim().replaceAll('.', ''); // Hapus titik (separator ribuan)
    final date = _selectedDate;

    // --- Validasi Input ---
    if (title.isEmpty || amountText.isEmpty || date == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua kolom harus diisi!')),
      );
      return;
    }

    // Konversi Jumlah ke double
    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jumlah harus berupa angka positif.')),
      );
      return;
    }

    // --- Pembuatan Model & Penyimpanan ---
    final newTransaction = Transaction(
      title: title,
      type: "Pemasukan", // Tipe sudah pasti Pemasukan
      date: date,
      amount: amount,
    );

    try {
      await DatabaseHelper.instance.create(newTransaction);

      // Pemberitahuan sukses
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pemasukan berhasil ditambahkan!')),
      );

      // Kembali ke halaman sebelumnya (PemasukanScreen) dan kirim sinyal refresh (true)
      Navigator.pop(context, true);

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan data: $e')),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Data Pemasukan'),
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
            // Menggunakan controller _jumlahController
            _buildInputField(
              controller: _jumlahController,
              keyboardType: TextInputType.number,
              // Hint text lebih spesifik
              hintText: 'Contoh: 1500000',
            ),
            const SizedBox(height: 25),

            // --- Input Tanggal ---
            const Text(
              'Tanggal',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            const SizedBox(height: 8),
            // Menggunakan controller _tanggalController dan fungsi _selectDate
            _buildDateField(context),
            const SizedBox(height: 50),

            // --- Tombol Tambah Data Pemasukan ---
            _buildSubmitButton(context),
          ],
        ),
      ),
    );
  }

  /// Membangun TextField standar dengan border rounded
  Widget _buildInputField({
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    String hintText = '',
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
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          hintText: hintText,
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
        controller: _tanggalController, // Gunakan controller untuk menampilkan tanggal
        readOnly: true,
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          hintText: 'Pilih Tanggal',
          suffixIcon: IconButton(
            icon: const Icon(Icons.calendar_today, color: Colors.black54),
            onPressed: () {
              // Panggil fungsi pemilih tanggal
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
        onPressed: _saveTransaction, // Panggil fungsi penyimpanan
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6A99E8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
          elevation: 5,
        ),
        child: const Text(
          'Tambah Data Pemasukan',
          style: TextStyle(fontSize: 18, color: Colors.white),
        ),
      ),
    );
  }
}