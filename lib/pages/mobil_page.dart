// File: lib/pages/mobil_page.dart

import 'package:flutter/material.dart';
import '../models/mobil.dart';
import '../services/storage_service.dart';
import 'tambah_mobil_page.dart';

class MobilPage extends StatefulWidget {
  final VoidCallback onUpdate;
  const MobilPage({super.key, required this.onUpdate});

  @override
  State<MobilPage> createState() => _MobilPageState();
}

class _MobilPageState extends State<MobilPage> {
  final StorageService storage = StorageService();
  List<Mobil> mobilList = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  void load() async {
    mobilList = await storage.getMobil();
    if (mounted) {
      setState(() {});
      widget.onUpdate(); // Memastikan dashboard terupdate
    }
  }

  void hapus(int i) async {
    if (!mobilList[i].tersedia) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mobil tidak dapat dihapus karena sedang disewa.'),
          ),
        );
      }
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text('Yakin ingin menghapus mobil ${mobilList[i].nama}?'),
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
      mobilList.removeAt(i);
      await storage.saveMobil(mobilList);
      if (mounted) {
        setState(() {});
        widget.onUpdate();
      }
    }
  }

  void navigateToTambahEditPage({Mobil? mobil, int? index}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TambahMobilPage(mobilToEdit: mobil, index: index),
      ),
    );
    load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => navigateToTambahEditPage(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Mobil'),
      ),
      body: mobilList.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.directions_car_outlined,
                    size: 50,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Belum ada mobil terdaftar',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 80, top: 8),
              itemCount: mobilList.length,
              itemBuilder: (_, i) {
                final m = mobilList[i];
                // Navigasi ke edit saat di-tap (hanya jika tersedia)
                return InkWell(
                  onTap: m.tersedia
                      ? () => navigateToTambahEditPage(mobil: m, index: i)
                      : null,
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
                        color: m.tersedia
                            ? Colors.blue.shade100
                            : Colors.red.shade100,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: m.tersedia
                              ? Colors.blue.shade600
                              : Colors.red.shade600,
                          radius: 24,
                          child: const Icon(
                            Icons.directions_car,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.nama,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: Colors.black87,
                                ),
                              ),
                              Text(
                                'Rp ${m.hargaPerHari} / hari',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Chip(
                                label: Text(
                                  m.tersedia ? 'Tersedia' : 'Sedang Disewa',
                                  style: TextStyle(
                                    color: m.tersedia
                                        ? Colors.green.shade800
                                        : Colors.red.shade800,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                backgroundColor: m.tersedia
                                    ? Colors.green.shade100
                                    : Colors.red.shade100,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: m.tersedia ? () => hapus(i) : null,
                          icon: Icon(
                            Icons.delete,
                            color: m.tersedia ? Colors.red : Colors.grey,
                          ),
                          tooltip: m.tersedia
                              ? 'Hapus Mobil'
                              : 'Tidak dapat dihapus saat disewa',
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
