import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HiveHelper {
  static const String boxName = "usersBox";

  static Future<void> init() async {
    await Hive.initFlutter();

    var box = await Hive.openBox(boxName);

    // Kalau belum ada data awal: insert dua user
    if (box.isEmpty) {
      await box.add({
        "username": "ahmad123",
        "password": "123456",
        "name": "Ahmad",
        "role": "admin_gudang",
      });
      await box.add({
        "username": "budi456",
        "password": "123456",
        "name": "Budi",
        "role": "kurir",
      });
    }
  }

  static Future<Map<String, dynamic>?> login(String u, String p) async {
    var box = Hive.box(boxName);

    for (var user in box.values) {
      if (user["username"] == u && user["password"] == p) {
        return Map<String, dynamic>.from(user);
      }
    }

    return null;
  }
}
