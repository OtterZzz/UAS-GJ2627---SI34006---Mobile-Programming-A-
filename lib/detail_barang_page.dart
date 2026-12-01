import 'package:flutter/material.dart';

class DetailBarangPage extends StatefulWidget {
  final String nama;
  final String kategori;
  final int stok;
  final String imageUrl;

  const DetailBarangPage({
    super.key,
    required this.nama,
    required this.kategori,
    required this.stok,
    required this.imageUrl,
  });

  @override
  State<DetailBarangPage> createState() => _DetailBarangPageState();
}

class _DetailBarangPageState extends State<DetailBarangPage> {
  String? modeTransaksi; // null, 'keluar', atau 'masuk'
  final jumlahController = TextEditingController(text: '1');

  @override
  void dispose() {
    jumlahController.dispose();
    super.dispose();
  }

  int? get _stokAkhir {
    if (modeTransaksi == null) return widget.stok;
    final jumlah = int.tryParse(jumlahController.text.trim());
    if (jumlah == null || jumlah <= 0) return null;
    return modeTransaksi == 'masuk' ? widget.stok + jumlah : widget.stok - jumlah;
  }

  void _simpanPerubahan() {
    final akhir = _stokAkhir;
    if (akhir == null || akhir < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(akhir == null ? 'Masukkan angka minimal 1!' : 'Stok tidak cukup! Sisa stok: ${widget.stok}.'),
        ),
      );
      return;
    }

    if (modeTransaksi != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Menyimpan stok & merekam lokasi GPS...'), duration: Duration(seconds: 2)),
      );
    }
    Navigator.pop(context, akhir);
  }

  Widget _tombolMode(String mode, String label, IconData icon, Color warna) {
    final aktif = modeTransaksi == mode;
    return Expanded(
      child: ElevatedButton.icon(
        onPressed: () => setState(() {
          modeTransaksi = mode;
          jumlahController.text = '1';
        }),
        icon: Icon(icon, color: Colors.white),
        label: Text(label, style: const TextStyle(color: Colors.white)),
        style: ElevatedButton.styleFrom(
          backgroundColor: aktif ? warna : warna.withValues(alpha: 0.85),
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: aktif ? Colors.black87 : Colors.transparent, width: 2),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final akhir = _stokAkhir;
    final isMasuk = modeTransaksi == 'masuk';
    final warnaTema = isMasuk ? Colors.green : Colors.orange;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Detail Barang', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue.shade700,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              widget.imageUrl,
              width: double.infinity,
              height: 220,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 220,
                color: Colors.grey.shade200,
                child: const Center(child: Icon(Icons.water_drop, size: 80, color: Colors.blue)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: Colors.blue.shade100, borderRadius: BorderRadius.circular(8)),
                    child: Text(widget.kategori, style: TextStyle(color: Colors.blue.shade800, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 10),
                  Text(widget.nama, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const Divider(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Status Stok Saat Ini', style: TextStyle(fontSize: 16)),
                      Text('${widget.stok}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.blue)),
                    ],
                  ),
                  const Divider(height: 32),
                  Row(
                    children: [
                      _tombolMode('keluar', 'Barang Keluar', Icons.remove, Colors.orange.shade800),
                      const SizedBox(width: 10),
                      _tombolMode('masuk', 'Barang Masuk', Icons.add, Colors.green.shade800),
                    ],
                  ),
                  if (modeTransaksi != null) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: warnaTema.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: warnaTema, width: 1.5),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isMasuk ? 'Jumlah Barang Masuk (+)' : 'Jumlah Barang Keluar (-)',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: warnaTema.shade800),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: jumlahController,
                            keyboardType: TextInputType.number,
                            autofocus: true,
                            onChanged: (_) => setState(() {}),
                            onSubmitted: (_) => _simpanPerubahan(),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white,
                              hintText: 'Default: 1',
                              prefixIcon: Icon(isMasuk ? Icons.add_circle_outline : Icons.remove_circle_outline, color: warnaTema),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            akhir == null
                                ? 'Masukkan angka minimal 1'
                                : akhir < 0
                                ? 'Stok tidak cukup! Maksimal keluar: ${widget.stok}'
                                : 'Estimasi Stok Akhir: $akhir (${isMasuk ? "+" : "-"}${jumlahController.text})',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: (akhir == null || akhir < 0) ? Colors.red : warnaTema.shade800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20),
        child: ElevatedButton(
          onPressed: _simpanPerubahan,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue.shade700,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text('Simpan Perubahan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
      ),
    );
  }
}