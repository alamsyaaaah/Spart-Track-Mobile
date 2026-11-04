class SparepartModel {
  final int id;
  final String? barcode;
  final String nama;
  final String? deskripsi;
  final String? warna;
  final double harga;
  final String? merk;

  const SparepartModel({
    required this.id,
    this.barcode,
    required this.nama,
    this.deskripsi,
    this.warna,
    required this.harga,
    this.merk,
  });

  factory SparepartModel.fromJson(Map<String, dynamic> json) {
    return SparepartModel(
      id: int.parse(json['id'].toString()),
      barcode: json['barcode']?.toString(),
      nama: json['nama']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString(),
      warna: json['warna']?.toString(),
      harga: double.tryParse(json['harga'].toString()) ?? 0,
      merk: json['merk']?.toString(),
    );
  }
}