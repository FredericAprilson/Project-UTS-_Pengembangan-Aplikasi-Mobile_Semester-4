import 'dart:async';
import 'package:flutter/material.dart';
import 'product.dart';
import '../controllers/auth_controller.dart';
import '../controllers/product_controller.dart';
import '../controllers/cart_controller.dart';

class UserData {
  final String name;
  final String email;
  final String phone;

  const UserData({
    required this.name,
    required this.email,
    required this.phone,
  });
}

class CartItem {
  final Product product;
  final DateTime addedAt;
  CartItem({required this.product, required this.addedAt});
}

class OrderItem {
  final Product product;
  final DateTime orderedAt;
  String status;

  OrderItem({
    required this.product,
    required this.orderedAt,
    this.status = 'Menunggu Konfirmasi',
  });
}

class ChatThread {
  final String sellerName;
  final String productName;
  final Product product;
  final List<ChatMessage> messages;
  DateTime lastMessageAt;

  ChatThread({
    required this.sellerName,
    required this.productName,
    required this.product,
    required this.messages,
    required this.lastMessageAt,
  });
}

class ChatMessage {
  final String text;
  final bool isMe;
  final String time;
  ChatMessage({required this.text, required this.isMe, required this.time});
}

/// AppStateData adalah "otak" aplikasi (Model utama yang di-provide lewat
/// package provider). Ini bukan lagi sekadar penyimpan data di memory saja
/// -- sekarang dia mendelegasikan pekerjaan berat ke Controller:
///
///   View (screens/*)  --->  AppStateData  --->  Controller (controllers/*)  --->  Service (services/*)
///
/// - AuthController    -> FirebaseAuth (login/register/logout) + SharedPreferences (sesi)
/// - ProductController -> Firestore (barang yang diposting, realtime) + API eksternal (rekomendasi)
/// - CartController     -> SQLite (riwayat pesanan, permanen)
class AppStateData extends ChangeNotifier {
  AppStateData({
    AuthController? authController,
    ProductController? productController,
    CartController? cartController,
  })  : _authController = authController ?? AuthController(),
        _productController = productController ?? ProductController(),
        _cartController = cartController ?? CartController() {
    _init();
  }

  final AuthController _authController;
  final ProductController _productController;
  final CartController _cartController;

  StreamSubscription<List<Product>>? _postedProductsSub;

  bool isRestoringSession = true;
  bool isLoadingTrending = false;
  String? trendingError;

  Future<void> _init() async {
    // 1. Coba pulihkan sesi login dari SharedPreferences.
    await _restoreSession();
    // 2. Pulihkan riwayat pesanan dari SQLite.
    await _loadOrdersFromDb();
    // 3. Mulai dengarkan perubahan barang yang diposting secara realtime
    //    lewat Firestore.
    _listenToPostedProducts();
    // 4. Ambil data rekomendasi dari API eksternal.
    await fetchTrendingProducts();
  }

  // ---------------- AUTH ----------------
  UserData? _currentUser;
  UserData? get currentUser => _currentUser;

  Future<void> _restoreSession() async {
    try {
      final user = await _authController.restoreSession();
      _currentUser = user;
    } catch (_) {
      _currentUser = null;
    }
    isRestoringSession = false;
    notifyListeners();
  }

  /// Login sungguhan lewat Firebase Auth. Melempar Exception kalau gagal
  /// (misal password salah / email tidak terdaftar) -- ditangkap di UI
  /// (login_screen) untuk ditampilkan sebagai pesan error.
  Future<void> login(String email, String password) async {
    final user = await _authController.login(email, password);
    _currentUser = user;
    notifyListeners();
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    final user = await _authController.register(
      name: name,
      email: email,
      password: password,
      phone: phone,
    );
    _currentUser = user;
    notifyListeners();
  }

  Future<void> logout() async {
    await _authController.logout();
    _currentUser = null;
    _cartItems.clear();
    _orders.clear();
    _chatThreads.clear();
    notifyListeners();
  }

  // ---------------- CART (tetap di memory, wajar utk keranjang sementara) ----------------
  final List<CartItem> _cartItems = [];
  List<CartItem> get cartItems => List.unmodifiable(_cartItems);
  int get cartCount => _cartItems.length;

  bool isInCart(String productId) =>
      _cartItems.any((c) => c.product.id == productId);

  void addToCart(Product product) {
    if (!isInCart(product.id)) {
      _cartItems.add(CartItem(product: product, addedAt: DateTime.now()));
      notifyListeners();
    }
  }

  void removeFromCart(String productId) {
    _cartItems.removeWhere((c) => c.product.id == productId);
    notifyListeners();
  }

  // ---------------- ORDERS (persisten lewat SQLite) ----------------
  final List<OrderItem> _orders = [];
  List<OrderItem> get orders => List.unmodifiable(_orders);

  Future<void> _loadOrdersFromDb() async {
    try {
      final saved = await _cartController.loadOrders();
      _orders
        ..clear()
        ..addAll(saved);
      notifyListeners();
    } catch (_) {
      // Kalau gagal load (misal platform belum support sqflite saat dev di
      // web tanpa sqflite_common_ffi_web), biarkan list kosong tanpa crash.
    }
  }

  Future<void> addOrder(Product product) async {
    final order = OrderItem(product: product, orderedAt: DateTime.now());
    _orders.insert(0, order);
    removeFromCart(product.id);
    notifyListeners();
    try {
      await _cartController.saveOrder(order);
    } catch (_) {
      // Data tetap tampil di UI (in-memory) walau gagal simpan ke SQLite.
    }
  }

  // ---------------- POSTED PRODUCTS (realtime lewat Firestore) ----------------
  List<Product> _postedProducts = [];
  List<Product> get postedProducts => List.unmodifiable(_postedProducts);

  void _listenToPostedProducts() {
    _postedProductsSub = _productController.watchPostedProducts().listen(
      (products) {
        _postedProducts = products;
        notifyListeners();
      },
      onError: (_) {
        // Kalau Firestore belum di-setup (lihat PANDUAN_FIREBASE_API.md),
        // aplikasi tetap jalan pakai dummyProducts saja tanpa crash.
      },
    );
  }

  Future<void> addPostedProduct(Product product) async {
    // Optimistic update: tampil duluan di UI, lalu disinkronkan Firestore.
    // Stream di atas nanti akan menggantikan list ini dengan data resmi
    // dari server begitu snapshot baru datang (realtime).
    _postedProducts = [product, ..._postedProducts];
    notifyListeners();
    try {
      await _productController.postProduct(product);
    } catch (_) {
      // Tetap tampil secara lokal walau gagal sinkron ke Firestore.
    }
  }

  // ---------------- TRENDING (dari API eksternal) ----------------
  List<Product> _trendingProducts = [];
  List<Product> get trendingProducts => List.unmodifiable(_trendingProducts);

  Future<void> fetchTrendingProducts() async {
    isLoadingTrending = true;
    trendingError = null;
    notifyListeners();
    try {
      final products = await _productController.fetchTrendingProducts();
      _trendingProducts = products;
    } catch (e) {
      trendingError = e.toString();
    }
    isLoadingTrending = false;
    notifyListeners();
  }

  // ---------------- CHAT (tetap di memory, simulasi) ----------------
  final List<ChatThread> _chatThreads = [];
  List<ChatThread> get chatThreads => List.unmodifiable(_chatThreads);

  ChatThread? findThread(String productId) {
    try {
      return _chatThreads.firstWhere((t) => t.product.id == productId);
    } catch (_) {
      return null;
    }
  }

  ChatThread startOrGetThread(Product product) {
    final existing = findThread(product.id);
    if (existing != null) return existing;
    final thread = ChatThread(
      sellerName: product.seller,
      productName: product.name,
      product: product,
      messages: [],
      lastMessageAt: DateTime.now(),
    );
    _chatThreads.insert(0, thread);
    notifyListeners();
    return thread;
  }

  void addMessageToThread(String productId, ChatMessage msg) {
    final thread = findThread(productId);
    if (thread != null) {
      thread.messages.add(msg);
      thread.lastMessageAt = DateTime.now();
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _postedProductsSub?.cancel();
    super.dispose();
  }
}
