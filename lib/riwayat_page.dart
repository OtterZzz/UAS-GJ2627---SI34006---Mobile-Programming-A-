import 'package:flutter/material.dart';

class RiwayatPage extends StatelessWidget {
  final List riwayat;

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
          Color statusColor = item['isMasuk'] == 1 ? Colors.green : Colors.orange;

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border(left: BorderSide(color: statusColor, width: 5)),
            ),
            child: ListTile(
              title: Text(item['barang']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(item['tipe']?.toString() ?? '', style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 13)),
                  Text('📍 ${item['lokasi']}', style: const TextStyle(fontSize: 12, color: Colors.black87)),
                  Text(item['waktu']?.toString() ?? '', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
              trailing: Text(item['jumlah']?.toString() ?? '', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: statusColor)),
            ),
          );
        },
      ),
    );
  }
}