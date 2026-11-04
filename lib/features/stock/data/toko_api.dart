
import '../../../core/network/api_client.dart';
import '../models/toko_model.dart';

class TokoApi {
  static Future<List<TokoModel>> getTokos() async {
    final response = await ApiClient.dio.get('/tokos');

    final List<dynamic> data = response.data['data'];

    return data
        .map((item) => TokoModel.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .toList();
  }
}
