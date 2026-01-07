class Barang {
  int? id;
  String kodeBarang;
  String namaBarang;
  int stok;
  String satuan;
  double harga;

  Barang({
    this.id,
    required this.kodeBarang,
    required this.namaBarang,
    required this.stok,
    required this.satuan,
    required this.harga,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kode_barang': kodeBarang,
      'nama_barang': namaBarang,
      'stok': stok,
      'satuan': satuan,
      'harga': harga,
    };
  }

  factory Barang.fromMap(Map<String, dynamic> map) {
    return Barang(
      id: map['id'],
      kodeBarang: map['kode_barang'],
      namaBarang: map['nama_barang'],
      stok: map['stok'],
      satuan: map['satuan'],
      harga: map['harga'],
    );
  }
}
