class TransaksiMasuk {
  int? id;
  int barangId;
  int supplierId;
  int jumlah;
  String tanggal;

  TransaksiMasuk({
    this.id,
    required this.barangId,
    required this.supplierId,
    required this.jumlah,
    required this.tanggal,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'barang_id': barangId,
      'supplier_id': supplierId,
      'jumlah': jumlah,
      'tanggal': tanggal,
    };
  }

  factory TransaksiMasuk.fromMap(Map<String, dynamic> map) {
    return TransaksiMasuk(
      id: map['id'],
      barangId: map['barang_id'],
      supplierId: map['supplier_id'],
      jumlah: map['jumlah'],
      tanggal: map['tanggal'],
    );
  }
}
