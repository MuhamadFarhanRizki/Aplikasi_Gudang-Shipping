import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'barang_db.dart';

class ProdukLowStockPage extends StatefulWidget {
  const ProdukLowStockPage({super.key, required String namaGudang});

  @override
  State<ProdukLowStockPage> createState() => _ProdukLowStockPageState();
}

class _ProdukLowStockPageState extends State<ProdukLowStockPage> {
  @override
  Widget build(BuildContext context) {
    final box = Hive.box("barangBox");
    final allItems = BarangDB.getAll();

    // Ambil data low stock
    final lowStockItems = allItems
        .where((b) => b.stokAman < 1000)
        .toList(); // threshold bisa diubah

    return Scaffold(
      backgroundColor: const Color(0xfffdeedc),
      appBar: AppBar(
        title: const Text("Produk Low Stock"),
        backgroundColor: const Color(0xff8a4f41),
      ),
      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (_, __, ___) {
          if (allItems.isEmpty) {
            return const Center(child: Text("Belum ada barang"));
          }
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: allItems.length,
                  itemBuilder: (_, i) {
                    final b = allItems[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      child: ListTile(
                        title: Text("${b.nama} (${b.kode})"),
                        subtitle: Text(
                            "Kategori: ${b.kategori} • Lokasi: ${b.lokasi} • Stok Aman: ${b.stokAman}"),
                      ),
                    );
                  },
                ),
              ),
              if (lowStockItems.isNotEmpty)
                Container(
                  width: double.infinity,
                  color: Colors.red.shade100,
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "⚠️ Barang dengan Stok Aman di bawah 1000:",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      ...lowStockItems.map((b) => Text(
                          "${b.nama} (${b.kode}) • Stok Aman: ${b.stokAman}")),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
