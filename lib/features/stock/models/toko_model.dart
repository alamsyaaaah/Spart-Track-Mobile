
class TokoModel {
  final int id;
  final String alamat;

  const TokoModel({
    required this.id,
    required this.alamat,
  });

  factory TokoModel.fromJson(Map<String, dynamic> json) {
    return TokoModel(
      id: int.parse(json['id'].toString()),
      alamat: json['alamat']?.toString() ?? '',
    );
  }
}
