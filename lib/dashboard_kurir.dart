import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'pengiriman_db.dart';
import 'login.dart';

class DashboardKurir extends StatefulWidget {
  final String name;
  final String role;

  const DashboardKurir({super.key, required this.name, required this.role});

  @override
  State<DashboardKurir> createState() => _DashboardKurirState();
}

class _DashboardKurirState extends State<DashboardKurir>
    with SingleTickerProviderStateMixin {
  int pageIndex = 0;
  final statusListKurir = ["Di Tunda", "Diterima", "Dibatalkan"];

  late AnimationController _controller;
  late Animation<double> _animation;

  File? buktiFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 3))
          ..repeat(reverse: true);

    _animation = Tween<double>(begin: -50, end: 50)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> pickImage(int index) async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);

      if (image != null) {
        buktiFile = File(image.path);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Foto berhasil diambil!")),
        );
        setState(() {});
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Upload foto hanya bisa di Android!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffdeedc),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xfffdeedc),
        leadingWidth: 0,
        titleSpacing: 0,
        title: const SizedBox(),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Color(0xff8a4f41)),
            tooltip: "Logout",
            onPressed: () {
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const LoginPage()));
            },
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: pageIndex,
        selectedItemColor: const Color(0xff8a4f41),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (i) => setState(() => pageIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
              icon: Icon(Icons.inventory), label: "Pengiriman"),
          BottomNavigationBarItem(
              icon: Icon(Icons.upload_file), label: "Bukti"),
        ],
      ),
      body: _buildPage(),
    );
  }

  Widget _buildPage() {
    switch (pageIndex) {
      case 1:
        return _pagePengiriman();
      case 2:
        return _pageUploadBukti();
      default:
        return _pageHome();
    }
  }

  // -------------------- HOME --------------------
  Widget _pageHome() {
    final list = PengirimanDB.getAll();
    int terkirim = list.where((p) => p.status == "Terkirim").length;
    int diterima = list.where((p) => p.status == "Diterima").length;
    int ditunda = list.where((p) => p.status == "Di Tunda").length;
    int dibatalkan = list.where((p) => p.status == "Dibatalkan").length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ===== Halo Bar =====
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xff8a4f41),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              "Halo, ${widget.name} – ${widget.role.replaceAll("_", " ")}",
              style: const TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 12),

          // ===== Semangat Bar =====
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              "Semangat Mengirim Paket Hari Ini, ${widget.name}!",
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade800),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 20),

          SizedBox(
            height: 80,
            child: Stack(
              children: [
                AnimatedBuilder(
                  animation: _animation,
                  builder: (_, __) {
                    return Positioned(
                      left: _animation.value + 100,
                      top: 10,
                      child: const Icon(Icons.local_shipping,
                          size: 40, color: Color(0xff8a4f41)),
                    );
                  },
                ),
                AnimatedBuilder(
                  animation: _animation,
                  builder: (_, __) {
                    return Positioned(
                      left: -_animation.value + 150,
                      top: 40,
                      child: const Icon(Icons.delivery_dining,
                          size: 40, color: Colors.orange),
                    );
                  },
                ),
                AnimatedBuilder(
                  animation: _animation,
                  builder: (_, __) {
                    return Positioned(
                      left: _animation.value + 50,
                      top: 60,
                      child: const Icon(Icons.directions_bus,
                          size: 40, color: Colors.green),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ==== Wrap Tile Jarak Lebar ke Kanan ====
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _infoTile("Total", list.length),
              _infoTile("Terkirim", terkirim),
              _infoTile("Diterima", diterima),
              _infoTile("Di Tunda", ditunda),
              _infoTile("Dibatalkan", dibatalkan),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoTile(String label, int value) {
    return Container(
      width: 150, // 🔥 lebih lebar kanan kiri
      height: 80,
      decoration: BoxDecoration(
        color: const Color(0xff8a4f41),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.yellow, width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white, fontSize: 14)),
          const SizedBox(height: 4),
          Text("$value",
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // -------------------- PENGIRIMAN --------------------
  Widget _pagePengiriman() {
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
            title: Text(p.penerima),
            subtitle: Text(
                "Alamat: ${p.alamat}\nJumlah: ${p.jumlah}\nMetode: ${p.metodeKirim}\nStatus: ${p.status}"),
          ),
        );
      },
    );
  }

  // -------------------- UPLOAD BUKTI --------------------
  Widget _pageUploadBukti() {
    final list = PengirimanDB.getAll();

    if (list.isEmpty) {
      return const Center(child: Text("Belum ada pengiriman"));
    }

    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (_, i) {
        final p = list[i];

        return Card(
          margin: const EdgeInsets.all(8),
          child: ListTile(
            title: Text(p.penerima),
            subtitle: Text(
                "Alamat: ${p.alamat}\nJumlah: ${p.jumlah}\nMetode: ${p.metodeKirim}\nStatus: ${p.status}"),
            trailing: SizedBox(
              width: 160,
              child: Row(
                children: [
                  DropdownButton<String>(
                    hint: const Text("Status"),
                    value: statusListKurir.contains(p.status) ? p.status : null,
                    items: statusListKurir
                        .map((e) => DropdownMenuItem(
                              value: e,
                              child: Text(e),
                            ))
                        .toList(),
                    onChanged: (v) async {
                      if (v != null) {
                        final list = PengirimanDB.getAll();
                        final p = list[i];

                        final updated = Pengiriman(
                          penerima: p.penerima,
                          alamat: p.alamat,
                          jumlah: p.jumlah,
                          metodeKirim: p.metodeKirim,
                          status: v,
                          imagePath: p.imagePath ?? "",
                        );

                        await PengirimanDB.update(i, updated);
                        setState(() {});
                      }
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.upload),
                    tooltip: "Ambil foto",
                    onPressed: () => pickImage(i),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
