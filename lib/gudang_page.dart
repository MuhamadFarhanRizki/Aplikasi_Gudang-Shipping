import 'package:apk_gudang/audit_log.dart';
import 'package:apk_gudang/incoming.dart';
import 'package:apk_gudang/kelola_barang.dart';
import 'package:apk_gudang/kelola_kategori_barang.dart';
import 'package:apk_gudang/mutasi_gudang.dart';
import 'package:apk_gudang/outgoing.dart';
import 'package:apk_gudang/produk_low_stock.dart';
import 'package:flutter/material.dart';

class GudangPage extends StatelessWidget {
  const GudangPage({super.key});

  @override
  Widget build(BuildContext context) {
    final gudang = [
      "Gudang RM A",
      "Gudang RM B",
      "Gudang FG A",
      "Gudang FG B",
    ];

    return Scaffold(
      backgroundColor: const Color(0xfffdeedc),
      appBar: AppBar(
        backgroundColor: const Color(0xff8a4f41),
        title: const Text("Daftar Gudang"),
      ),
      body: ListView.builder(
        itemCount: gudang.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: const Icon(Icons.store, color: Color(0xff8a4f41)),
              title: Text(
                gudang[index],
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Color(0xff8a4f41)),
              ),
              trailing: const Icon(Icons.arrow_forward_ios,
                  size: 18, color: Color(0xff8a4f41)),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GudangDetailPage(namaGudang: gudang[index]),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// DETAIL PAGE ADA DALAM 1 FILE
class GudangDetailPage extends StatelessWidget {
  final String namaGudang;

  const GudangDetailPage({super.key, required this.namaGudang});

  @override
  Widget build(BuildContext context) {
    final menu = [
      "Kelola Produk",
      "Kelola Kategori",
      "Incoming (Barang Masuk)",
      "Outgoing (Barang Keluar)",
      "Mutasi Antar Gudang",
      "Produk Low Stock",
      "Audit Log",
    ];

    return Scaffold(
      backgroundColor: const Color(0xfffdeedc),
      appBar: AppBar(
        title: Text(namaGudang),
        backgroundColor: const Color(0xff8a4f41),
      ),
      body: ListView.builder(
        itemCount: menu.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: const Icon(Icons.menu_book, color: Color(0xff8a4f41)),
              title: Text(
                menu[index],
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Color(0xff8a4f41)),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                size: 18,
                color: Color(0xff8a4f41),
              ),
              onTap: () {
                if (menu[index] == "Kelola Produk") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => KelolaBarangPage(namaGudang: namaGudang),
                    ),
                  );
                } else if (menu[index] == "Kelola Kategori") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          KelolaKategoriBarangPage(namaGudang: namaGudang),
                    ),
                  );
                } else if (menu[index] == "Incoming (Barang Masuk)") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => IncomingPage(namaGudang: namaGudang),
                    ),
                  );
                } else if (menu[index] == "Outgoing (Barang Keluar)") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OutgoingPage(namaGudang: namaGudang),
                    ),
                  );
                } else if (menu[index] == "Mutasi Antar Gudang") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MutasiGudangPage(namaGudang: namaGudang),
                    ),
                  );
                } else if (menu[index] == "Produk Low Stock") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ProdukLowStockPage(namaGudang: namaGudang),
                    ),
                  );
                } else if (menu[index] == "Audit Log") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AuditLogPage(namaGudang: namaGudang),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("${menu[index]} belum dibuat")),
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }
}
