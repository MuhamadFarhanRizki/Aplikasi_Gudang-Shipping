import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'barang_db.dart';
import 'auditlog_db.dart'; // import audit log

class IncomingPage extends StatefulWidget {
  final String namaGudang;

  const IncomingPage({super.key, required this.namaGudang});

  @override
  State<IncomingPage> createState() => _IncomingPageState();
}

class _IncomingPageState extends State<IncomingPage> {
  final unitList = ["Kg", "Pcs", "Box", "Lembar"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffdeedc),
      appBar: AppBar(
        title: Text("Barang Masuk - ${widget.namaGudang}"),
        backgroundColor: const Color(0xff8a4f41),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xff8a4f41),
        child: const Icon(Icons.add),
        onPressed: () => tambahEditIncoming(),
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box("barangBox").listenable(),
        builder: (_, box, __) {
          final list = BarangDB.getAll()
              .where((b) => b.lokasi == widget.namaGudang)
              .toList();

          if (list.isEmpty)
            return const Center(child: Text("Belum ada barang masuk"));

          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (_, i) {
              final b = list[i];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text("${b.nama}"),
                  subtitle: Text(
                      "Unit: ${b.unit} • Stok Aman: ${b.stokAman} • Masa Basi: ${b.masaBasi}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () =>
                            tambahEditIncoming(editIndex: i, data: b),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () async {
                          await BarangDB.delete(i);
                          await AuditLogDB.addLog(
                            activity: "Hapus Barang Masuk",
                            detail:
                                "Barang '${b.nama}' di gudang ${widget.namaGudang} dihapus",
                          );
                        },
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

  void tambahEditIncoming({int? editIndex, Barang? data}) {
    final nama = TextEditingController(text: data?.nama);
    String unit = data?.unit ?? unitList[0];
    final stokAman = TextEditingController(text: data?.stokAman.toString());
    final masaBasi = TextEditingController(text: data?.masaBasi);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xfffdeedc),
        title: Text(
            editIndex == null ? "Tambah Barang Masuk" : "Edit Barang Masuk"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: nama,
                  decoration: const InputDecoration(labelText: "Nama Barang")),
              DropdownButton<String>(
                value: unit,
                items: unitList
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => unit = v!),
              ),
              TextField(
                  controller: stokAman,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: "Jumlah / Stok")),
              TextField(
                  controller: masaBasi,
                  decoration: const InputDecoration(labelText: "Masa Basi")),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal")),
          ElevatedButton(
            onPressed: () async {
              final jumlah = int.tryParse(stokAman.text) ?? 0;

              final b = Barang(
                nama: nama.text,
                kode: data?.kode ?? "",
                kategori: data?.kategori ?? "",
                lokasi: widget.namaGudang, // pakem
                unit: unit,
                stokAman: jumlah,
                masaBasi: masaBasi.text,
              );

              if (editIndex == null) {
                await BarangDB.add(b);
                await AuditLogDB.addLog(
                  activity: "Tambah Barang Masuk",
                  detail:
                      "Barang '${b.nama}' ditambahkan di gudang ${widget.namaGudang}",
                );
              } else {
                await BarangDB.update(editIndex, b);
                await AuditLogDB.addLog(
                  activity: "Edit Barang Masuk",
                  detail:
                      "Barang '${b.nama}' di gudang ${widget.namaGudang} diperbarui",
                );
              }

              Navigator.pop(context);
            },
            child: const Text("Simpan"),
          )
        ],
      ),
    );
  }
}
