// File: lib/services/storage_service.dart

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/mobil.dart';
import '../models/transaksi.dart';

class StorageService {
  // Menggunakan pattern Singleton agar hanya ada satu instance service
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  static const mobilKey = 'mobil_list';
  static const transaksiKey = 'transaksi_list';

  Future<List<Mobil>> getMobil() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(mobilKey);
    // Jika data null, cek jika perlu inisialisasi data awal (opsional)
    if (data == null) {
      // return _getInitialMobilList(); // Jika ingin ada data awal
      return [];
    }
    return (jsonDecode(data) as List).map((e) => Mobil.fromJson(e)).toList();
  }

  Future<void> saveMobil(List<Mobil> list) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(mobilKey, jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  Future<List<Transaksi>> getTransaksi() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(transaksiKey);
    if (data == null) return [];
    return (jsonDecode(data) as List)
        .map((e) => Transaksi.fromJson(e))
        .toList();
  }

  Future<void> saveTransaksi(List<Transaksi> list) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(
      transaksiKey,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }
}
