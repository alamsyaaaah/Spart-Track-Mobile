import '../../../core/network/api_client.dart';

class PurchaseApi {
  static Future<int> createPurchase({
    required int storeId,
    required String dateTime,
    required String description,
    required List<Map<String, dynamic>> items,
  }) async {
    final response = await ApiClient.dio.post(
      '/pembelian',
      data: {
        'id_toko': storeId,
        'waktu': dateTime,
        'deskripsi': description,
        'items': items,
      },
    );

    final result = Map<String, dynamic>.from(response.data as Map);
    if (result['success'] != true) {
      throw Exception(
        result['message']?.toString() ?? 'Pembelian gagal disimpan.',
      );
    }

    final data = Map<String, dynamic>.from(result['data'] as Map);
    final id = int.tryParse(data['id'].toString());
    if (id == null) {
      throw const FormatException(
        'Respons server tidak berisi ID pembelian yang valid.',
      );
    }

    return id;
  }
}
