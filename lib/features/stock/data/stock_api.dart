import '../../../core/network/api_client.dart';
import '../models/stock_model.dart';

class StockApi {
  static Future<List<StockModel>> getStocks() async {
    final response = await ApiClient.dio.get('/stocks');

    if (response.data['success'] != true) {
      throw Exception(
        response.data['message'] ?? 'Gagal mengambil data stok',
      );
    }

    final List<dynamic> data = response.data['data'];

    return data
        .map(
          (item) => StockModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }
}