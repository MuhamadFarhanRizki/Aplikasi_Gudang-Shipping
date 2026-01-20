import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'gudang_page.dart';
import 'pengiriman_page.dart';
import 'laporan_page.dart';
import 'supplier_page.dart';
import 'barang_db.dart';
import 'pengiriman_db.dart';
import 'login.dart';

class DashboardAdmin extends StatelessWidget {
  final String name;
  final String role;

  const DashboardAdmin({super.key, required this.name, required this.role});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffdeedc),

      // ==========================
      // APP BAR DENGAN PROFILE & NAVBAR GARIS TIGA DI KIRI
      // ==========================
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xff8a4f41),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Text(name, style: const TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: () {
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const LoginPage()));
            },
          ),
        ],
      ),

      // ==========================
      // DRAWER (SIDEBAR MENU)
      // ==========================
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xff8a4f41)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.person, color: Colors.white, size: 48),
                  const SizedBox(height: 10),
                  Text(name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  Text(role.replaceAll("_", " "),
                      style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.store, color: Color(0xff8a4f41)),
              title: const Text("Gudang"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const GudangPage()));
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.local_shipping, color: Color(0xff8a4f41)),
              title: const Text("Pengiriman"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const PengirimanPage()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long, color: Color(0xff8a4f41)),
              title: const Text("Laporan"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const LaporanPage()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.people, color: Color(0xff8a4f41)),
              title: const Text("Supplier"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const SupplierPage()));
              },
            ),
          ],
        ),
      ),

      // ==========================
      // BOTTOM NAVIGATION BAR
      // ==========================
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: const Color(0xff8a4f41),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        currentIndex: 0,
        onTap: (i) {
          if (i == 1) {
            Navigator.push(
                context, MaterialPageRoute(builder: (_) => const GudangPage()));
          } else if (i == 2) {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const PengirimanPage()));
          } else if (i == 3) {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const LaporanPage()));
          } else if (i == 4) {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SupplierPage()));
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Dashboard"),
          BottomNavigationBarItem(icon: Icon(Icons.store), label: "Gudang"),
          BottomNavigationBarItem(
              icon: Icon(Icons.local_shipping), label: "Pengiriman"),
          BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long), label: "Laporan"),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: "Supplier"),
        ],
      ),

      // ==========================
      // BODY DASHBOARD
      // ==========================
      body: ValueListenableBuilder(
        valueListenable: Hive.box("barangBox").listenable(),
        builder: (context, box, _) {
          final semuaBarang = BarangDB.getAll();
          final semuaPengiriman = PengirimanDB.getAll();

          int bahanMentahCount = semuaBarang
              .where((b) => b.kategori.toLowerCase().contains("bahan"))
              .length;
          int finishGoodCount = semuaPengiriman.length;
          int supplierCount =
              semuaPengiriman.map((p) => p.penerima).toSet().length;
          int kurirCount = 1;
          int pengirimanCount = semuaPengiriman.length;
          int lowStockCount =
              semuaBarang.where((b) => b.stokAman < 1000).length;
          final lowStockList =
              semuaBarang.where((b) => b.stokAman < 1000).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xff8a4f41),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold)),
                          Text(role.replaceAll("_", " "),
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 14)),
                        ],
                      ),
                    ),
                    const Icon(Icons.person, color: Colors.white, size: 28)
                  ],
                ),
              ),
              const SizedBox(height: 20),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                childAspectRatio: 1.3,
                children: [
                  _Tile("Bahan Mentah", bahanMentahCount),
                  _Tile("Finish Good", finishGoodCount),
                  _Tile("Supplier", supplierCount),
                  _Tile("Kurir", kurirCount),
                  _Tile("Pengiriman", pengirimanCount),
                  _Tile("Low Stock", lowStockCount),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                "Produk Low Stock",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff8a4f41)),
              ),
              const SizedBox(height: 10),
              ...lowStockList.map(
                (b) => _LowStockItem(
                  nama: b.nama,
                  supplier: b.kode,
                  type: b.kategori,
                  sisa: b.stokAman,
                  safety: b.stokAman,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final String label;
  final int value;
  const _Tile(this.label, this.value, {super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            const Icon(Icons.storage, size: 28, color: Color(0xff8a4f41)),
            const SizedBox(height: 5),
            Text(label, style: const TextStyle(fontSize: 12)),
            Text(
              "$value",
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff8a4f41)),
            ),
          ],
        ),
      ),
    );
  }
}

class _LowStockItem extends StatelessWidget {
  final String nama;
  final String supplier;
  final String type;
  final int sisa;
  final int safety;
  const _LowStockItem(
      {super.key,
      required this.nama,
      required this.supplier,
      required this.type,
      required this.sisa,
      required this.safety});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(nama,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xff8a4f41))),
            Text("Supplier: $supplier"),
            Text("Type: $type"),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Sisa Stock: $sisa"),
                Text("Safety Stock: $safety"),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
