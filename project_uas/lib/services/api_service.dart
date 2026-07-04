import 'package:dio/dio.dart';
import '../models/product.dart';

class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://fakestoreapi.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<List<Product>> fetchProducts({int limit = 8}) async {
    try {
      final response = await _dio.get('/products', queryParameters: {
        'limit': limit,
      });

      final List<dynamic> jsonList = response.data as List<dynamic>;

      return jsonList
          .map((json) => Product.fromApiJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception('Gagal mengambil data dari API: ${e.message}');
    }
  }

  Future<List<Product>> fetchProductsByCategory(String apiCategory) async {
    try {
      final response = await _dio.get('/products/category/$apiCategory');
      final List<dynamic> jsonList = response.data as List<dynamic>;
      return jsonList
          .map((json) => Product.fromApiJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception('Gagal mengambil data kategori: ${e.message}');
    }
  }
}
