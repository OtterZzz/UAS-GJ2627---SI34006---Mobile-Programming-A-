import 'package:flutter/material.dart';

class DashboardPage extends StatelessWidget {
  final List<Map<String, dynamic>> daftarBarang;
  final List<Map<String, dynamic>> riwayat;

  const DashboardPage({super.key, required this.daftarBarang, required this.riwayat});

  @override
  Widget build(BuildContext context) {
    int totalStok = 0;
    int stokMenipis = 0;
    for (var barang in daftarBarang) {
      totalStok += barang['stok'] as int;
      if (barang['stok'] < 20) stokMenipis++;
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue.shade700,
        title: const Text('Dashboard Inventaris', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ringkasan Laporan Stok', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(child: _buildSummaryCard('Total Produk', '${daftarBarang.length}', Icons.category, Colors.blue)),
                const SizedBox(width: 10),
                Expanded(child: _buildSummaryCard('Total Stok', '$totalStok', Icons.inventory, Colors.green)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _buildSummaryCard('Stok Menipis', '$stokMenipis', Icons.warning, Colors.red)),
              ],
            ),
            const SizedBox(height: 25),
            const Text('Aktivitas Terakhir', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            if (riwayat.isEmpty)
              const Text("Belum ada aktivitas hari ini.")
            else
              ...riwayat.take(3).map((item) => Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: item['color'].withOpacity(0.2), child: Icon(Icons.history, color: item['color'])),
                  title: Text(item['barang'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${item['tipe']} (${item['jumlah']})'),
                  trailing: Text(item['waktu'], style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ),
              )),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
        ],
      ),
    );
  }
}