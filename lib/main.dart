// File: lib/main.dart

import 'package:flutter/material.dart';
import 'pages/home_page.dart';

void main() {
  // PENTING: Memastikan Flutter siap sebelum memanggil SharedPreferences
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Rental Mobil',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor:
            Colors.grey.shade50, // Latar belakang lebih cerah
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white, // Warna teks putih
          elevation: 4,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
      ),
      home: const HomePage(),
    );
  }
}
