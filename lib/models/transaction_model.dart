// transaction_model.dart

import 'package:flutter/material.dart';
// Import DatabaseHelper untuk mengakses nama kolom statis
import '../db/database_helper.dart';

// Definisi ulang Kelas Transaction
class Transaction {
  final int? id; // ID harus nullable karena dibuat oleh database
  final String title;
  final String type;
  final DateTime date; // Disimpan sebagai INTEGER (timestamp) di SQLite
  final double amount; // Disimpan sebagai REAL di SQLite

  Transaction({
    this.id,
    required this.title,
    required this.type,
    required this.date,
    required this.amount,
  });

  // Metode untuk mendapatkan warna yang benar (Getter)
  Color get amountColor => type == 'Pemasukan' ? Colors.green : Colors.red;

  // Metode untuk mendapatkan jumlah dalam format string (Getter)
  String get amountString {
    final sign = type == 'Pemasukan' ? '+' : '-';
    // Menggunakan amount.toStringAsFixed(0) untuk menghindari desimal jika angka bulat
    return '$sign Rp. ${amount.toStringAsFixed(0)}';
  }

  // --- Metode Konversi untuk SQLite ---

  // Konversi dari JSON Map ke Objek Transaction
  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
    id: json[DatabaseHelper.columnId] as int,
    title: json[DatabaseHelper.columnTitle] as String,
    type: json[DatabaseHelper.columnType] as String,
    // Konversi INTEGER timestamp ke DateTime
    date: DateTime.fromMillisecondsSinceEpoch(json[DatabaseHelper.columnDate] as int),
    amount: json[DatabaseHelper.columnAmount] as double,
  );

  // Konversi dari Objek Transaction ke JSON Map
  Map<String, dynamic> toJson() => {
    DatabaseHelper.columnTitle: title,
    DatabaseHelper.columnType: type,
    // Konversi DateTime ke INTEGER timestamp
    DatabaseHelper.columnDate: date.millisecondsSinceEpoch,
    DatabaseHelper.columnAmount: amount,
  };

  // Metode copy untuk memfasilitasi pembuatan objek baru dengan ID (Opsional tapi berguna)
  Transaction copy({
    int? id,
    String? title,
    String? type,
    DateTime? date,
    double? amount,
  }) =>
      Transaction(
        id: id ?? this.id,
        title: title ?? this.title,
        type: type ?? this.type,
        date: date ?? this.date,
        amount: amount ?? this.amount,
      );
}