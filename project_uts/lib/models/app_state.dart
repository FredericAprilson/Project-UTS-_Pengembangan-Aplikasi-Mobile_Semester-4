import 'package:flutter/material.dart';
import 'product.dart';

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

class AppState extends InheritedWidget {
  final AppStateData data;

  const AppState({super.key, required this.data, required super.child});

  static AppStateData of(BuildContext context) {
    final result = context.dependOnInheritedWidgetOfExactType<AppState>();
    assert(result != null, 'No AppState found in context');
    return result!.data;
  }

  @override
  bool updateShouldNotify(AppState oldWidget) => true;
}

class AppStateData extends ChangeNotifier {
  UserData? _currentUser;
  UserData? get currentUser => _currentUser;

  void setUser(UserData user) {_currentUser = user;
    notifyListeners();
  }

  void clearUser() {
    _currentUser = null;_cartItems.clear();_orders.clear();_postedProducts.clear(); _chatThreads.clear();
    notifyListeners();
  }

  final List<CartItem> _cartItems = [];
  List<CartItem> get cartItems => List.unmodifiable(_cartItems);
  int get cartCount => _cartItems.length;

  bool isInCart(String productId) =>
      _cartItems.any((c) => c.product.id == productId);

  void addToCart(Product product) {
    if (!isInCart(product.id)) {_cartItems.add(CartItem(product: product, addedAt: DateTime.now()));
      notifyListeners();}
  }

  void removeFromCart(String productId) {
    _cartItems.removeWhere((c) => c.product.id == productId);
    notifyListeners();
  }

  final List<OrderItem> _orders = [];
  List<OrderItem> get orders => List.unmodifiable(_orders);

  void addOrder(Product product) {
    _orders.insert(0, OrderItem(product: product, orderedAt: DateTime.now()));
    removeFromCart(product.id); notifyListeners();
  }

  final List<Product> _postedProducts = [];
  List<Product> get postedProducts => List.unmodifiable(_postedProducts);

  void addPostedProduct(Product product) {
    _postedProducts.insert(0, product);notifyListeners();
  }

  final List<ChatThread> _chatThreads = [];
  List<ChatThread> get chatThreads => List.unmodifiable(_chatThreads);

  ChatThread? findThread(String productId) {
    try {return _chatThreads.firstWhere((t) => t.product.id == productId);
    } catch (_) {return null;}
  }

  ChatThread startOrGetThread(Product product) {
    final existing = findThread(product.id);
    if (existing != null) return existing;
    final thread = ChatThread(
      sellerName: product.seller,productName: product.name,product: product,
      messages: [],lastMessageAt: DateTime.now(),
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
}