import 'package:flutter/material.dart';
import 'hive_helper.dart';
import 'dashboard_admin.dart';
import 'dashboard_kurir.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final userC = TextEditingController();
  final passC = TextEditingController();
  String? errorMsg;

  bool showPass = false; // 👈 buat mata toggle

  login() async {
    var user = await HiveHelper.login(
      userC.text.trim(),
      passC.text.trim(),
    );

    if (user != null) {
      if (user['role'] == 'admin_gudang') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => DashboardAdmin(
              name: user['name'],
              role: user['role'],
            ),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => DashboardKurir(
              name: user['name'],
              role: user['role'],
            ),
          ),
        );
      }
    } else {
      setState(() => errorMsg = "Username atau password salah");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffdeedc),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 80),
            Image.asset("assets/Logo_Apk.jpeg", width: 140),
            const SizedBox(height: 10),
            const Text(
              "Toko Roti Abadi Jaya",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 25),
            const Text(
              "SELAMAT DATANG",
              style: TextStyle(
                  fontSize: 24,
                  color: Color(0xff8a4f41),
                  fontWeight: FontWeight.bold),
            ),
            const Text("Sistem Warehouse dan Shipping"),
            const SizedBox(height: 30),

            // Username
            TextField(
              controller: userC,
              decoration: const InputDecoration(
                labelText: "Username",
                suffixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 15),

            // Password with show/hide
            TextField(
              controller: passC,
              obscureText: !showPass,
              decoration: InputDecoration(
                labelText: "Password",
                suffixIcon: IconButton(
                  icon: Icon(
                    showPass ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() => showPass = !showPass);
                  },
                ),
              ),
            ),

            if (errorMsg != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  errorMsg!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            const SizedBox(height: 20),

            // Login button with white text
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff8a4f41),
                padding:
                    const EdgeInsets.symmetric(horizontal: 90, vertical: 14),
              ),
              onPressed: login,
              child: const Text(
                "Login",
                style: TextStyle(color: Colors.white), //
              ),
            ),
            const SizedBox(height: 80),
            const Text("Toko Roti Abadi Jaya"),
          ],
        ),
      ),
    );
  }
}
