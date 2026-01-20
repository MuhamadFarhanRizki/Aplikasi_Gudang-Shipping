import 'package:flutter/material.dart';
import 'pengiriman_db.dart';

class SupplierPage extends StatefulWidget {
  const SupplierPage({super.key});

  @override
  State<SupplierPage> createState() => _SupplierPageState();
}

class _SupplierPageState extends State<SupplierPage> {
  @override
  Widget build(BuildContext context) {
    final pengiriman = PengirimanDB.getAll();

    // Mengelompokkan data berdasarkan penerima (supplier)
    final Map<String, int> supplierData = {};
    for (var p in pengiriman) {
      if (supplierData.containsKey(p.penerima)) {
        supplierData[p.penerima] = supplierData[p.penerima]! + p.jumlah;
      } else {
        supplierData[p.penerima] = p.jumlah;
      }
    }

    final supplierList = supplierData.entries.toList();

    return Scaffold(
      backgroundColor: const Color(0xfffdeedc),
      appBar: AppBar(
        title: const Text("Supplier"),
        backgroundColor: const Color(0xff8a4f41),
      ),
      body: supplierList.isEmpty
          ? const Center(child: Text("Belum ada histori pembelian"))
          : ListView.builder(
              itemCount: supplierList.length,
              itemBuilder: (_, i) {
                final s = supplierList[i];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(s.key), // Nama supplier/penerima
                    subtitle: Text("Total barang dibeli: ${s.value}"),
                  ),
                );
              },
            ),
    );
  }
}
