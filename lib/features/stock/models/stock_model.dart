class StockModel {
  final int id;
  final int idSparepart;
  final int idToko;
  final int jumlahSisa;
  final int? idRak;

  final String? barcode;
  final String nama;
  final String? deskripsi;
  final String? warna;
  final double harga;
  final String? merk;
  final String alamat;

  const StockModel({
    required this.id,
    required this.idSparepart,
    required this.idToko,
    required this.jumlahSisa,
    this.idRak,
    this.barcode,
    required this.nama,
    this.deskripsi,
    this.warna,
    required this.harga,
    this.merk,
    required this.alamat,
  });

  factory StockModel.fromJson(Map<String, dynamic> json) {
    return StockModel(
      id: int.parse(json['id'].toString()),
      idSparepart: int.parse(json['id_sparepart'].toString()),
      idToko: int.parse(json['id_toko'].toString()),
      jumlahSisa: int.parse(json['jumlah_sisa'].toString()),
      idRak: json['id_rak'] == null
          ? null
          : int.tryParse(json['id_rak'].toString()),
      barcode: json['barcode']?.toString(),
      nama: json['nama']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString(),
      warna: json['warna']?.toString(),
      harga: double.tryParse(json['harga'].toString()) ?? 0,
      merk: json['merk']?.toString(),
      alamat: json['alamat']?.toString() ?? '',
    );
  }
}