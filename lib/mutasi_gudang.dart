import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'barang_db.dart';

class MutasiGudangPage extends StatefulWidget {
  const MutasiGudangPage({super.key, required String namaGudang});

  @override
  State<MutasiGudangPage> createState() => _MutasiGudangPageState();
}

class _MutasiGudangPageState extends State<MutasiGudangPage> {
  // Simulasi lokasi tujuan, bisa disesuaikan dengan kebutuhan
  final lokasiTujuanList = [
    "Gudang RM A",
    "Gudang RM B",
    "Gudang FG A",
    "Gudang FG B"
  ];

  @override
  Widget build(BuildContext context) {
    final box = Hive.box("barangBox");
    final outgoingList = BarangDB.getAll();

    return Scaffold(
      backgroundColor: const Color(0xfffdeedc),
      appBar: AppBar(
        title: const Text("Mutasi Antar Gudang"),
        backgroundColor: const Color(0xff8a4f41),
      ),
      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (_, __, ___) {
          if (outgoingList.isEmpty) {
            return const Center(child: Text("Belum ada barang keluar"));
          }
          return ListView.builder(
            itemCount: outgoingList.length,
            itemBuilder: (_, i) {
              final b = outgoingList[i];
              // Ambil lokasi tujuan sementara: bisa random atau default
              final tujuan = lokasiTujuanList[i % lokasiTujuanList.length];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("${b.nama} (${b.kode})",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xff8a4f41))),
                      const SizedBox(height: 6),
                      Text("Kategori: ${b.kategori}"),
                      Text("Jumlah Keluar (Stok Aman): ${b.stokAman}"),
                      Text(
                          "Keperluan: ${b.masaBasi}"), // Menggunakan field masaBasi untuk keperluan sementara
                      const SizedBox(height: 10),
                      // Visual tracking
                      Row(
                        children: [
                          _locationChip(b.lokasi), // asal
                          const SizedBox(width: 5),
                          const Icon(Icons.arrow_forward,
                              color: Color(0xff8a4f41)),
                          const SizedBox(width: 5),
                          _locationChip(tujuan), // tujuan
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _locationChip(String lokasi) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xffffd5b6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        lokasi,
        style: const TextStyle(
          color: Color(0xff8a4f41),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
