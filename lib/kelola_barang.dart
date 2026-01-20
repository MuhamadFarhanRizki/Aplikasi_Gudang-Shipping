import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'barang_db.dart';
import 'auditlog_db.dart'; // pastikan ini di-import

class KelolaBarangPage extends StatefulWidget {
  final String namaGudang; // simpan nama gudang

  const KelolaBarangPage({super.key, required this.namaGudang});

  @override
  State<KelolaBarangPage> createState() => _KelolaBarangPageState();
}

class _KelolaBarangPageState extends State<KelolaBarangPage> {
  final unitList = ["Kg", "Pcs", "Box", "Lembar"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffdeedc),
      appBar: AppBar(
        title: Text("Kelola Barang - ${widget.namaGudang}"),
        backgroundColor: const Color(0xff8a4f41),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xff8a4f41),
        child: const Icon(Icons.add),
        onPressed: () => tambahEditBarang(),
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box("barangBox").listenable(),
        builder: (_, box, __) {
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
                  subtitle: Text(
                    "${b.kategori} • ${b.unit} • Lokasi:${b.lokasi}\nStok Aman:${b.stokAman} • Masa Basi:${b.masaBasi}",
                  ),
                  onTap: () => tambahEditBarang(editIndex: i, data: b),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () async {
                      await BarangDB.delete(i);
                      await AuditLogDB.addLog(
                        activity: "Hapus Barang",
                        detail:
                            "Barang '${b.nama}' di gudang ${widget.namaGudang} dihapus",
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void tambahEditBarang({int? editIndex, Barang? data}) {
    final nama = TextEditingController(text: data?.nama);
    final kode = TextEditingController(text: data?.kode);
    final kategori = TextEditingController(text: data?.kategori);
    final stokAman = TextEditingController(text: data?.stokAman.toString());
    final masaBasi = TextEditingController(text: data?.masaBasi);

    String lokasi = widget.namaGudang;
    String unit = data?.unit ?? unitList[0];

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xfffdeedc),
        title: Text(editIndex == null ? "Tambah Barang" : "Edit Barang"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nama,
                decoration: const InputDecoration(labelText: "Nama Barang"),
              ),
              TextField(
                controller: kode,
                decoration: const InputDecoration(labelText: "Kode Barang"),
              ),
              TextField(
                controller: kategori,
                decoration:
                    const InputDecoration(labelText: "Kategori (ketik manual)"),
              ),
              DropdownButton<String>(
                value: lokasi,
                items: [
                  DropdownMenuItem(
                    value: widget.namaGudang,
                    child: Text(widget.namaGudang),
                  )
                ],
                onChanged: null,
              ),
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
                decoration: const InputDecoration(labelText: "Stok Aman"),
              ),
              TextField(
                controller: masaBasi,
                decoration:
                    const InputDecoration(labelText: "Masa Basi (isi manual)"),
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
            onPressed: () async {
              final b = Barang(
                nama: nama.text,
                kode: kode.text,
                kategori: kategori.text,
                lokasi: lokasi,
                unit: unit,
                stokAman: int.tryParse(stokAman.text) ?? 0,
                masaBasi: masaBasi.text,
              );

              if (editIndex == null) {
                await BarangDB.add(b);
                await AuditLogDB.addLog(
                  activity: "Tambah Barang",
                  detail:
                      "Barang '${b.nama}' ditambahkan di gudang ${widget.namaGudang}",
                );
              } else {
                await BarangDB.update(editIndex, b);
                await AuditLogDB.addLog(
                  activity: "Edit Barang",
                  detail:
                      "Barang '${b.nama}' di gudang ${widget.namaGudang} diperbarui",
                );
              }

              Navigator.pop(context);
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }
}
