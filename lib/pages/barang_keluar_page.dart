import 'package:flutter/material.dart';
import '../database_helper.dart';
import '../models/barang.dart';
import '../models/transaksi_keluar.dart';

class BarangKeluarPage extends StatefulWidget {
  @override
  _BarangKeluarPageState createState() => _BarangKeluarPageState();
}

class _BarangKeluarPageState extends State<BarangKeluarPage> {
  final DatabaseHelper dbHelper = DatabaseHelper();
  List<Barang> barangList = [];
  Barang? selectedBarang;
  int jumlah = 0;
  DateTime selectedDate = DateTime.now();

  final TextEditingController barangController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    barangController.dispose();
    super.dispose();
  }

  void _loadData() async {
    List<Map<String, dynamic>> barangMaps = await dbHelper.queryAllBarang();
    setState(() {
      barangList = barangMaps.map((map) => Barang.fromMap(map)).toList();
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
                  title: Text(
                    '${barang.kodeBarang} - ${barang.namaBarang} (Stok: ${barang.stok})',
                  ),
                  onTap: () {
                    setState(() {
                      selectedBarang = barang;
                      barangController.text =
                          '${barang.kodeBarang} - ${barang.namaBarang} (Stok: ${barang.stok})';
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
    if (selectedBarang == null || jumlah <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Isi semua field dengan benar')));
      return;
    }
    try {
      await dbHelper.updateStokBarang(selectedBarang!.id!, jumlah, false);
      TransaksiKeluar transaksi = TransaksiKeluar(
        barangId: selectedBarang!.id!,
        jumlah: jumlah,
        tanggal: selectedDate.toIso8601String().split('T')[0],
      );
      await dbHelper.insertTransaksiKeluar(transaksi.toMap());
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Barang keluar berhasil')));
      // Reset form
      setState(() {
        selectedBarang = null;
        jumlah = 0;
        selectedDate = DateTime.now();
        barangController.clear();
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
      appBar: AppBar(
        title: Text('Barang Keluar'),
        backgroundColor: Colors.blue,
      ),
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
