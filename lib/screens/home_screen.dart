import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'pemasukan_screen.dart'; // Navigasi ke PemasukanScreen
import '../db/database_helper.dart';
import '../models/transaction_model.dart';

/// Halaman Utama Aplikasi (STATEFUL)
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Transaction> _transactions = [];
  bool _isLoading = true;
  double _totalBalance = 0.0;
  double _totalIncome = 0.0;
  double _totalExpense = 0.0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// Fungsi untuk memuat data dari SQLite, menghitung total, dan memfilter data terbaru
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final allTransactions = await DatabaseHelper.instance.readAllTransactions();

      double balance = 0.0;
      double income = 0.0;
      double expense = 0.0;

      for (var transaction in allTransactions) {
        if (transaction.type == 'Pemasukan') {
          balance += transaction.amount;
          income += transaction.amount;
        } else if (transaction.type == 'Pengeluaran') {
          balance -= transaction.amount;
          expense += transaction.amount;
        }
      }

      // Ambil 10 transaksi terbaru (sudah diurutkan berdasarkan tanggal di database helper)
      final recentTransactions = allTransactions.take(10).toList();

      setState(() {
        _transactions = recentTransactions;
        _totalBalance = balance;
        _totalIncome = income;
        _totalExpense = expense;
        _isLoading = false;
      });

      // Jika database kosong, masukkan data awal dan muat ulang
      if (allTransactions.isEmpty) {
        await _insertInitialData();
        _loadData(); // Muat ulang data setelah data awal dimasukkan
      }

    } catch (e) {
      print('Error loading data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Fungsi helper untuk memasukkan data dummy jika DB kosong
  Future<void> _insertInitialData() async {
    final dummyIncome = Transaction(
      title: "Gaji Bulanan",
      type: "Pemasukan",
      date: DateTime.now().subtract(const Duration(days: 5)),
      amount: 5000000.0,
    );
    final dummyExpense = Transaction(
      title: "Beli Kopi",
      type: "Pengeluaran",
      date: DateTime.now(),
      amount: 25000.0,
    );
    await DatabaseHelper.instance.create(dummyIncome);
    await DatabaseHelper.instance.create(dummyExpense);
  }

  /// Fungsi untuk memformat double menjadi string mata uang
  String _formatCurrency(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: '', // Hilangkan simbol default 'Rp'
      decimalDigits: 0,
    );
    return formatter.format(amount).trim(); // Menghilangkan spasi di awal
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          CustomScrollView(
            slivers: [
              // 1. AppBar/Header
              const SliverToBoxAdapter(child: _AppHeader()),

              // 2. Summary Card (menggunakan data dinamis)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                sliver: SliverToBoxAdapter(
                  child: _SummaryCard(
                    totalKeuangan: _formatCurrency(_totalBalance),
                    totalPemasukan: _formatCurrency(_totalIncome),
                    totalPengeluaran: _formatCurrency(_totalExpense),
                  ),
                ),
              ),

              // 3. Transaction History List (List Terbaru)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: _isLoading
                    ? const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 50.0),
                      child: CircularProgressIndicator(color: Color(0xFF6A99E8)),
                    ),
                  ),
                )
                    : SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      final transaction = _transactions[index];
                      return _TransactionListItem(
                        transaction: transaction,
                      );
                    },
                    childCount: _transactions.length,
                  ),
                ),
              ),

              // Spacer agar daftar tidak tertutup tombol 'Tambah Catatan'
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),

          // 4. Floating 'Tambah Catatan' Button (dengan callback refresh)
          _AddNoteButton(
            onAdd: _loadData, // Memanggil _loadData() saat kembali dari PemasukanScreen
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------------
// --- Komponen-komponen Terpisah ---
// -------------------------------------------------------------------

/// Header (Logo saja)
class _AppHeader extends StatelessWidget {
  const _AppHeader();

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Padding(
      padding: const EdgeInsets.only(top: 40, left: 5, right: 20, bottom: 0),
      child: Row(
        children: [
          Image.asset(
            'assets/images/logojagauangku2.png',
            width: screenWidth * 0.5,
            height: null,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}


/// Kartu Ringkasan Keuangan
class _SummaryCard extends StatelessWidget {
  final String totalKeuangan;
  final String totalPemasukan;
  final String totalPengeluaran;

  const _SummaryCard({
    required this.totalKeuangan,
    required this.totalPemasukan,
    required this.totalPengeluaran,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF4C87E2),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Total Keuangan",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "RP $totalKeuangan",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Total Pemasukan
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Total Pemasukan",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "RP $totalPemasukan",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              // Total Pengeluaran
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    "Total Pengeluaran",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "RP $totalPengeluaran",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Item Riwayat Transaksi
class _TransactionListItem extends StatelessWidget {
  final Transaction transaction;

  const _TransactionListItem({required this.transaction});

  // Fungsi helper untuk memformat DateTime ke format yang diinginkan
  String _formatDate(DateTime date) {
    return "${date.day} ${['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'][date.month - 1]} ${date.year}";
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

            // Jumlah Transaksi
            Text(
              // Asumsi transaction.amountString sudah didefinisikan di Transaction Model
              transaction.amountString,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                // Asumsi transaction.amountColor sudah didefinisikan di Transaction Model
                color: transaction.amountColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tombol Tambah Catatan
class _AddNoteButton extends StatelessWidget {
  final VoidCallback onAdd; // Properti baru untuk callback

  const _AddNoteButton({required this.onAdd}); // Konstruktor baru

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 150, bottom: 30),
      child: ElevatedButton.icon(
        onPressed: () async {
          // Navigasi ke PemasukanScreen (tempat memilih Pemasukan/Pengeluaran)
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const PemasukanScreen(),
            ),
          );

          // Panggil callback onAdd (yaitu _loadData) jika kembali
          if (result == true || result == null) {
            onAdd();
          }
        },
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          "Tambah Catatan",
          style: TextStyle(fontSize: 18, color: Colors.white),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6A99E8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
          elevation: 5,
        ),
      ),
    );
  }
}