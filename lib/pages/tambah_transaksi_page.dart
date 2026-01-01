// File: lib/pages/tambah_transaksi_page.dart

import 'package:flutter/material.dart';
import '../models/mobil.dart';
import '../models/transaksi.dart';
import '../services/storage_service.dart';

class TambahTransaksiPage extends StatefulWidget {
  final Transaksi? transaksiToEdit;
  final int? index;
  const TambahTransaksiPage({super.key, this.transaksiToEdit, this.index});

  @override
  State<TambahTransaksiPage> createState() => _TambahTransaksiPageState();
}

class _TambahTransaksiPageState extends State<TambahTransaksiPage> {
  final _formKey = GlobalKey<FormState>();
  final nama = TextEditingController();
  final hari = TextEditingController();
  final storage = StorageService();

  Mobil? selectedMobil;
  List<Mobil> mobilTersedia = [];
  bool isEditing = false;
  String? originalMobilId;

  @override
  void initState() {
    super.initState();
    isEditing = widget.transaksiToEdit != null;
    loadMobil();

    if (isEditing) {
      final t = widget.transaksiToEdit!;
      nama.text = t.namaPenyewa;
      hari.text = t.lamaHari.toString();
      originalMobilId = t.mobilId;
      hari.addListener(updateTotalDisplay);
    } else {
      hari.addListener(updateTotalDisplay);
    }
  }

  @override
  void dispose() {
    hari.removeListener(updateTotalDisplay);
    nama.dispose();
    hari.dispose();
    super.dispose();
  }

  void updateTotalDisplay() {
    setState(() {});
  }

  void loadMobil() async {
    final list = await storage.getMobil();

    mobilTersedia = list.where((m) => m.tersedia).toList();

    if (isEditing) {
      try {
        final mobilSedangDisewa = list.firstWhere(
          (m) => m.id == originalMobilId,
        );
        if (!mobilTersedia.any((m) => m.id == mobilSedangDisewa.id)) {
          mobilTersedia.add(mobilSedangDisewa);
        }
        selectedMobil = mobilSedangDisewa;
      } catch (_) {}
    }

    if (mounted) setState(() {});
  }

  void simpan() async {
    if (!_formKey.currentState!.validate() || selectedMobil == null) return;

    final lama = int.parse(hari.text);
    final total = lama * selectedMobil!.hargaPerHari;

    final transaksi = Transaksi(
      id: isEditing
          ? widget.transaksiToEdit!.id
          : DateTime.now().millisecondsSinceEpoch.toString(),
      namaPenyewa: nama.text,
      mobilId: selectedMobil!.id,
      mobilNama: selectedMobil!.nama,
      lamaHari: lama,
      totalBiaya: total,
      selesai: isEditing ? widget.transaksiToEdit!.selesai : false,
    );

    final transaksiList = await storage.getTransaksi();
    final mobilList = await storage.getMobil();

    if (isEditing) {
      transaksiList[widget.index!] = transaksi;

      if (!transaksi.selesai && originalMobilId != selectedMobil!.id) {
        // Mobil Lama: jadikan tersedia
        final oldMobilIndex = mobilList.indexWhere(
          (m) => m.id == originalMobilId,
        );
        if (oldMobilIndex != -1) {
          mobilList[oldMobilIndex].tersedia = true;
        }

        // Mobil Baru: jadikan tidak tersedia
        final newMobilIndex = mobilList.indexWhere(
          (m) => m.id == selectedMobil!.id,
        );
        if (newMobilIndex != -1) {
          mobilList[newMobilIndex].tersedia = false;
        }
      }
    } else {
      transaksiList.add(transaksi);

      // Mobil Baru: jadikan tidak tersedia
      final mobilIndex = mobilList.indexWhere((m) => m.id == selectedMobil!.id);
      if (mobilIndex != -1) {
        mobilList[mobilIndex].tersedia = false;
      }
    }

    await storage.saveTransaksi(transaksiList);
    await storage.saveMobil(mobilList);

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    int totalBiaya = 0;
    try {
      if (selectedMobil != null && hari.text.isNotEmpty) {
        totalBiaya = int.parse(hari.text) * selectedMobil!.hargaPerHari;
      }
    } catch (_) {
      totalBiaya = 0;
    }

    return Scaffold(
      appBar: AppBar(
        // Tombol kembali otomatis muncul
        title: Text(isEditing ? 'Edit Transaksi' : 'Tambah Transaksi'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: nama,
                decoration: InputDecoration(
                  labelText: 'Nama Penyewa',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama penyewa tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: hari,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Lama Hari Sewa',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.calendar_month),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Lama hari tidak boleh kosong';
                  }
                  if (int.tryParse(value) == null || int.parse(value) <= 0) {
                    return 'Masukkan jumlah hari yang valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<Mobil>(
                decoration: InputDecoration(
                  labelText: 'Pilih Mobil',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.directions_car),
                ),
                hint: const Text('Pilih Mobil'),
                value: selectedMobil,
                items: mobilTersedia
                    .map(
                      (m) => DropdownMenuItem(
                        value: m,
                        child: Text('${m.nama} (Rp ${m.hargaPerHari}/hari)'),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedMobil = value;
                    updateTotalDisplay();
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Mobil harus dipilih';
                  }
                  return null;
                },
              ),
              if (selectedMobil != null && totalBiaya > 0) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.lightBlue.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.blue.shade100),
                  ),
                  child: Text(
                    'Total Biaya: Rp $totalBiaya',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: simpan,
                icon: Icon(isEditing ? Icons.save : Icons.add_shopping_cart),
                label: Text(isEditing ? 'Simpan Perubahan' : 'Buat Transaksi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
