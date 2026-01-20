import 'package:hive_flutter/hive_flutter.dart';

class Barang {
  String nama;
  String kode;
  String kategori;
  String lokasi; // RM / FG
  String unit;
  int stokAman;
  String masaBasi; // dipakai juga sebagai tujuan sementara di mutasi
  String? gudangId; // untuk filter gudang
  String? keperluan; // ⚡ tambahkan ini untuk simpan keperluan

  Barang({
    required this.nama,
    required this.kode,
    required this.kategori,
    required this.lokasi,
    required this.unit,
    required this.stokAman,
    required this.masaBasi,
    this.gudangId,
    this.keperluan, // optional
  });

  Map<String, dynamic> toMap() => {
        "nama": nama,
        "kode": kode,
        "kategori": kategori,
        "lokasi": lokasi,
        "unit": unit,
        "stokAman": stokAman,
        "masaBasi": masaBasi,
        "gudangId": gudangId,
        "keperluan": keperluan, // simpan ke map
      };

  factory Barang.fromMap(Map data) => Barang(
        nama: data["nama"],
        kode: data["kode"],
        kategori: data["kategori"],
        lokasi: data["lokasi"],
        unit: data["unit"],
        stokAman: data["stokAman"],
        masaBasi: data["masaBasi"],
        gudangId: data["gudangId"],
        keperluan: data["keperluan"], // ambil dari map
      );
}

class BarangDB {
  static late Box box;

  static Future<void> init() async {
    box = await Hive.openBox("barangBox");
  }

  static List<Barang> getAll() => box.values
      .map((e) => Barang.fromMap(Map<String, dynamic>.from(e)))
      .toList();

  static List<Barang> getByGudang(String gudangId) => box.values
      .map((e) => Barang.fromMap(Map<String, dynamic>.from(e)))
      .where((b) => b.gudangId == gudangId)
      .toList();

  static Future<void> add(Barang b) async => await box.add(b.toMap());

  static Future<void> update(int index, Barang b) async =>
      await box.putAt(index, b.toMap());

  static Future<void> delete(int index) async => await box.deleteAt(index);
}
