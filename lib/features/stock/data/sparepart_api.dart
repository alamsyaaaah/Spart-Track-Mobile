import '../../../core/network/api_client.dart';
import '../models/sparepart_model.dart';

class SparepartApi {
  static Future<List<SparepartModel>> getSpareparts() async {
    final response = await ApiClient.dio.get('/spareparts');

    if (response.data['success'] != true) {
      throw Exception(
        response.data['message'] ?? 'Gagal mengambil data sparepart',
      );
    }

    final List<dynamic> data = response.data['data'];

    return data
        .map(
          (item) => SparepartModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }
}