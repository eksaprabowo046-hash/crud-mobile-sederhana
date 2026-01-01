// File: lib/pages/home_page.dart

import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import 'mobil_page.dart';
import 'transaksi_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int index = 0;
  int totalMobil = 0;
  int totalTransaksi = 0;
  final storage = StorageService();

  @override
  void initState() {
    super.initState();
    loadCounts();
  }

  void loadCounts() async {
    final mobilList = await storage.getMobil();
    final transaksiList = await storage.getTransaksi();
    if (mounted) {
      setState(() {
        totalMobil = mobilList.length;
        totalTransaksi = transaksiList.length;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // MobilPage dan TransaksiPage menerima callback loadCounts
    final pages = [
      dashboard(),
      MobilPage(onUpdate: loadCounts),
      TransaksiPage(onUpdate: loadCounts),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Rental Mobil')),
      body: pages[index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        onTap: (i) {
          setState(() => index = i);
          if (i == 0) {
            loadCounts(); // Muat ulang saat kembali ke Beranda
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_car),
            label: 'Mobil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Transaksi',
          ),
        ],
      ),
    );
  }

  Widget dashboard() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Selamat Datang 👋',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Kelola daftar mobil dan transaksi rental Anda.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 30),
          Row(
            children: [
              dashboardCard(
                Icons.directions_car,
                'Total Mobil',
                Colors.blue,
                totalMobil,
                () => setState(() => index = 1),
              ),
              const SizedBox(width: 12),
              dashboardCard(
                Icons.receipt_long,
                'Total Transaksi',
                Colors.green,
                totalTransaksi,
                () => setState(() => index = 2),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget dashboardCard(
    IconData icon,
    String title,
    Color color,
    int count,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(color: color.withOpacity(0.3), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: color.withOpacity(0.1),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(height: 15),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
