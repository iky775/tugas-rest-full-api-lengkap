import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(
    const MaterialApp(debugShowCheckedModeBanner: false, home: HalamanProduk()),
  );
}

class HalamanProduk extends StatefulWidget {
  const HalamanProduk({super.key});

  @override
  State<HalamanProduk> createState() => _HalamanProdukState();
}

class _HalamanProdukState extends State<HalamanProduk> {
  String url = 'http://localhost/toko/api_produk.php';

  List listProduk = [];
  bool isLoading = true;

  TextEditingController namaController = TextEditingController();
  TextEditingController hargaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ambilData();
  }

  Future<void> _ambilData() async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          listProduk = data;
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error loading data: $e");
    }
  }

  Future<void> _simpanData() async {
    try {
      final response = await http.post(
        Uri.parse(url),
        body: jsonEncode({
          "nama": namaController.text,
          "harga": hargaController.text,
        }),
      );

      if (response.statusCode == 200) {
        Navigator.pop(context);
        _ambilData();
        print("Berhasil Simpan");
      }
    } catch (e) {
      print("Error simpan: $e");
    }
  }

  Future<void> _editData(String id) async {
    try {
      final response = await http.put(
        Uri.parse(url),
        body: jsonEncode({
          "id": id,
          "nama": namaController.text,
          "harga": hargaController.text,
        }),
      );

      if (response.statusCode == 200) {
        Navigator.pop(context);
        _ambilData();
        print("Berhasil Edit");
      }
    } catch (e) {
      print("Error edit: $e");
    }
  }

  Future<void> _hapusData(String id) async {
    try {
      final response = await http.delete(Uri.parse("$url?id=$id"));

      if (response.statusCode == 200) {
        _ambilData();
        print("Berhasil Hapus");
      }
    } catch (e) {
      print("Error hapus: $e");
    }
  }

  void _tampilkanForm({Map? data}) {
    if (data != null) {
      namaController.text = data['nama'];
      hargaController.text = data['harga'];
    } else {
      namaController.clear();
      hargaController.clear();
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(data == null ? "Tambah Produk" : "Edit Produk"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: namaController,
                decoration: const InputDecoration(labelText: "Nama Produk"),
              ),
              TextField(
                controller: hargaController,
                decoration: const InputDecoration(labelText: "Harga"),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () {
                if (data == null) {
                  _simpanData();
                } else {
                  _editData(data['id']);
                }
              },
              child: Text(data == null ? "Simpan" : "Update"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Toko CRUD Lengkap")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: listProduk.length,
              itemBuilder: (context, index) {
                final item = listProduk[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(
                      item['nama'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text("Rp ${item['harga']}"),

                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _tampilkanForm(data: item),
                        ),

                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text("Hapus?"),
                                content: const Text(
                                  "Yakin mau hapus data ini?",
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text("Batal"),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      _hapusData(item['id']);
                                    },
                                    child: const Text("Hapus"),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _tampilkanForm(data: null),
        child: const Icon(Icons.add),
      ),
    );
  }
}
