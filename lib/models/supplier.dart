class Supplier {
  int? id;
  String namaSupplier;
  String alamat;
  String noTelp;

  Supplier({
    this.id,
    required this.namaSupplier,
    required this.alamat,
    required this.noTelp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama_supplier': namaSupplier,
      'alamat': alamat,
      'no_telp': noTelp,
    };
  }

  factory Supplier.fromMap(Map<String, dynamic> map) {
    return Supplier(
      id: map['id'],
      namaSupplier: map['nama_supplier'],
      alamat: map['alamat'],
      noTelp: map['no_telp'],
    );
  }
}
