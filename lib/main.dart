import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:geolocator/geolocator.dart';

import 'login_page.dart';
import 'dashboard_page.dart';
import 'daftar_barang_page.dart';
import 'riwayat_page.dart';
import 'help_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final path = p.join(await getDatabasesPath(), 'inventaris_air_v2.db');

  final db = await openDatabase(
    path,
    version: 1,
    onCreate: (db, version) async {
      await db.execute('CREATE TABLE Users (id INTEGER PRIMARY KEY AUTOINCREMENT, username TEXT UNIQUE, password TEXT, nama_toko TEXT)');
      await db.execute('CREATE TABLE Barang (id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER, nama TEXT, kategori TEXT, stok INTEGER, image TEXT)');
      await db.execute('CREATE TABLE Riwayat (id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER, tipe TEXT, barang TEXT, jumlah TEXT, waktu TEXT, lokasi TEXT, isMasuk INTEGER)');
    },
  );

  runApp(MaterialApp(
    title: 'Inventaris Air Mineral',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(scaffoldBackgroundColor: Colors.grey.shade100),
    home: LoginPage(db: db),
  ));
}

class MainNavigation extends StatefulWidget {
  final Database db;
  final int userId;
  final String namaToko;

  const MainNavigation({super.key, required this.db, required this.userId, required this.namaToko});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;
  List daftarBarang = [];
  List riwayatTransaksi = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final barang = await widget.db.query('Barang', where: 'user_id = ?', whereArgs: [widget.userId]);
    final riwayat = await widget.db.query('Riwayat', where: 'user_id = ?', whereArgs: [widget.userId], orderBy: 'id DESC');
    if (!mounted) return;
    setState(() {
      daftarBarang = barang;
      riwayatTransaksi = riwayat;
    });
  }

  Future<String> getLokasiSekarang() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return 'GPS Nonaktif';
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) return 'Izin Lokasi Ditolak';

      final pos = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium));
      return 'Lat: ${pos.latitude.toStringAsFixed(4)}, Lng: ${pos.longitude.toStringAsFixed(4)}';
    } catch (_) {
      return 'Lokasi Gudang Utama';
    }
  }

  Future<void> simpanBarang(BuildContext context, {int? id}) async {
    final dataLama = id == null ? null : daftarBarang.firstWhere((item) => item['id'] == id);
    final namaCtrl = TextEditingController(text: dataLama?['nama']?.toString() ?? '');
    final kategoriCtrl = TextEditingController(text: dataLama?['kategori']?.toString() ?? '');
    final stokCtrl = TextEditingController(text: dataLama?['stok']?.toString() ?? '');
    final imageCtrl = TextEditingController(text: dataLama?['image']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(id == null ? 'Tambah Barang' : 'Edit Barang'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: namaCtrl, decoration: const InputDecoration(labelText: 'Nama Barang')),
              TextField(controller: kategoriCtrl, decoration: const InputDecoration(labelText: 'Kategori (Galon/Botol/Gelas)')),
              TextField(controller: stokCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stok')),
              TextField(controller: imageCtrl, decoration: const InputDecoration(labelText: 'URL Gambar (Opsional)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogCtx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final nama = namaCtrl.text.trim();
              final kategori = kategoriCtrl.text.trim();
              final stok = int.tryParse(stokCtrl.text.trim());
              if (nama.isEmpty || kategori.isEmpty || stok == null) return;

              final data = {
                'user_id': widget.userId,
                'nama': nama,
                'kategori': kategori,
                'stok': stok,
                'image': imageCtrl.text.trim().isEmpty
                    ? 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTltAtY01zE8m78d8_ML_-vLtsOQDAsVvcaGc3OnII1BA&s'
                    : imageCtrl.text.trim(),
              };

              if (id == null) {
                await widget.db.insert('Barang', data);
              } else {
                await widget.db.update('Barang', data, where: 'id = ? AND user_id = ?', whereArgs: [id, widget.userId]);
              }

              if (dialogCtx.mounted) Navigator.pop(dialogCtx);
              await loadData();
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> hapusBarang(int id) async {
    await widget.db.delete('Barang', where: 'id = ? AND user_id = ?', whereArgs: [id, widget.userId]);
    await loadData();
  }

  Future<void> updateStokDanRiwayat(Map barang, int stokBaru) async {
    final selisih = stokBaru - (barang['stok'] as int);
    if (selisih == 0) return;

    final lokasi = await getLokasiSekarang();
    final now = DateTime.now();
    final waktu = '${now.day}/${now.month}/${now.year}, ${now.hour}:${now.minute.toString().padLeft(2, '0')}';

    await widget.db.update('Barang', {'stok': stokBaru}, where: 'id = ? AND user_id = ?', whereArgs: [barang['id'], widget.userId]);
    await widget.db.insert('Riwayat', {
      'user_id': widget.userId,
      'tipe': selisih > 0 ? 'Barang Masuk' : 'Barang Keluar',
      'barang': barang['nama'],
      'jumlah': selisih > 0 ? '+$selisih' : '$selisih',
      'waktu': waktu,
      'lokasi': lokasi,
      'isMasuk': selisih > 0 ? 1 : 0,
    });
    await loadData();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(
        daftarBarang: daftarBarang,
        riwayat: riwayatTransaksi,
        namaToko: widget.namaToko,
        onLogout: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginPage(db: widget.db))),
      ),
      DaftarBarangPage(
        daftarBarang: daftarBarang,
        onUpdateStok: updateStokDanRiwayat,
        onSimpanBarang: simpanBarang,
        onHapusBarang: hapusBarang,
      ),
      RiwayatPage(riwayat: riwayatTransaksi),
      const HelpPage(),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue.shade700,
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2), label: 'Barang'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Riwayat'),
          BottomNavigationBarItem(icon: Icon(Icons.help_outline), label: 'Help'),
        ],
      ),
    );
  }
}