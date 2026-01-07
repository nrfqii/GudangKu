import 'package:flutter/material.dart';
import '../database_helper.dart';
import '../models/barang.dart';
import '../models/supplier.dart';
import '../models/transaksi_masuk.dart';

class BarangMasukPage extends StatefulWidget {
  @override
  _BarangMasukPageState createState() => _BarangMasukPageState();
}

class _BarangMasukPageState extends State<BarangMasukPage> {
  final DatabaseHelper dbHelper = DatabaseHelper();
  List<Barang> barangList = [];
  List<Supplier> supplierList = [];
  Barang? selectedBarang;
  Supplier? selectedSupplier;
  int jumlah = 0;
  DateTime selectedDate = DateTime.now();

  final TextEditingController barangController = TextEditingController();
  final TextEditingController supplierController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    barangController.dispose();
    supplierController.dispose();
    super.dispose();
  }

  void _loadData() async {
    List<Map<String, dynamic>> barangMaps = await dbHelper.queryAllBarang();
    List<Map<String, dynamic>> supplierMaps = await dbHelper.queryAllSupplier();
    setState(() {
      barangList = barangMaps.map((map) => Barang.fromMap(map)).toList();
      supplierList = supplierMaps.map((map) => Supplier.fromMap(map)).toList();
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  void _showBarangDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Pilih Barang'),
          content: Container(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: barangList.length,
              itemBuilder: (context, index) {
                Barang barang = barangList[index];
                return ListTile(
                  title: Text('${barang.kodeBarang} - ${barang.namaBarang}'),
                  onTap: () {
                    setState(() {
                      selectedBarang = barang;
                      barangController.text =
                          '${barang.kodeBarang} - ${barang.namaBarang}';
                    });
                    Navigator.of(context).pop();
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _showSupplierDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Pilih Supplier'),
          content: Container(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: supplierList.length,
              itemBuilder: (context, index) {
                Supplier supplier = supplierList[index];
                return ListTile(
                  title: Text(supplier.namaSupplier),
                  onTap: () {
                    setState(() {
                      selectedSupplier = supplier;
                      supplierController.text = supplier.namaSupplier;
                    });
                    Navigator.of(context).pop();
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _submit() async {
    if (selectedBarang == null || selectedSupplier == null || jumlah <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Isi semua field dengan benar')));
      return;
    }
    try {
      await dbHelper.updateStokBarang(selectedBarang!.id!, jumlah, true);
      TransaksiMasuk transaksi = TransaksiMasuk(
        barangId: selectedBarang!.id!,
        supplierId: selectedSupplier!.id!,
        jumlah: jumlah,
        tanggal: selectedDate.toIso8601String().split('T')[0],
      );
      await dbHelper.insertTransaksiMasuk(transaksi.toMap());
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Barang masuk berhasil')));
      // Reset form
      setState(() {
        selectedBarang = null;
        selectedSupplier = null;
        jumlah = 0;
        selectedDate = DateTime.now();
        barangController.clear();
        supplierController.clear();
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Barang Masuk'), backgroundColor: Colors.blue),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: barangController,
              decoration: InputDecoration(
                labelText: 'Pilih Barang',
                suffixIcon: Icon(Icons.arrow_drop_down),
              ),
              readOnly: true,
              onTap: _showBarangDialog,
            ),
            TextField(
              controller: supplierController,
              decoration: InputDecoration(
                labelText: 'Pilih Supplier',
                suffixIcon: Icon(Icons.arrow_drop_down),
              ),
              readOnly: true,
              onTap: _showSupplierDialog,
            ),
            TextField(
              decoration: InputDecoration(labelText: 'Jumlah'),
              keyboardType: TextInputType.number,
              onChanged: (value) => jumlah = int.tryParse(value) ?? 0,
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Tanggal: ${selectedDate.toLocal().toString().split(' ')[0]}',
                  ),
                ),
                TextButton(
                  onPressed: () => _selectDate(context),
                  child: Text('Pilih Tanggal'),
                ),
              ],
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submit,
              child: Text('Simpan'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            ),
          ],
        ),
      ),
    );
  }
}
