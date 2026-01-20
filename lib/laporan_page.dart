import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'pengiriman_db.dart';
import 'barang_db.dart';

class LaporanPage extends StatefulWidget {
  const LaporanPage({super.key});

  @override
  State<LaporanPage> createState() => _LaporanPageState();
}

class _LaporanPageState extends State<LaporanPage> {
  int selectedMenu = 0; // 0: Stok, 1: Pengiriman

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffdeedc),
      appBar: AppBar(
        title: const Text("Laporan"),
        backgroundColor: const Color(0xff8a4f41),
      ),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _menuButton("Laporan Stok", 0),
              _menuButton("Laporan Pengiriman", 1),
            ],
          ),
          const Divider(),
          Expanded(
            child: selectedMenu == 0 ? _laporanStok() : _laporanPengiriman(),
          ),
        ],
      ),
    );
  }

  Widget _menuButton(String label, int index) {
    final isSelected = selectedMenu == index;
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor:
            isSelected ? const Color(0xff8a4f41) : const Color(0xffffd5b6),
      ),
      onPressed: () => setState(() => selectedMenu = index),
      child: Text(
        label,
        style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xff8a4f41)),
      ),
    );
  }

  // ====================== LAPORAN STOK ======================
  Widget _laporanStok() {
    final allBarang = BarangDB.getAll();

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: allBarang.length,
            itemBuilder: (_, i) {
              final b = allBarang[i];
              double persen = (b.stokAman.toDouble() / 1000).clamp(0, 1);
              Color barColor =
                  b.stokAman < 200 ? Colors.red : Colors.orange; // perbaikan
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(b.nama),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Kategori: ${b.kategori}\nStok Aman: ${b.stokAman}"),
                      const SizedBox(height: 5),
                      Stack(
                        children: [
                          Container(
                              height: 12,
                              decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(6))),
                          Container(
                            height: 12,
                            width: MediaQuery.of(context).size.width * persen,
                            decoration: BoxDecoration(
                              color: barColor,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xff8a4f41)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Preview Grafik Stok",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: Container(height: 20, color: Colors.orange)),
                  const SizedBox(width: 5),
                  const Text("Stok Aman"),
                  const SizedBox(width: 10),
                  Expanded(child: Container(height: 20, color: Colors.red)),
                  const SizedBox(width: 5),
                  const Text("Stok Rendah"),
                ],
              ),
            ],
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff8a4f41)),
          onPressed: _exportLaporanStokPDF,
          child: const Text("Export PDF"),
        )
      ],
    );
  }

  void _exportLaporanStokPDF() async {
    final pdf = pw.Document();
    final allBarang = BarangDB.getAll();

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            children: [
              pw.Text("Laporan Stok", style: const pw.TextStyle(fontSize: 20)),
              pw.SizedBox(height: 10),
              pw.Table.fromTextArray(
                headers: ["Nama", "Kategori", "Stok Aman"],
                data: allBarang
                    .map((b) => [b.nama, b.kategori, b.stokAman.toString()])
                    .toList(),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  // ====================== LAPORAN PENGIRIMAN ======================
  Widget _laporanPengiriman() {
    final pengiriman = PengirimanDB.getAll();

    int terkirim = pengiriman.where((p) => p.status == "Terkirim").length;
    int diterima = pengiriman.where((p) => p.status == "Diterima").length;
    int ditunda = pengiriman.where((p) => p.status == "Di Tunda").length;
    int dibatalkan = pengiriman.where((p) => p.status == "Dibatalkan").length;

    int total = terkirim + diterima + ditunda + dibatalkan;
    double fTerkirim = total == 0 ? 0 : terkirim / total;
    double fDiterima = total == 0 ? 0 : diterima / total;
    double fDitunda = total == 0 ? 0 : ditunda / total;
    double fDibatalkan = total == 0 ? 0 : dibatalkan / total;

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: pengiriman.length,
            itemBuilder: (_, i) {
              final p = pengiriman[i];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(p.penerima),
                  subtitle: Text(
                      "Jumlah: ${p.jumlah}\nMetode: ${p.metodeKirim}\nStatus: ${p.status}"),
                ),
              );
            },
          ),
        ),
        Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xff8a4f41)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Preview Status Pengiriman",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                      flex: (fTerkirim * 100).toInt(),
                      child: Container(height: 20, color: Colors.green)),
                  Expanded(
                      flex: (fDiterima * 100).toInt(),
                      child: Container(height: 20, color: Colors.blue)),
                  Expanded(
                      flex: (fDitunda * 100).toInt(),
                      child: Container(height: 20, color: Colors.yellow)),
                  Expanded(
                      flex: (fDibatalkan * 100).toInt(),
                      child: Container(height: 20, color: Colors.red)),
                ],
              ),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: const [
                  Text("Terkirim", style: TextStyle(color: Colors.green)),
                  Text("Diterima", style: TextStyle(color: Colors.blue)),
                  Text("Di Tunda", style: TextStyle(color: Colors.yellow)),
                  Text("Dibatalkan", style: TextStyle(color: Colors.red)),
                ],
              )
            ],
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 236, 221, 217)),
          onPressed: _exportLaporanPengirimanPDF,
          child: const Text("Export PDF"),
        )
      ],
    );
  }

  void _exportLaporanPengirimanPDF() async {
    final pdf = pw.Document();
    final pengiriman = PengirimanDB.getAll();

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            children: [
              pw.Text("Laporan Pengiriman",
                  style: const pw.TextStyle(fontSize: 20)),
              pw.SizedBox(height: 10),
              pw.Table.fromTextArray(
                headers: ["Penerima", "Jumlah", "Metode", "Status"],
                data: pengiriman
                    .map((p) => [p.penerima, p.jumlah, p.metodeKirim, p.status])
                    .toList(),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }
}
