import 'package:flutter/material.dart';
import 'dashboard_page.dart';
import 'daftar_barang_page.dart';
import 'riwayat_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inventaris Air Mineral',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.grey.shade100,
      ),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  List<Map<String, dynamic>> daftarBarang = [
    {
      'nama': 'Aqua Galon 19L',
      'kategori': 'Galon',
      'stok': 150,
      'image': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTltAtY01zE8m78d8_ML_-vLtsOQDAsVvcaGc3OnII1BA&s'
    },
    {
      'nama': 'Le Minerale 600ml',
      'kategori': 'Botol',
      'stok': 800,
      'image': 'https://i.gojekapi.com/darkroom/gomart-public-production/v2/images/public/images/20feda18-d865-418f-9033-5e01a52c3169_Le-Minerale-600-ml.png'
    },
    {
      'nama': 'VIT Gelas 220ml',
      'kategori': 'Gelas',
      'stok': 15,
      'image': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS40UWzJPA_RAwIy8SJzBA2xag5fRUV4dwuqBhnQLHnFw&s=10'
    },
    {
      'nama': 'AQUA 600ml',
      'kategori': 'Botol',
      'stok': 30,
      'image': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSyKsFWW3blGFPF9O0PV4Z90ih6zJFLzNCWaJGiOYVjVEtrCNq7DgZfXWk&s=10'
    },
  ];

  List<Map<String, dynamic>> riwayatTransaksi = [];

  void _updateStokDanRiwayat(int index, int stokBaru) {
    int stokLama = daftarBarang[index]['stok'];
    int selisih = stokBaru - stokLama;

    if (selisih != 0) {
      setState(() {
        daftarBarang[index]['stok'] = stokBaru;

        DateTime now = DateTime.now();
        String waktu = "${now.day}/${now.month}/${now.year}, ${now.hour}:${now.minute}";

        riwayatTransaksi.insert(0, {
          'tipe': selisih > 0 ? 'Barang Masuk' : 'Barang Keluar',
          'barang': daftarBarang[index]['nama'],
          'jumlah': selisih > 0 ? '+$selisih' : '$selisih',
          'waktu': waktu,
          'color': selisih > 0 ? Colors.green : Colors.orange,
        });
      });
    }
  }

  Widget _buildCurrentPage() {
    switch (_selectedIndex) {
      case 0:
        return DashboardPage(daftarBarang: daftarBarang, riwayat: riwayatTransaksi);
      case 1:
        return DaftarBarangPage(
          daftarBarang: daftarBarang,
          onUpdateStok: _updateStokDanRiwayat,
        );
      case 2:
        return RiwayatPage(riwayat: riwayatTransaksi);
      default:
        return DashboardPage(daftarBarang: daftarBarang, riwayat: riwayatTransaksi);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildCurrentPage(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue.shade700,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2), label: 'Barang'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Riwayat'),
        ],
      ),
    );
  }
}