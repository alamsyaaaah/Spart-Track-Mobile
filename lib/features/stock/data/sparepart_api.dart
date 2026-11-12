import '../../../core/network/api_client.dart';
import '../models/sparepart_model.dart';

class SparepartApi {
  static Future<SparepartModel> getSparepartByBarcode(String barcode) async {
    final response = await ApiClient.dio.get(
      '/spareparts/barcode/${Uri.encodeComponent(barcode)}',
    );
    final result = Map<String, dynamic>.from(response.data as Map);

    if (result['success'] != true) {
      throw Exception(
        result['message']?.toString() ?? 'Sparepart tidak ditemukan.',
      );
    }

    return SparepartModel.fromJson(
      Map<String, dynamic>.from(result['data'] as Map),
    );
  }

  static Future<List<SparepartModel>> getSpareparts() async {
    final response = await ApiClient.dio.get('/spareparts');

    if (response.data['success'] != true) {
      throw Exception(
        response.data['message'] ?? 'Gagal mengambil data sparepart',
      );
    }

    final List<dynamic> data = response.data['data'];

    return data
        .map((item) => SparepartModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}
