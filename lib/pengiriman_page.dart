import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'pengiriman_db.dart';

class PengirimanPage extends StatefulWidget {
  const PengirimanPage({super.key});

  @override
  State<PengirimanPage> createState() => _PengirimanPageState();
}

class _PengirimanPageState extends State<PengirimanPage> {
  final metodeList = ["Darat", "Udara", "Laut"];

  final semuaStatus = ["Di Tunda", "Dibatalkan", "Terkirim", "Diterima"];

  final statusListAdmin = ["Terkirim"];

  String? lastNotif;

  @override
  void initState() {
    super.initState();
    lastNotif = PengirimanDB.getNotif();
  }

  @override
  Widget build(BuildContext context) {
    final box = Hive.box("pengirimanBox");

    return Scaffold(
      backgroundColor: const Color(0xfffdeedc),
      appBar: AppBar(
        title: const Text("Pengiriman"),
        backgroundColor: const Color(0xff8a4f41),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xff8a4f41),
        child: const Icon(Icons.add),
        onPressed: () => tambahEditPengiriman(),
      ),
      body: Column(
        children: [
          if (lastNotif != null)
            Container(
              color: Colors.yellow.shade700,
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(child: Text(lastNotif!)),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      PengirimanDB.clearNotif();
                      setState(() => lastNotif = null);
                    },
                  ),
                ],
              ),
            ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: box.listenable(),
              builder: (_, __, ___) {
                lastNotif = PengirimanDB.getNotif();

                final list = PengirimanDB.getAll();
                if (list.isEmpty) {
                  return const Center(child: Text("Belum ada data pengiriman"));
                }
                return ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final p = list[i];
                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                        title: Text("${p.penerima}"),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Alamat: ${p.alamat}"),
                            Text("Jumlah: ${p.jumlah}"),
                            Text("Metode: ${p.metodeKirim}"),
                            Text("Status: ${p.status}"),
                            if (p.imagePath != null && p.imagePath!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Image.file(
                                  File(p.imagePath!),
                                  height: 120,
                                  fit: BoxFit.cover,
                                ),
                              )
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (p.status != "Diterima")
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () =>
                                    tambahEditPengiriman(editIndex: i, data: p),
                              ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => PengirimanDB.delete(i),
                            ),
                          ],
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

  void tambahEditPengiriman({int? editIndex, Pengiriman? data}) {
    final penerima = TextEditingController(text: data?.penerima);
    final alamat = TextEditingController(text: data?.alamat);
    final jumlah = TextEditingController(text: data?.jumlah.toString());
    String metode = data?.metodeKirim ?? metodeList[0];
    String status = data?.status ?? statusListAdmin[0];

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xfffdeedc),
        title:
            Text(editIndex == null ? "Tambah Pengiriman" : "Edit Pengiriman"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: penerima,
                decoration: const InputDecoration(labelText: "Nama Penerima"),
              ),
              TextField(
                controller: alamat,
                decoration: const InputDecoration(labelText: "Alamat"),
              ),
              TextField(
                controller: jumlah,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Jumlah"),
              ),
              DropdownButton<String>(
                value: metode,
                items: metodeList
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => metode = v!),
              ),
              DropdownButton<String>(
                value: semuaStatus.contains(status) ? status : "Terkirim",
                items: semuaStatus
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) {
                  if (statusListAdmin.contains(v)) {
                    setState(() => status = v!);
                  }
                },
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
            onPressed: () {
              final p = Pengiriman(
                penerima: penerima.text,
                alamat: alamat.text,
                jumlah: int.tryParse(jumlah.text) ?? 0,
                metodeKirim: metode,
                status: status,
                imagePath: data?.imagePath,
              );
              editIndex == null
                  ? PengirimanDB.add(p)
                  : PengirimanDB.update(editIndex, p);

              Navigator.pop(context);
              setState(() {});
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }
}
