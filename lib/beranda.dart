// beranda.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Halaman_Utama extends StatefulWidget {
  const Halaman_Utama({super.key});

  @override
  State<Halaman_Utama> createState() => _Halaman_UtamaState();
}

class _Halaman_UtamaState extends State<Halaman_Utama> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _npm = TextEditingController();
  final _alamat = TextEditingController();
  final _email = TextEditingController();
  final _noHp = TextEditingController();

  String? _kelas;
  String? _prodi;
  String _jk = 'Pria';

  List<Map<String, dynamic>> _data = [];
  int? _editIndex;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('mahasiswa') ?? [];
    setState(() {
      _data = list.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
    });
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _data.map((e) => jsonEncode(e)).toList();
    prefs.setStringList('mahasiswa', list);
  }

  void _simpan() {
    if (_nama.text.isEmpty || _npm.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama dan NPM wajib diisi!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final data = {
      'nama': _nama.text.trim(),
      'npm': _npm.text.trim(),
      'alamat': _alamat.text.trim(),
      'email': _email.text.trim().isEmpty ? '-' : _email.text.trim(),
      'noHp': _noHp.text.trim().isEmpty ? '-' : _noHp.text.trim(),
      'kelas': _kelas ?? '-',
      'prodi': _prodi ?? '-',
      'jk': _jk,
      'createdAt': DateTime.now().toIso8601String(),
    };

    if (_editIndex == null) {
      _data.insert(0, data);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data berhasil ditambahkan'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      _data[_editIndex!] = data
        ..['updatedAt'] = DateTime.now().toIso8601String();
      _editIndex = null;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data berhasil diperbarui'),
          backgroundColor: Colors.green,
        ),
      );
    }

    _saveData();
    _clearForm();
    setState(() {});
  }

  void _clearForm() {
    _nama.clear();
    _npm.clear();
    _alamat.clear();
    _email.clear();
    _noHp.clear();
    _kelas = null;
    _prodi = null;
    _jk = 'Pria';
    _editIndex = null;
  }

  void _edit(int index) {
    final d = _data[index];
    _nama.text = d['nama'];
    _npm.text = d['npm'];
    _alamat.text = d['alamat'];
    _email.text = d['email'] == '-' ? '' : d['email'];
    _noHp.text = d['noHp'] == '-' ? '' : d['noHp'];
    _kelas = d['kelas'] == '-' ? null : d['kelas'];
    _prodi = d['prodi'] == '-' ? null : d['prodi'];
    _jk = d['jk'];
    _editIndex = index;
    setState(() {});
  }

  void _hapus(int index) async {
    _data.removeAt(index);
    await _saveData();
    setState(() {});
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Data dihapus')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Mahasiswa'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // FORM
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _nama,
                      decoration: const InputDecoration(
                        labelText: 'Nama Lengkap',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _npm,
                      decoration: const InputDecoration(labelText: 'NPM'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _alamat,
                      decoration: const InputDecoration(
                        labelText: 'Alamat (opsional)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _email,
                      decoration: const InputDecoration(
                        labelText: 'Email (opsional)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _noHp,
                      decoration: const InputDecoration(
                        labelText: 'No. HP (opsional)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _kelas,
                      hint: const Text('Pilih Kelas'),
                      items: ['A', 'B', 'C', 'D', 'E']
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _kelas = v),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _prodi,
                      hint: const Text('Pilih Prodi'),
                      items:
                          [
                                'Informatika',
                                'Mesin',
                                'Sipil',
                                'Arsitektur',
                                'Elektro',
                                'Akuntansi',
                              ]
                              .map(
                                (e) =>
                                    DropdownMenuItem(value: e, child: Text(e)),
                              )
                              .toList(),
                      onChanged: (v) => setState(() => _prodi = v),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Jenis Kelamin: '),
                        Radio<String>(
                          value: 'Pria',
                          groupValue: _jk,
                          onChanged: (v) => setState(() => _jk = v!),
                        ),
                        const Text('Pria'),
                        Radio<String>(
                          value: 'Perempuan',
                          groupValue: _jk,
                          onChanged: (v) => setState(() => _jk = v!),
                        ),
                        const Text('Perempuan'),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: _simpan,
                        child: Text(
                          _editIndex == null ? 'TAMBAH DATA' : 'UPDATE DATA',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    if (_editIndex != null)
                      TextButton(
                        onPressed: () {
                          _clearForm();
                          setState(() {});
                        },
                        child: const Text('Batal Edit'),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
            const Text(
              'Daftar Mahasiswa',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            // LIST
            Expanded(
              child: _data.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada data',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _data.length,
                      itemBuilder: (ctx, i) {
                        final m = _data[i];
                        return Card(
                          color: Colors.red[50],
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.red,
                              child: Text(
                                m['kelas'] ?? '',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                            title: Text(
                              m['nama'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text('${m['npm']} • ${m['prodi']}'),
                            trailing: const Icon(Icons.more_vert),
                            onTap: () => showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: Text(m['nama']),
                                content: Text(
                                  'NPM: ${m['npm']}\nProdi: ${m['prodi']}\nKelas: ${m['kelas']}\nJK: ${m['jk']}',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Tutup'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      _edit(i);
                                    },
                                    child: const Text('Edit'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      _hapus(i);
                                    },
                                    child: const Text(
                                      'Hapus',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
