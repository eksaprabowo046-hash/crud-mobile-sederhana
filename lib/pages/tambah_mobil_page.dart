// File: lib/pages/tambah_mobil_page.dart

import 'package:flutter/material.dart';
import '../models/mobil.dart';
import '../services/storage_service.dart';

class TambahMobilPage extends StatefulWidget {
  final Mobil? mobilToEdit;
  final int? index;
  const TambahMobilPage({super.key, this.mobilToEdit, this.index});

  @override
  State<TambahMobilPage> createState() => _TambahMobilPageState();
}

class _TambahMobilPageState extends State<TambahMobilPage> {
  final _formKey = GlobalKey<FormState>();
  final nama = TextEditingController();
  final harga = TextEditingController();
  final storage = StorageService();
  bool isEditing = false;

  @override
  void initState() {
    super.initState();
    isEditing = widget.mobilToEdit != null;
    if (isEditing) {
      nama.text = widget.mobilToEdit!.nama;
      harga.text = widget.mobilToEdit!.hargaPerHari.toString();
    }
  }

  void simpan() async {
    if (!_formKey.currentState!.validate()) return;

    final list = await storage.getMobil();

    if (isEditing) {
      // Logic Edit
      final updatedMobil = Mobil(
        id: widget.mobilToEdit!.id,
        nama: nama.text,
        hargaPerHari: int.parse(harga.text),
        tersedia: widget.mobilToEdit!.tersedia,
      );
      list[widget.index!] = updatedMobil;
    } else {
      // Logic Tambah
      final newMobil = Mobil(
        id: DateTime.now().millisecondsSinceEpoch.toString(), // ID unik
        nama: nama.text,
        hargaPerHari: int.parse(harga.text),
      );
      list.add(newMobil);
    }

    await storage.saveMobil(list);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Tombol kembali otomatis muncul
        title: Text(isEditing ? 'Edit Mobil' : 'Tambah Mobil'),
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
                  labelText: 'Nama Mobil',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.directions_car),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama mobil tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: harga,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Harga / Hari (Rp)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.attach_money),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Harga tidak boleh kosong';
                  }
                  if (int.tryParse(value) == null || int.parse(value) <= 0) {
                    return 'Masukkan harga yang valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: simpan,
                icon: Icon(isEditing ? Icons.save : Icons.add),
                label: Text(isEditing ? 'Simpan Perubahan' : 'Simpan Mobil'),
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
