import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'barang_db.dart';

class KelolaKategoriBarangPage extends StatefulWidget {
  final String namaGudang; // ⚡ pakem gudang

  const KelolaKategoriBarangPage({super.key, required this.namaGudang});

  @override
  State<KelolaKategoriBarangPage> createState() =>
      _KelolaKategoriBarangPageState();
}

class _KelolaKategoriBarangPageState extends State<KelolaKategoriBarangPage> {
  final kategoriInput = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final box = Hive.box("barangBox");

    return Scaffold(
      backgroundColor: const Color(0xfffdeedc),
      appBar: AppBar(
        title: Text("Kelola Kategori Barang - ${widget.namaGudang}"),
        backgroundColor: const Color(0xff8a4f41),
      ),
      body: Column(
        children: [
          // TAMBAH KATEGORI (sebenarnya untuk bantu user ingat kategori)
          Container(
            color: const Color(0xffffd5b6),
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: kategoriInput,
                    decoration: const InputDecoration(
                      labelText: "Tambah Kategori (manual)",
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 218, 194, 188),
                  ),
                  onPressed: () {
                    if (kategoriInput.text.isNotEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              "Kategori '${kategoriInput.text}' tersimpan secara manual. Dipakai saat edit barang."),
                        ),
                      );
                      kategoriInput.clear();
                    }
                  },
                  child: const Text("Tambah"),
                ),
              ],
            ),
          ),

          const SizedBox(height: 5),

          // LIST BARANG -> EDIT HANYA KATEGORI
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: box.listenable(),
              builder: (_, __, ___) {
                // ⚡ filter pakem ke gudang tertentu
                final list = BarangDB.getAll()
                    .where((b) => b.lokasi == widget.namaGudang)
                    .toList();

                if (list.isEmpty) {
                  return const Center(child: Text("Belum ada barang"));
                }
                return ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final b = list[i];
                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                        title: Text("${b.nama} (${b.kode})"),
                        subtitle: Text("Kategori: ${b.kategori}"),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => editKategori(i, b),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void editKategori(int index, Barang b) {
    final kategori = TextEditingController(text: b.kategori);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xfffdeedc),
        title: const Text("Edit Kategori Barang"),
        content: TextField(
          controller: kategori,
          decoration: const InputDecoration(labelText: "Kategori (manual)"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff8a4f41),
            ),
            onPressed: () {
              final updated = Barang(
                nama: b.nama,
                kode: b.kode,
                lokasi: widget.namaGudang, // ⚡ pakem ke gudang
                unit: b.unit,
                stokAman: b.stokAman,
                masaBasi: b.masaBasi,
                kategori: kategori.text,
              );
              BarangDB.update(index, updated);
              Navigator.pop(context);
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }
}
