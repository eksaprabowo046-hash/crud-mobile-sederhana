// File: lib/pages/transaksi_page.dart

import 'package:flutter/material.dart';
import '../models/transaksi.dart';
import '../services/storage_service.dart';
import 'tambah_transaksi_page.dart';

class TransaksiPage extends StatefulWidget {
  final VoidCallback onUpdate;
  const TransaksiPage({super.key, required this.onUpdate});

  @override
  State<TransaksiPage> createState() => _TransaksiPageState();
}

class _TransaksiPageState extends State<TransaksiPage> {
  final storage = StorageService();
  List<Transaksi> transaksiList = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  void load() async {
    transaksiList = await storage.getTransaksi();
    // Urutkan: yang belum selesai di atas
    transaksiList.sort(
      (a, b) => a.selesai == b.selesai
          ? 0
          : a.selesai
          ? 1
          : -1,
    );
    if (mounted) {
      setState(() {});
      widget.onUpdate(); // Memastikan dashboard terupdate
    }
  }

  void selesaikan(int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Pengembalian'),
        content: Text(
          'Selesaikan transaksi sewa mobil ${transaksiList[index].mobilNama} oleh ${transaksiList[index].namaPenyewa}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Selesaikan',
              style: TextStyle(color: Colors.blue),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      transaksiList[index].selesai = true;
      await storage.saveTransaksi(transaksiList);

      final mobilList = await storage.getMobil();
      final mobilIndex = mobilList.indexWhere(
        (m) => m.id == transaksiList[index].mobilId,
      );

      if (mobilIndex != -1) {
        mobilList[mobilIndex].tersedia = true;
        await storage.saveMobil(mobilList);
      }

      load(); // Muat ulang setelah selesai
    }
  }

  void navigateToTambahEditPage({Transaksi? transaksi, int? index}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            TambahTransaksiPage(transaksiToEdit: transaksi, index: index),
      ),
    );
    load();
  }

  void hapusTransaksi(int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Hapus Transaksi'),
        content: Text(
          'Yakin ingin menghapus transaksi ${transaksiList[index].namaPenyewa} ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      transaksiList.removeAt(index);
      await storage.saveTransaksi(transaksiList);
      load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => navigateToTambahEditPage(),
        icon: const Icon(Icons.add),
        label: const Text('Buat Transaksi'),
      ),
      body: transaksiList.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long, size: 50, color: Colors.grey),
                  SizedBox(height: 10),
                  Text(
                    'Belum ada transaksi',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 80, top: 8),
              itemCount: transaksiList.length,
              itemBuilder: (_, i) {
                final t = transaksiList[i];
                return InkWell(
                  // Tap untuk edit (jika belum selesai) atau hapus (jika sudah selesai)
                  onTap: t.selesai
                      ? () => hapusTransaksi(i)
                      : () => navigateToTambahEditPage(transaksi: t, index: i),
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                      border: Border.all(
                        color: t.selesai
                            ? Colors.green.shade100
                            : Colors.orange.shade100,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              t.namaPenyewa,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Colors.black87,
                              ),
                            ),
                            Text(
                              '${t.lamaHari} hari',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Mobil: ${t.mobilNama}',
                          style: const TextStyle(color: Colors.black54),
                        ),
                        const SizedBox(height: 8),
                        Divider(color: Colors.grey.shade200),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total Biaya: Rp ${t.totalBiaya}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                            t.selesai
                                ? Chip(
                                    label: const Text(
                                      'Selesai',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                    ),
                                    backgroundColor: Colors.green.shade100,
                                  )
                                : ElevatedButton(
                                    onPressed: () => selesaikan(i),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.orange,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: const Text('Selesaikan'),
                                  ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
