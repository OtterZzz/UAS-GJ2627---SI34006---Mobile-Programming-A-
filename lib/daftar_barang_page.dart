import 'package:flutter/material.dart';
import 'detail_barang_page.dart';

class DaftarBarangPage extends StatefulWidget {
  final List daftarBarang;
  final Future<void> Function(Map barang, int stokBaru) onUpdateStok;
  final Future<void> Function(BuildContext context, {int? id}) onSimpanBarang;
  final Future<void> Function(int id) onHapusBarang;

  const DaftarBarangPage({
    super.key,
    required this.daftarBarang,
    required this.onUpdateStok,
    required this.onSimpanBarang,
    required this.onHapusBarang,
  });

  @override
  State<DaftarBarangPage> createState() => _DaftarBarangPageState();
}

class _DaftarBarangPageState extends State<DaftarBarangPage> {
  final searchController = TextEditingController();
  String kataKunci = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Filter barang berdasarkan nama atau kategori secara real-time
    final hasilFilter = widget.daftarBarang.where((item) {
      final nama = item['nama'].toString().toLowerCase();
      final kategori = item['kategori'].toString().toLowerCase();
      final query = kataKunci.toLowerCase();
      return nama.contains(query) || kategori.contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue.shade700,
        title: const Text(
          'Daftar Barang',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue.shade700,
        onPressed: () => widget.onSimpanBarang(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          // Kolom Pencarian (Search Bar)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: searchController,
              onChanged: (value) => setState(() => kataKunci = value),
              decoration: InputDecoration(
                hintText: 'Cari nama barang atau kategori...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: kataKunci.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    searchController.clear();
                    setState(() => kataKunci = '');
                  },
                )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Daftar Hasil Pencarian
          Expanded(
            child: hasilFilter.isEmpty
                ? Center(
              child: Text(
                widget.daftarBarang.isEmpty
                    ? 'Belum ada data barang.\nTekan tombol + untuk menambah.'
                    : 'Barang "$kataKunci" tidak ditemukan.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
              itemCount: hasilFilter.length,
              itemBuilder: (context, index) {
                final barang = hasilFilter[index];
                final int stok = barang['stok'] as int;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        barang['image']?.toString() ?? '',
                        width: 55,
                        height: 55,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 55,
                          height: 55,
                          color: Colors.blue.shade50,
                          child: const Icon(Icons.water_drop, color: Colors.blue),
                        ),
                      ),
                    ),
                    title: Text(
                      barang['nama'].toString(),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Kategori: ${barang['kategori']}\nStok: $stok',
                        style: TextStyle(
                          color: stok < 20 ? Colors.red : Colors.grey.shade700,
                          fontWeight: stok < 20 ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                    isThreeLine: true,
                    onTap: () async {
                      final stokBaru = await Navigator.push<int>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailBarangPage(
                            nama: barang['nama'].toString(),
                            kategori: barang['kategori'].toString(),
                            stok: stok,
                            imageUrl: barang['image']?.toString() ?? '',
                          ),
                        ),
                      );

                      if (stokBaru != null && stokBaru != stok) {
                        await widget.onUpdateStok(barang, stokBaru);
                      }
                    },
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => widget.onSimpanBarang(context, id: barang['id'] as int),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => widget.onHapusBarang(barang['id'] as int),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}