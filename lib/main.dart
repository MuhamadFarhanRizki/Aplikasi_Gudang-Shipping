import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'splash_screen.dart';
import 'barang_db.dart';
import 'pengiriman_db.dart';
import 'auditlog_db.dart';
import 'hive_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Hive sekali saja
  await Hive.initFlutter();

  // Init semua DB sebelum runApp
  await HiveHelper.init();
  await BarangDB.init(); // buka box "barangBox"
  await PengirimanDB.init(); // buka box "pengirimanBox"
  await AuditLogDB.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Toko Roti Abadi Jaya",
      home: const SplashScreen(),
    );
  }
}
