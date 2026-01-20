import 'package:hive_flutter/hive_flutter.dart';

class Pengiriman {
  String penerima;
  String alamat;
  int jumlah;
  String metodeKirim; // Darat, Udara, Laut
  String status; // Terkirim, Di Tunda, Diterima, Dibatalkan
  String? imagePath; // path foto

  Pengiriman({
    required this.penerima,
    required this.alamat,
    required this.jumlah,
    required this.metodeKirim,
    required this.status,
    this.imagePath,
  });

  // SIMPAN KE HIVE
  Map<String, dynamic> toMap() => {
        "penerima": penerima,
        "alamat": alamat,
        "jumlah": jumlah,
        "metodeKirim": metodeKirim,
        "status": status,
        "imagePath": imagePath ?? "", // ⚡ wajib masuk map
      };

  // AMBIL DARI HIVE
  factory Pengiriman.fromMap(Map data) => Pengiriman(
        penerima: data["penerima"] ?? "",
        alamat: data["alamat"] ?? "",
        jumlah: data["jumlah"] ?? 0,
        metodeKirim: data["metodeKirim"] ?? "",
        status: data["status"] ?? "",
        imagePath: data["imagePath"] ?? "", // ⚡ wajib dibaca
      );
}

class PengirimanDB {
  static late Box box;
  static late Box notifBox; // ⚡ Box untuk notifikasi

  static Future<void> init() async {
    box = await Hive.openBox("pengirimanBox");
    notifBox = await Hive.openBox("notifBox"); // ⚡ buka kotak notif
  }

  static List<Pengiriman> getAll() => box.values
      .map((e) => Pengiriman.fromMap(Map<String, dynamic>.from(e)))
      .toList();

  static Future<void> add(Pengiriman p) async {
    await box.add(p.toMap());
    saveNotif("Tambah pengiriman untuk ${p.penerima}."); // ⚡ notifikasi
  }

  static Future<void> update(int index, Pengiriman p) async {
    await box.putAt(index, p.toMap());
    saveNotif("Status pengiriman ${p.penerima} telah ${p.status}."); // ⚡ notif
  }

  static Future<void> delete(int index) async {
    var old = Pengiriman.fromMap(Map<String, dynamic>.from(box.getAt(index)));
    await box.deleteAt(index);
    saveNotif("Pengiriman ke ${old.penerima} dihapus."); // ⚡ notif
  }

  // ⚡ Simpan notifikasi terakhir
  static void saveNotif(String text) {
    notifBox.put("last", text);
  }

  // ⚡ Ambil notif
  static String? getNotif() => notifBox.get("last");

  // ⚡ Hapus notif
  static void clearNotif() => notifBox.delete("last");
}
