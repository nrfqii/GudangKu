class TransaksiKeluar {
  int? id;
  int barangId;
  int jumlah;
  String tanggal;

  TransaksiKeluar({
    this.id,
    required this.barangId,
    required this.jumlah,
    required this.tanggal,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'barang_id': barangId,
      'jumlah': jumlah,
      'tanggal': tanggal,
    };
  }

  factory TransaksiKeluar.fromMap(Map<String, dynamic> map) {
    return TransaksiKeluar(
      id: map['id'],
      barangId: map['barang_id'],
      jumlah: map['jumlah'],
      tanggal: map['tanggal'],
    );
  }
}
