import 'package:flutter/material.dart';
import 'auditlog_db.dart';

class AuditLogPage extends StatelessWidget {
  const AuditLogPage({super.key, required String namaGudang});

  @override
  Widget build(BuildContext context) {
    final logs = AuditLogDB.getAll();

    return Scaffold(
      backgroundColor: const Color(0xfffdeedc),
      appBar: AppBar(
        title: const Text("Audit Log"),
        backgroundColor: const Color(0xff8a4f41),
      ),
      body: logs.isEmpty
          ? const Center(child: Text("Belum ada aktivitas"))
          : ListView.builder(
              itemCount: logs.length,
              itemBuilder: (_, i) {
                final log = logs[i];
                final timestamp =
                    DateTime.tryParse(log["timestamp"] ?? "") ?? DateTime.now();
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(
                      log["activity"] ?? "Aktivitas",
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xff8a4f41)),
                    ),
                    subtitle: Text(log["detail"] ?? ""),
                    trailing: Text(
                      "${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')}",
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
