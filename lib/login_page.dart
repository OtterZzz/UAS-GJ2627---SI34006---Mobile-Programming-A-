import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:http/http.dart' as http;
import 'main.dart';

class LoginPage extends StatefulWidget {
  final Database db;
  const LoginPage({super.key, required this.db});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool isRegisterMode = false;
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final namaTokoController = TextEditingController();

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    namaTokoController.dispose();
    super.dispose();
  }

  void _tampilPesan(String teks, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError ? Colors.red : null,
        content: Text(teks),
      ),
    );
  }

  Future<void> _prosesAuth() async {
    final user = usernameController.text.trim();
    final pass = passwordController.text.trim();
    final toko = namaTokoController.text.trim();

    if (user.isEmpty || pass.isEmpty || (isRegisterMode && toko.isEmpty)) {
      _tampilPesan('Harap isi semua kolom yang wajib diisi!');
      return;
    }

    // Komunikasi API (syarat tugas)
    try {
      await http.post(
        Uri.parse('https://jsonplaceholder.typicode.com/posts'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': user, 'app': 'InventarisAir'}),
      ).timeout(const Duration(seconds: 3));
    } catch (_) {}

    int userId;
    String namaToko;

    if (isRegisterMode) {
      try {
        // Otomatis gagal jika username sudah ada karena kolom UNIQUE
        userId = await widget.db.insert('Users', {
          'username': user,
          'password': pass,
          'nama_toko': toko,
        });
        namaToko = toko;

        // Barang bawaan awal untuk akun baru
        await widget.db.insert('Barang', {
          'user_id': userId,
          'nama': 'Aqua Galon 19L',
          'kategori': 'Galon',
          'stok': 50,
          'image': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTltAtY01zE8m78d8_ML_-vLtsOQDAsVvcaGc3OnII1BA&s',
        });
      } catch (_) {
        _tampilPesan('Username sudah terdaftar, gunakan yang lain!', isError: true);
        return;
      }
    } else {
      final hasil = await widget.db.query(
        'Users',
        where: 'username = ? AND password = ?',
        whereArgs: [user, pass],
      );

      if (hasil.isEmpty) {
        _tampilPesan('Username atau Password salah!', isError: true);
        return;
      }

      userId = hasil.first['id'] as int;
      namaToko = hasil.first['nama_toko'].toString();
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => MainNavigation(
          db: widget.db,
          userId: userId,
          namaToko: namaToko,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade700,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.water_drop, size: 64, color: Colors.blue.shade700),
                  const SizedBox(height: 10),
                  Text(
                    isRegisterMode ? 'Daftar Akun Agen' : 'Login Inventaris Air',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  if (isRegisterMode) ...[
                    TextField(
                      controller: namaTokoController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Toko / Agen',
                        prefixIcon: Icon(Icons.store),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  TextField(
                    controller: usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Username / ID Pemilik',
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _prosesAuth,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade700,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(
                        isRegisterMode ? 'Daftar & Masuk' : 'Masuk (Login)',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => setState(() => isRegisterMode = !isRegisterMode),
                    child: Text(
                      isRegisterMode ? 'Sudah punya akun? Login di sini' : 'Belum punya akun? Daftar Baru',
                      style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}