import 'package:flutter/material.dart';
import '../models/mahasiswa.dart';
import '../services/api_services.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final nimController = TextEditingController();
  final namaController = TextEditingController();

  List<Mahasiswa> mahasiswaList = [];

  bool isLoading = true;
  bool isEdit = false;
  int? selectedId;

  @override
  void initState() {
    super.initState();
    getData();
  }

  Future<void> getData() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    try {
      mahasiswaList = await ApiService.getMahasiswa();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }

    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  //tambah data mahasiswa
  Future<void> tambahData() async {
    // Validasi input
    if (nimController.text.isEmpty || namaController.text.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data wajib diisi')));
      return;
    }

    //ini edit mode
    if (isEdit) {
      bool success = await ApiService.updateMahasiswa(
        id: selectedId!,
        nim: nimController.text,
        nama: namaController.text,
      );

      if (success) {
        setState(() {
          isEdit = false;
          selectedId = null;
        });
        nimController.clear();
        namaController.clear();
        getData();

        if (!mounted) return;
        //pesan
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Data berhasil diupdate')));
      }
      return;
    }

    bool success = await ApiService.tambahMahasiswa(
      nim: nimController.text,
      nama: namaController.text,
    );

    if (success) {
      nimController.clear();
      namaController.clear();

      await getData();

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data berhasil disimpan')));
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Gagal menyimpan data')));
    }
  }

  // ini untuk hapus data
  Future<void> hapusData(int id) async {
    bool success = await ApiService.deleteMahasiswa(id: id);

    if (success) {
      await getData();

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data berhasil dihapus')));
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Gagal menghapus data')));
    }
  }

  //ini alert dialog untuk konfirmasi hapus data
  void konfirmasiHapus(int id) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Konfirmasi'),
          content: const Text('Apakah Anda yakin ingin menghapus data ini?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                hapusData(id);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  void editData(Mahasiswa data) {
    setState(() {
      isEdit = true;
      selectedId = data.id;
    });
    nimController.text = data.nim;
    namaController.text = data.nama;
  }

  //ini untuk tampilan/design

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('REST API FLUTTER')),
      body: RefreshIndicator(
        onRefresh: getData,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              //text input nim
              TextField(
                controller: nimController,
                decoration: const InputDecoration(
                  labelText: 'NIM',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                //text input nama
                controller: namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              //tombol simpan
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: tambahData,
                  child: Text(isEdit ? 'Update' : 'Simpan'),
                ),
              ),

              const SizedBox(height: 20),
              //list
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        itemCount: mahasiswaList.length,
                        itemBuilder: (context, index) {
                          final data = mahasiswaList[index];
                          // tampilan card
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(child: Text('${data.id}')),
                              title: Text(data.nama),
                              subtitle: Text(data.nim),
                              //disini tambah icon dalam card
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () {
                                      editData(data);
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete),
                                    onPressed: () {
                                      konfirmasiHapus(data.id);
                                    },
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
        ),
      ),
    );
  }
}
