import 'package:flutter/material.dart';
import '../database_helper.dart';
import '../models/supplier.dart';

class SupplierPage extends StatefulWidget {
  @override
  _SupplierPageState createState() => _SupplierPageState();
}

class _SupplierPageState extends State<SupplierPage> {
  final DatabaseHelper dbHelper = DatabaseHelper();
  List<Supplier> supplierList = [];

  @override
  void initState() {
    super.initState();
    _loadSupplier();
  }

  void _loadSupplier() async {
    List<Map<String, dynamic>> maps = await dbHelper.queryAllSupplier();
    setState(() {
      supplierList = maps.map((map) => Supplier.fromMap(map)).toList();
    });
  }

  void _addSupplier(Supplier supplier) async {
    await dbHelper.insertSupplier(supplier.toMap());
    _loadSupplier();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Supplier ditambahkan')));
  }

  void _updateSupplier(int id, Supplier supplier) async {
    await dbHelper.updateSupplier(id, supplier.toMap());
    _loadSupplier();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Supplier diupdate')));
  }

  void _deleteSupplier(int id) async {
    await dbHelper.deleteSupplier(id);
    _loadSupplier();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Supplier dihapus')));
  }

  void _showForm({Supplier? supplier}) {
    final _formKey = GlobalKey<FormState>();
    String nama = supplier?.namaSupplier ?? '';
    String alamat = supplier?.alamat ?? '';
    String noTelp = supplier?.noTelp ?? '';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(supplier == null ? 'Tambah Supplier' : 'Edit Supplier'),
          content: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  TextFormField(
                    decoration: InputDecoration(labelText: 'Nama Supplier'),
                    initialValue: nama,
                    validator: (value) => value!.isEmpty ? 'Required' : null,
                    onSaved: (value) => nama = value!,
                  ),
                  TextFormField(
                    decoration: InputDecoration(labelText: 'Alamat'),
                    initialValue: alamat,
                    validator: (value) => value!.isEmpty ? 'Required' : null,
                    onSaved: (value) => alamat = value!,
                  ),
                  TextFormField(
                    decoration: InputDecoration(labelText: 'No Telp'),
                    initialValue: noTelp,
                    validator: (value) => value!.isEmpty ? 'Required' : null,
                    onSaved: (value) => noTelp = value!,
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
                  Supplier newSupplier = Supplier(
                    id: supplier?.id,
                    namaSupplier: nama,
                    alamat: alamat,
                    noTelp: noTelp,
                  );
                  if (supplier == null) {
                    _addSupplier(newSupplier);
                  } else {
                    _updateSupplier(supplier.id!, newSupplier);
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
      appBar: AppBar(title: Text('Supplier'), backgroundColor: Colors.blue),
      body: supplierList.isEmpty
          ? Center(child: Text('Tidak ada supplier'))
          : ListView.builder(
              itemCount: supplierList.length,
              itemBuilder: (context, index) {
                Supplier supplier = supplierList[index];
                return Card(
                  margin: EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(supplier.namaSupplier),
                    subtitle: Text(
                      'Alamat: ${supplier.alamat}\nTelp: ${supplier.noTelp}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showForm(supplier: supplier),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteSupplier(supplier.id!),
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
