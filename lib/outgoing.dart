import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'barang_db.dart';
import 'auditlog_db.dart'; // import audit log

class OutgoingPage extends StatefulWidget {
  const OutgoingPage({super.key, required String namaGudang});

  @override
  State<OutgoingPage> createState() => _OutgoingPageState();
}

class _OutgoingPageState extends State<OutgoingPage> {
  final lokasiList = [
    "Gudang RM A",
    "Gudang RM B",
    "Gudang FG A",
    "Gudang FG B"
  ];
  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    final box = Hive.box("barangBox");
    final allItems = BarangDB.getAll();
    final filteredItems = searchQuery.isEmpty
        ? allItems
        : allItems
            .where(
                (b) => b.nama.toLowerCase().contains(searchQuery.toLowerCase()))
            .toList();

    return Scaffold(
      backgroundColor: const Color(0xfffdeedc),
      appBar: AppBar(
        title: const Text("Outgoing (Barang Keluar)"),
        backgroundColor: const Color(0xff8a4f41),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (val) => setState(() => searchQuery = val),
              decoration: const InputDecoration(
                labelText: "Cari Barang",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: box.listenable(),
              builder: (_, __, ___) {
                if (filteredItems.isEmpty) {
                  return const Center(child: Text("Tidak ada barang"));
                }
                return ListView.builder(
                  itemCount: filteredItems.length,
                  itemBuilder: (_, i) {
                    final b = filteredItems[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      child: ListTile(
                        title: Text("${b.nama} (${b.kode})"),
                        subtitle: Text(
                          "Kategori: ${b.kategori} • Unit: ${b.unit} • Lokasi: ${b.lokasi} • Stok Aman: ${b.stokAman} • Masa Basi: ${b.masaBasi}",
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => keluarBarang(i, b),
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

  void keluarBarang(int index, Barang b) {
    final jumlahController = TextEditingController(text: b.stokAman.toString());
    final keperluanController = TextEditingController();
    String selectedLokasi = b.lokasi;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          backgroundColor: const Color(0xfffdeedc),
          title: const Text("Barang Keluar"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("${b.nama} (${b.kode})"),
                const SizedBox(height: 10),
                DropdownButton<String>(
                  value: selectedLokasi,
                  items: lokasiList
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setStateDialog(() => selectedLokasi = v!),
                ),
                TextField(
                  controller: jumlahController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: "Jumlah Keluar (Stok Aman)"),
                ),
                TextField(
                  controller: keperluanController,
                  decoration: const InputDecoration(labelText: "Keperluan"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff8a4f41)),
              onPressed: () async {
                final jumlahKeluar = int.tryParse(jumlahController.text) ?? 0;
                if (jumlahKeluar < 0) return;

                final updated = Barang(
                  nama: b.nama,
                  kode: b.kode,
                  kategori: b.kategori,
                  lokasi: selectedLokasi,
                  unit: b.unit, // unit tetap
                  stokAman: jumlahKeluar, // update stok aman
                  masaBasi: keperluanController.text, // simpan keperluan
                );

                await BarangDB.update(index, updated);

                // Tambahkan audit log
                await AuditLogDB.addLog(
                  activity: "Barang Keluar",
                  detail:
                      "Barang '${b.nama}' keluar dari '${b.lokasi}' ke '${selectedLokasi}' dengan jumlah $jumlahKeluar. Keperluan: ${keperluanController.text}",
                );

                Navigator.pop(context);
              },
              child: const Text("Simpan"),
            ),
          ],
        ),
      ),
    );
  }
}
