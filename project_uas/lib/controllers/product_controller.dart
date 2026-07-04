import '../models/product.dart';
import '../services/firebase_service.dart';
import '../services/api_service.dart';

class ProductController {
  final FirebaseService _firebaseService;
  final ApiService _apiService;

  ProductController({
    FirebaseService? firebaseService,
    ApiService? apiService,
  })  : _firebaseService = firebaseService ?? FirebaseService(),
        _apiService = apiService ?? ApiService();

  Future<void> postProduct(Product product) {
    return _firebaseService.addProduct(product);
  }
  Stream<List<Product>> watchPostedProducts() {
    return _firebaseService.streamProducts();
  }

  Future<void> deleteProduct(String id) {
    return _firebaseService.deleteProduct(id);
  }

  /// Ambil rekomendasi produk dari API eksternal.
  Future<List<Product>> fetchTrendingProducts() {
    return _apiService.fetchProducts(limit: 8);
  }
}
