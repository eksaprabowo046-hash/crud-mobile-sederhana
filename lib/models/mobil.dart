// File: lib/models/mobil.dart

class Mobil {
  String id;
  String nama;
  int hargaPerHari;
  bool tersedia;

  Mobil({
    required this.id,
    required this.nama,
    required this.hargaPerHari,
    this.tersedia = true,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'nama': nama,
    'hargaPerHari': hargaPerHari,
    'tersedia': tersedia,
  };

  factory Mobil.fromJson(Map<String, dynamic> json) => Mobil(
    id: json['id'],
    nama: json['nama'],
    hargaPerHari: json['hargaPerHari'],
    tersedia: json['tersedia'],
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Mobil && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
