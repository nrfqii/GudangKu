import 'package:flutter/material.dart';
import '../database_helper.dart';
import '../models/barang.dart';

class BarangPage extends StatefulWidget {
  @override
  _BarangPageState createState() => _BarangPageState();
}

class _BarangPageState extends State<BarangPage> {
  final DatabaseHelper dbHelper = DatabaseHelper();
  List<Barang> barangList = [];

  @override
  void initState() {
    super.initState();
    _loadBarang();
  }

  void _loadBarang() async {
    List<Map<String, dynamic>> maps = await dbHelper.queryAllBarang();
    setState(() {
      barangList = maps.map((map) => Barang.fromMap(map)).toList();
    });
  }

  void _addBarang(Barang barang) async {
    try {
      await dbHelper.insertBarang(barang.toMap());
      _loadBarang();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Barang ditambahkan')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error menambah barang: $e')));
    }
  }

  void _updateBarang(int id, Barang barang) async {
    await dbHelper.updateBarang(id, barang.toMap());
    _loadBarang();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Barang diupdate')));
  }

  void _deleteBarang(int id) async {
    await dbHelper.deleteBarang(id);
    _loadBarang();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Barang dihapus')));
  }

  void _showForm({Barang? barang}) {
    final _formKey = GlobalKey<FormState>();
    String kode = barang?.kodeBarang ?? '';
    String nama = barang?.namaBarang ?? '';
    String stokStr = barang?.stok.toString() ?? '0';
    String satuan = barang?.satuan ?? '';
    String hargaStr = barang?.harga.toString() ?? '0.0';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(barang == null ? 'Tambah Barang' : 'Edit Barang'),
          content: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  TextFormField(
                    decoration: InputDecoration(labelText: 'Kode Barang'),
                    initialValue: kode,
                    validator: (value) => value!.isEmpty ? 'Required' : null,
                    onSaved: (value) => kode = value!,
                  ),
                  TextFormField(
                    decoration: InputDecoration(labelText: 'Nama Barang'),
                    initialValue: nama,
                    validator: (value) => value!.isEmpty ? 'Required' : null,
                    onSaved: (value) => nama = value!,
                  ),
                  TextFormField(
                    decoration: InputDecoration(labelText: 'Stok'),
                    initialValue: stokStr,
                    keyboardType: TextInputType.number,
                    validator: (value) =>
                        int.tryParse(value!) == null ? 'Invalid number' : null,
                    onSaved: (value) => stokStr = value!,
                  ),
                  TextFormField(
                    decoration: InputDecoration(labelText: 'Satuan'),
                    initialValue: satuan,
                    validator: (value) => value!.isEmpty ? 'Required' : null,
                    onSaved: (value) => satuan = value!,
                  ),
                  TextFormField(
                    decoration: InputDecoration(labelText: 'Harga'),
                    initialValue: hargaStr,
                    keyboardType: TextInputType.number,
                    validator: (value) => double.tryParse(value!) == null
                        ? 'Invalid number'
                        : null,
                    onSaved: (value) => hargaStr = value!,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  _formKey.currentState!.save();
                  Barang newBarang = Barang(
                    id: barang?.id,
                    kodeBarang: kode,
                    namaBarang: nama,
                    stok: int.parse(stokStr),
                    satuan: satuan,
                    harga: double.parse(hargaStr),
                  );
                  if (barang == null) {
                    _addBarang(newBarang);
                  } else {
                    _updateBarang(barang.id!, newBarang);
                  }
                  Navigator.pop(context);
                }
              },
              child: Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Barang'), backgroundColor: Colors.blue),
      body: barangList.isEmpty
          ? Center(child: Text('Tidak ada barang'))
          : ListView.builder(
              itemCount: barangList.length,
              itemBuilder: (context, index) {
                Barang barang = barangList[index];
                return Card(
                  margin: EdgeInsets.all(8),
                  child: ListTile(
                    title: Text('${barang.kodeBarang} - ${barang.namaBarang}'),
                    subtitle: Text(
                      'Stok: ${barang.stok} ${barang.satuan}\nHarga: Rp ${barang.harga}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showForm(barang: barang),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteBarang(barang.id!),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        onPressed: () => _showForm(),
        child: Icon(Icons.add),
      ),
    );
  }
}

