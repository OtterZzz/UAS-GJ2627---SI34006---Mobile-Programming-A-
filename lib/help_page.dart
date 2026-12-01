import 'package:flutter/material.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue.shade700,
        title: const Text('Bantuan & Panduan', style: TextStyle(color: Colors.white)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tentang Aplikasi Inventaris Air Mineral',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade900,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Aplikasi ini membantu agen dan toko air mineral dalam memantau ketersediaan stok secara permanen menggunakan database lokal (SQLite), mencatat barang masuk/keluar, serta merekam lokasi GPS setiap transaksi.',
                  style: TextStyle(fontSize: 13, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Panduan Penggunaan (Manual Book)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          _buildGuideTile(
            icon: Icons.dashboard,
            title: '1. Memantau Ringkasan di Dashboard',
            content:
            'Buka tab Dashboard untuk melihat Total Produk, Total Keseluruhan Stok, jumlah barang dengan Stok Menipis (< 20 unit), serta 3 aktivitas transaksi terakhir.',
          ),
          _buildGuideTile(
            icon: Icons.add_box,
            title: '2. Menambah, Mengedit & Menghapus Produk',
            content:
            'Buka tab Barang, lalu tekan tombol (+) di pojok kanan bawah untuk menambah produk air mineral baru. Gunakan ikon pensil kuning untuk mengubah data produk, atau ikon tempat sampah merah untuk menghapus produk.',
          ),
          _buildGuideTile(
            icon: Icons.sync_alt,
            title: '3. Mencatat Barang Masuk & Keluar',
            content:
            'Ketuk kartu produk pada tab Barang untuk masuk ke Detail Barang. Tekan tombol "Barang Masuk" (+) atau "Barang Keluar" (-), lalu tekan "Simpan Perubahan" untuk memperbarui stok.',
          ),
          _buildGuideTile(
            icon: Icons.location_on,
            title: '4. Pengenalan Lokasi Otomatis (GPS)',
            content:
            'Setiap kali perubahan stok disimpan, aplikasi akan mendeteksi lokasi gudang atau toko Anda secara otomatis melalui GPS dan menyimpannya pada catatan riwayat.',
          ),
          _buildGuideTile(
            icon: Icons.history,
            title: '5. Melihat Riwayat Transaksi',
            content:
            'Buka tab Riwayat untuk memeriksa seluruh catatan keluar-masuk barang lengkap dengan status, selisih jumlah, waktu transaksi, dan lokasi pencatatan.',
          ),
        ],
      ),
    );
  }

  Widget _buildGuideTile({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade100,
          child: Icon(icon, color: Colors.blue.shade700, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              content,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}