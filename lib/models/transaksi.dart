// File: lib/models/transaksi.dart

class Transaksi {
  String id;
  String namaPenyewa;
  String mobilId;
  String mobilNama;
  int lamaHari;
  int totalBiaya;
  bool selesai;

  Transaksi({
    required this.id,
    required this.namaPenyewa,
    required this.mobilId,
    required this.mobilNama,
    required this.lamaHari,
    required this.totalBiaya,
    this.selesai = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'namaPenyewa': namaPenyewa,
    'mobilId': mobilId,
    'mobilNama': mobilNama,
    'lamaHari': lamaHari,
    'totalBiaya': totalBiaya,
    'selesai': selesai,
  };

  factory Transaksi.fromJson(Map<String, dynamic> json) => Transaksi(
    id: json['id'],
    namaPenyewa: json['namaPenyewa'],
    mobilId: json['mobilId'],
    mobilNama: json['mobilNama'],
    lamaHari: json['lamaHari'],
    totalBiaya: json['totalBiaya'],
    selesai: json['selesai'],
  );
}
