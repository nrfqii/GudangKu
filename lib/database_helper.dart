import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (kIsWeb) {
      // On web we use SharedPreferences fallback; no sqflite Database is available.
      throw UnsupportedError(
        'Database is not available on web. Use web fallback methods.',
      );
    }

    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final directory = await getApplicationDocumentsDirectory();
    final path = join(directory.path, 'gudangku.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE barang (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kode_barang TEXT NOT NULL,
        nama_barang TEXT NOT NULL,
        stok INTEGER NOT NULL,
        satuan TEXT NOT NULL,
        harga REAL NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE supplier (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_supplier TEXT NOT NULL,
        alamat TEXT NOT NULL,
        no_telp TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE transaksi_masuk (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        barang_id INTEGER NOT NULL,
        supplier_id INTEGER NOT NULL,
        jumlah INTEGER NOT NULL,
        tanggal TEXT NOT NULL,
        FOREIGN KEY (barang_id) REFERENCES barang (id),
        FOREIGN KEY (supplier_id) REFERENCES supplier (id)
      )
    ''');
    await db.execute('''
      CREATE TABLE transaksi_keluar (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        barang_id INTEGER NOT NULL,
        jumlah INTEGER NOT NULL,
        tanggal TEXT NOT NULL,
        FOREIGN KEY (barang_id) REFERENCES barang (id)
      )
    ''');
  }

  // CRUD for barang
  Future<int> insertBarang(Map<String, dynamic> row) async {
    if (kIsWeb) {
      return await _webInsert('barang', row);
    }
    Database db = await database;
    return await db.insert('barang', row);
  }

  Future<List<Map<String, dynamic>>> queryAllBarang() async {
    if (kIsWeb) {
      return await _webQueryAll('barang');
    }
    Database db = await database;
    return await db.query('barang');
  }

  Future<int> updateBarang(int id, Map<String, dynamic> row) async {
    if (kIsWeb) {
      return await _webUpdate('barang', id, row);
    }
    Database db = await database;
    return await db.update('barang', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteBarang(int id) async {
    if (kIsWeb) {
      return await _webDelete('barang', id);
    }
    Database db = await database;
    return await db.delete('barang', where: 'id = ?', whereArgs: [id]);
  }

  // CRUD for supplier
  Future<int> insertSupplier(Map<String, dynamic> row) async {
    if (kIsWeb) {
      return await _webInsert('supplier', row);
    }
    Database db = await database;
    return await db.insert('supplier', row);
  }

  Future<List<Map<String, dynamic>>> queryAllSupplier() async {
    if (kIsWeb) {
      return await _webQueryAll('supplier');
    }
    Database db = await database;
    return await db.query('supplier');
  }

  Future<int> updateSupplier(int id, Map<String, dynamic> row) async {
    if (kIsWeb) {
      return await _webUpdate('supplier', id, row);
    }
    Database db = await database;
    return await db.update('supplier', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteSupplier(int id) async {
    if (kIsWeb) {
      return await _webDelete('supplier', id);
    }
    Database db = await database;
    return await db.delete('supplier', where: 'id = ?', whereArgs: [id]);
  }

  // For transaksi_masuk
  Future<int> insertTransaksiMasuk(Map<String, dynamic> row) async {
    if (kIsWeb) {
      return await _webInsert('transaksi_masuk', row);
    }
    Database db = await database;
    return await db.insert('transaksi_masuk', row);
  }

  Future<List<Map<String, dynamic>>> queryAllTransaksiMasuk() async {
    if (kIsWeb) {
      return await _webQueryAll('transaksi_masuk');
    }
    Database db = await database;
    return await db.query('transaksi_masuk');
  }

  // For transaksi_keluar
  Future<int> insertTransaksiKeluar(Map<String, dynamic> row) async {
    if (kIsWeb) {
      return await _webInsert('transaksi_keluar', row);
    }
    Database db = await database;
    return await db.insert('transaksi_keluar', row);
  }

  Future<List<Map<String, dynamic>>> queryAllTransaksiKeluar() async {
    if (kIsWeb) {
      return await _webQueryAll('transaksi_keluar');
    }
    Database db = await database;
    return await db.query('transaksi_keluar');
  }

  // For stock update
  Future<void> updateStokBarang(int barangId, int jumlah, bool isMasuk) async {
    if (kIsWeb) {
      final items = await _webQueryAll('barang');
      final idx = items.indexWhere((m) => m['id'] == barangId);
      if (idx == -1) return;
      int currentStok = items[idx]['stok'];
      int newStok = isMasuk ? currentStok + jumlah : currentStok - jumlah;
      if (!isMasuk && newStok < 0) throw Exception('Stok tidak cukup');
      items[idx]['stok'] = newStok;
      final prefs = await SharedPreferences.getInstance();
      final key = 'table_barang';
      await prefs.setStringList(key, items.map((m) => jsonEncode(m)).toList());
      return;
    }

    Database db = await database;
    await db.transaction((txn) async {
      List<Map> maps = await txn.query(
        'barang',
        where: 'id = ?',
        whereArgs: [barangId],
      );
      if (maps.isNotEmpty) {
        int currentStok = maps.first['stok'];
        int newStok = isMasuk ? currentStok + jumlah : currentStok - jumlah;
        if (!isMasuk && newStok < 0) throw Exception('Stok tidak cukup');
        await txn.update(
          'barang',
          {'stok': newStok},
          where: 'id = ?',
          whereArgs: [barangId],
        );
      }
    });
  }

  // Web fallback methods using SharedPreferences
  Future<List<Map<String, dynamic>>> _webQueryAll(String table) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'table_$table';
    final list = prefs.getStringList(key) ?? [];
    return list.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
  }

  Future<int> _webInsert(String table, Map<String, dynamic> row) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'table_$table';
    final list = prefs.getStringList(key) ?? [];
    final items = list
        .map((e) => jsonDecode(e) as Map<String, dynamic>)
        .toList();
    int newId = 1;
    if (items.isNotEmpty) {
      newId =
          items.map((e) => e['id'] as int).reduce((a, b) => a > b ? a : b) + 1;
    }
    row['id'] = newId;
    items.add(row);
    await prefs.setStringList(key, items.map((e) => jsonEncode(e)).toList());
    return newId;
  }

  Future<int> _webUpdate(String table, int id, Map<String, dynamic> row) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'table_$table';
    final list = prefs.getStringList(key) ?? [];
    final items = list
        .map((e) => jsonDecode(e) as Map<String, dynamic>)
        .toList();
    final idx = items.indexWhere((e) => e['id'] == id);
    if (idx == -1) return 0;
    row['id'] = id;
    items[idx] = row;
    await prefs.setStringList(key, items.map((e) => jsonEncode(e)).toList());
    return 1;
  }

  Future<int> _webDelete(String table, int id) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'table_$table';
    final list = prefs.getStringList(key) ?? [];
    final items = list
        .map((e) => jsonDecode(e) as Map<String, dynamic>)
        .toList();
    items.removeWhere((e) => e['id'] == id);
    await prefs.setStringList(key, items.map((e) => jsonEncode(e)).toList());
    return 1;
  }
}
