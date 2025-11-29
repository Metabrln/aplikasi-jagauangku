import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import '../db/database_helper.dart';

// -------------------------------------------------------------------
// --- Halaman Edit Pengeluaran (STATEFUL) ---
// -------------------------------------------------------------------

class EditPengeluaranScreen extends StatefulWidget {
  // Wajib menerima objek Transaction yang akan diedit
  final Transaction transaction;

  const EditPengeluaranScreen({super.key, required this.transaction});

  @override
  State<EditPengeluaranScreen> createState() => _EditPengeluaranScreenState();
}

class _EditPengeluaranScreenState extends State<EditPengeluaranScreen> {
  // Controller untuk menangani input form
  late TextEditingController _keteranganController;
  late TextEditingController _jumlahController;
  late TextEditingController _tanggalController; // Controller baru untuk tanggal

  // State untuk menyimpan tanggal yang dipilih (DateTime)
  DateTime? _selectedDate;

  // ID dari transaksi yang sedang diedit
  int? _transactionId;

  @override
  void initState() {
    super.initState();
    // Inisialisasi controller dengan data dari widget.transaction
    final transaction = widget.transaction;

    _transactionId = transaction.id;
    _keteranganController = TextEditingController(text: transaction.title);

    // Mengubah jumlah (double) menjadi string tanpa format mata uang
    _jumlahController = TextEditingController(text: transaction.amount.toStringAsFixed(0));

    _selectedDate = transaction.date;
    // Inisialisasi controller tanggal dengan format yang diinginkan
    _tanggalController = TextEditingController(text: DateFormat('dd MMMM yyyy').format(transaction.date));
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
      helpText: 'Pilih Tanggal Transaksi',
      cancelText: 'Batalkan',
      confirmText: 'Pilih',
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: const Color(0xFF6A99E8),
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF6A99E8),
              onPrimary: Colors.white,
            ),
            buttonTheme: const ButtonThemeData(textTheme: ButtonTextTheme.primary),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        // Update controller teks tanggal dengan format yang diinginkan
        _tanggalController.text = DateFormat('dd MMMM yyyy').format(picked);
      });
    }
  }

  // Fungsi untuk menyimpan perubahan ke database (direncanakan ulang dari _saveChanges)
  Future<void> _updateTransaction(BuildContext context) async {
    final newTitle = _keteranganController.text.trim();
    // Gunakan replaceAll('.', '') untuk menghapus titik ribuan jika ada (sesuai Pemasukan)
    final rawAmountText = _jumlahController.text.trim().replaceAll('.', '');
    final date = _selectedDate;

    // --- Validasi Input ---
    if (_transactionId == null || newTitle.isEmpty || rawAmountText.isEmpty || date == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data tidak valid atau ID hilang.')),
      );
      return;
    }

    final newAmount = double.tryParse(rawAmountText);
    if (newAmount == null || newAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jumlah harus berupa angka positif.')),
      );
      return;
    }

    // --- Pembuatan Model Update ---
    final updatedTransaction = widget.transaction.copy(
      // Copy mempertahankan 'type' dari objek awal (seharusnya "Pengeluaran")
      title: newTitle,
      amount: newAmount,
      date: date,
    );

    try {
      // Update data di database
      await DatabaseHelper.instance.update(updatedTransaction);

      // Pemberitahuan sukses
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Data Pengeluaran berhasil diubah.")),
        );
        // Kembali ke halaman sebelumnya dan kirim sinyal refresh (true)
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      print('Error updating expense data: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal menyimpan perubahan: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    // Safety check: jika objek transaction entah bagaimana tidak valid
    if (widget.transaction.id == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Error Data'),
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text("Error: ID Transaksi tidak ditemukan atau tidak valid.", style: TextStyle(fontSize: 18, color: Colors.red)),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Data Pengeluaran'),
        backgroundColor: const Color(0xFF6A99E8),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        // Menghilangkan Form dan FormKey, validasi dilakukan di _updateTransaction
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Input Keterangan ---
            const Text(
              'Keterangan',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            const SizedBox(height: 8),
            _buildInputField(
              controller: _keteranganController,
              keyboardType: TextInputType.text,
            ),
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
              // Tetap tambahkan formatter ini untuk UX yang lebih baik (hanya angka yang diizinkan)
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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

            // --- Tombol Edit Data Pengeluaran ---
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
    List<TextInputFormatter>? inputFormatters,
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
      child: TextField( // Menggunakan TextField
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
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
        controller: _tanggalController, // Menggunakan controller tanggal
        readOnly: true,
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          hintText: 'Pilih Tanggal',
          suffixIcon: IconButton(
            icon: const Icon(Icons.calendar_today, color: Colors.black54),
            onPressed: () => _selectDate(context),
          ),
        ),
      ),
    );
  }

  /// Membangun tombol submit besar (Edit Data Pengeluaran)
  Widget _buildSubmitButton(BuildContext context) {
    return Center(
      child: ElevatedButton(
        onPressed: () => _updateTransaction(context), // Panggil fungsi update
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6A99E8), // Warna biru
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
          elevation: 5,
        ),
        child: const Text(
          'Edit Data Pengeluaran', // Teks tombol disesuaikan
          style: TextStyle(fontSize: 18, color: Colors.white),
        ),
      ),
    );
  }
}