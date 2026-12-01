import 'package:flutter/material.dart';

class RiwayatPage extends StatelessWidget {
  final List<Map<String, dynamic>> riwayat;

  const RiwayatPage({super.key, required this.riwayat});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue.shade700,
        title: const Text('Riwayat Transaksi', style: TextStyle(color: Colors.white)),
      ),
      body: riwayat.isEmpty
          ? const Center(child: Text('Belum ada transaksi saat ini.'))
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: riwayat.length,
        itemBuilder: (context, index) {
          final item = riwayat[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border(left: BorderSide(color: item['color'], width: 5)),
            ),
            child: ListTile(
              title: Text(item['barang'], style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 5),
                  Text(item['tipe'], style: TextStyle(color: item['color'], fontWeight: FontWeight.bold, fontSize: 13)),
                  Text(item['waktu'], style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
              trailing: Text(item['jumlah'], style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: item['color'])),
            ),
          );
        },
      ),
    );
  }
}