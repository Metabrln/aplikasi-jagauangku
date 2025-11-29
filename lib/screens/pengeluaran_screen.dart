import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
// Import halaman tujuan
import 'pemasukan_screen.dart';
import 'tambahpengeluaran_screen.dart';
import 'home_screen.dart'; // Import HomeScreen
import 'editpengeluaran_screen.dart'; // Pastikan sudah mengimpor EditPengeluaranScreen
import '../models/transaction_model.dart';
import '../db/database_helper.dart';

// -------------------------------------------------------------------
// --- Halaman Pengeluaran (STATEFUL) ---
// -------------------------------------------------------------------

class PengeluaranScreen extends StatefulWidget {
  const PengeluaranScreen({super.key});

  @override
  State<PengeluaranScreen> createState() => _PengeluaranScreenState();
}

class _PengeluaranScreenState extends State<PengeluaranScreen> {
  List<Transaction> _expenseTransactions = [];
  bool _isLoading = true;
  double _totalExpense = 0.0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// Fungsi untuk memuat data Pengeluaran dari database
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final allTransactions = await DatabaseHelper.instance.readAllTransactions();

      // Filter hanya Pengeluaran, dan urutkan berdasarkan tanggal terbaru
      final expenses = allTransactions
          .where((t) => t.type == 'Pengeluaran')
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date)); // Sortir dari terbaru ke terlama

      // Hitung total pengeluaran
      double total = expenses.fold(0.0, (sum, item) => sum + item.amount);

      setState(() {
        _expenseTransactions = expenses;
        _totalExpense = total;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading expense data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Fungsi untuk memformat double menjadi string mata uang
  String _formatCurrency(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: '',
      decimalDigits: 0,
    );
    return formatter.format(amount).trim();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Header: Logo + Nama Aplikasi + Tab Bar Pengeluaran
          _buildHeader(context),

          // Konten Utama Pengeluaran
          Expanded(
            child: _isLoading
                ? const Center(child: Padding(
              padding: EdgeInsets.only(top: 50.0),
              child: CircularProgressIndicator(color: Color(0xFF6A99E8)),
            ))
                : _PengeluaranContent(
              title: 'Total Pengeluaran',
              totalAmount: _formatCurrency(_totalExpense),
              transactions: _expenseTransactions,
              buttonLabel: 'Tambah Pengeluaran',
              buttonColor: Colors.red.shade400,
              onAddTap: () async {
                // Navigasi ke TambahPengeluaranScreen dan tunggu hasilnya
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TambahPengeluaranScreen()),
                );
                // Muat ulang data jika ada sinyal 'true' dari halaman Tambah
                if (result == true) {
                  _loadData();
                }
              },
              onDelete: _loadData, // Callback untuk refresh setelah hapus
            ),
          ),
        ],
      ),
    );
  }

  /// Membangun Header: Logo + Nama Aplikasi + Tab Bar yang menyorot Pengeluaran
  Widget _buildHeader(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      color: const Color(0xFF6A99E8), // Warna latar biru header
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 10, left: 20, right: 20, bottom: 10),
              child: Row(
                children: [
                  // --- Bagian Kiri: Logo dan Judul ---
                  // Menggunakan placeholder jika assets/images/logojagauangku2.png tidak tersedia
                  Image.asset(
                    'assets/images/logojagauangku2.png',
                    width: screenWidth * 0.50,
                    height: 50, // Tetapkan tinggi yang wajar
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Text("JagaUangku", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold));
                    },
                  ),

                  // --- Spacer ---
                  const Spacer(),

                  // --- Tombol Kembali ke Home ---
                  InkWell(
                    onTap: () {
                      // Navigasi kembali ke HomeScreen
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (context) => const HomeScreen()),
                            (Route<dynamic> route) => false,
                      );
                    },
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),

            // Tab Header (Pemasukan Pasif & Pengeluaran Aktif)
            Row(
              children: [
                // Pemasukan (Pasif) - Navigasi
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: InkWell(
                      onTap: () {
                        // Navigasi ke PemasukanScreen
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const PemasukanScreen()),
                        );
                      },
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.archive_outlined, color: Colors.white70),
                          Text("Pemasukan", style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                  ),
                ),
                // Pengeluaran (Aktif)
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.white, width: 4), // Garis aktif
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shopping_bag_outlined, color: Colors.white),
                        Text("Pengeluaran", style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


// -------------------------------------------------------------------
// --- Komponen Konten Pengeluaran ---
// -------------------------------------------------------------------

/// Widget untuk Konten Utama Pengeluaran
class _PengeluaranContent extends StatelessWidget {
  final String title;
  final String totalAmount;
  final List<Transaction> transactions;
  final String buttonLabel;
  final Color buttonColor;
  final VoidCallback onAddTap;
  final VoidCallback onDelete; // Properti baru untuk refresh setelah hapus

  const _PengeluaranContent({
    required this.title,
    required this.totalAmount,
    required this.transactions,
    required this.buttonLabel,
    required this.buttonColor,
    required this.onAddTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        CustomScrollView(
          slivers: [
            // Ringkasan Total
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(left: 20, top: 20, right: 20, bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 16, color: Colors.black54),
                    ),
                    Text(
                      "RP $totalAmount",
                      style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                    const Divider(height: 30),
                  ],
                ),
              ),
            ),

            // Daftar Transaksi
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final transaction = transactions[index];
                    return _HistoryListItem(
                      transaction: transaction,
                      onDeleteSuccess: onDelete, // Teruskan callback refresh
                    );
                  },
                  childCount: transactions.length,
                ),
              ),
            ),

            // Teks jika riwayat kosong
            if (transactions.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text(
                    "Belum ada data Pengeluaran.",
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ),
              ),

            // Spacer agar daftar tidak tertutup tombol 'Tambah'
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),

        // Floating Button
        Padding(
          padding: const EdgeInsets.only(bottom: 30),
          child: ElevatedButton.icon(
            onPressed: onAddTap,
            icon: const Icon(Icons.add, color: Colors.white),
            label: Text(
              buttonLabel,
              style: const TextStyle(fontSize: 18, color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: buttonColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              elevation: 5,
            ),
          ),
        ),
      ],
    );
  }
}

// -------------------------------------------------------------------
// --- KOMPONEN HISTORY LIST ITEM ---
// -------------------------------------------------------------------

/// Widget Item Transaksi Riwayat
class _HistoryListItem extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback? onDeleteSuccess; // Callback untuk refresh data

  const _HistoryListItem({
    required this.transaction,
    this.onDeleteSuccess,
  });

  // Fungsi helper untuk memformat DateTime
  String _formatDate(DateTime date) {
    return "${date.day} ${['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'][date.month - 1]} ${date.year}";
  }

  // Fungsi untuk menampilkan dialog konfirmasi penghapusan
  void _showDeleteConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: const Text(
            "Apakah Anda yakin ingin menghapus data ?",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18),
          ),
          contentPadding: const EdgeInsets.only(top: 40, bottom: 20, left: 20, right: 20),
          actionsAlignment: MainAxisAlignment.center,

          actions: [
            // Tombol Batalkan
            Padding(
              padding: const EdgeInsets.only(bottom: 20.0),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade300,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
                ),
                child: const Text("Batalkan", style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),

            // Tombol Hapus (Menghapus dari DB)
            Padding(
              padding: const EdgeInsets.only(bottom: 20.0),
              child: ElevatedButton(
                onPressed: () async {
                  // Lakukan penghapusan dari database
                  if (transaction.id != null) {
                    await DatabaseHelper.instance.delete(transaction.id!);

                    Navigator.of(context).pop(); // Tutup dialog

                    // Panggil callback untuk memberitahu state induk agar refresh data
                    if (onDeleteSuccess != null) {
                      onDeleteSuccess!();
                    }

                    // Opsional: Tampilkan SnackBar untuk konfirmasi
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Data '${transaction.title}' berhasil dihapus.")),
                    );
                  } else {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Error: ID Transaksi tidak ditemukan.")),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6A99E8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 12),
                ),
                child: const Text("Hapus", style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Detail Transaksi
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    transaction.type,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    "Tanggal : ${_formatDate(transaction.date)}",
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            // Jumlah Transaksi dan Aksi
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  transaction.amountString,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: transaction.amountColor,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    // --- FUNGSI EDIT (SUDAH DIPERBAIKI) ---
                    InkWell(
                      onTap: () async {
                        // NAVIGASI DENGAN MENGIRIMKAN OBJEK TRANSACTION
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => EditPengeluaranScreen(transaction: transaction)), // PERBAIKAN DI SINI
                        );
                        // Refresh data setelah edit
                        if (result == true && onDeleteSuccess != null) {
                          onDeleteSuccess!();
                        }
                      },
                      child: const Icon(Icons.edit, size: 20, color: Colors.black54), // Ganti ikon
                    ),
                    const SizedBox(width: 10),
                    InkWell(
                      // PANGGIL FUNGSI DIALOG
                      onTap: () {
                        _showDeleteConfirmationDialog(context);
                      },
                      child: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}