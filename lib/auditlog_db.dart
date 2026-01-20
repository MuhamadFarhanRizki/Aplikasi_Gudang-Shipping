import 'package:hive_flutter/hive_flutter.dart';

class AuditLogDB {
  static const String boxName = "auditBox";
  static late Box _box;

  /// Panggil sekali di main() sebelum runApp()
  static Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox(boxName);
  }

  /// Tambah log baru
  static Future<void> addLog({
    required String activity,
    required String detail,
  }) async {
    final log = {
      "timestamp": DateTime.now().toIso8601String(),
      "activity": activity,
      "detail": detail,
    };
    await _box.add(log);
  }

  /// Ambil semua log, terbaru di atas
  static List<Map<String, dynamic>> getAll() {
    final logs = _box.values.cast<Map>().toList();
    return logs.reversed.map((e) => Map<String, dynamic>.from(e)).toList();
  }
}
