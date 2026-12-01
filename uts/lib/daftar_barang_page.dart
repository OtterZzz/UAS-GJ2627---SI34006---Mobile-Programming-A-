import 'package:flutter/material.dart';
import 'detail_barang_page.dart';

class DaftarBarangPage extends StatelessWidget {
  final List<Map<String, dynamic>> daftarBarang;
  final Function(int, int) onUpdateStok;

  const DaftarBarangPage({
    super.key,
    required this.daftarBarang,
    required this.onUpdateStok,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue.shade700,
        title: const Text('Daftar Barang', style: TextStyle(color: Colors.white)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: daftarBarang.length,
        itemBuilder: (context, index) {
          final barang = daftarBarang[index];
          bool isLowStock = barang['stok'] < 20;

          return GestureDetector(
            onTap: () async {
              final stokTerbaru = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailBarangPage(
                    nama: barang['nama'],
                    kategori: barang['kategori'],
                    stok: barang['stok'],
                    imageUrl: barang['image'],
                  ),
                ),
              );

              if (stokTerbaru != null) {
                onUpdateStok(index, stokTerbaru);
              }
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: isLowStock ? Colors.red : Colors.transparent, width: 2),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(barang['image'], width: 70, height: 70, fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(barang['nama'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(barang['kategori'], style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Text('Stok: ${barang['stok']}', style: TextStyle(color: isLowStock ? Colors.red : Colors.black, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}