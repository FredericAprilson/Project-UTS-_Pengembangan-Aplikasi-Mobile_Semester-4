import 'package:flutter/material.dart';
import '../models/app_state.dart';
import '../models/product.dart';
import '../services/db_helper.dart';

class CartController {
  final DBHelper _dbHelper;

  CartController({DBHelper? dbHelper}) : _dbHelper = dbHelper ?? DBHelper();

  Future<void> saveOrder(OrderItem order) {
    return _dbHelper.insertOrder({
      'id': '${order.product.id}_${order.orderedAt.millisecondsSinceEpoch}',
      'productId': order.product.id,
      'productName': order.product.name,
      'price': order.product.price,
      'imageUrl': order.product.imageUrl,
      'emoji': order.product.emoji,
      'orderedAt': order.orderedAt.toIso8601String(),
      'status': order.status,
    });
  }

  Future<List<OrderItem>> loadOrders() async {
    final rows = await _dbHelper.getOrders();
    return rows.map((row) {
      final product = Product(
        id: row['productId'] as String,
        name: row['productName'] as String,
        price: (row['price'] as num).toDouble(),
        location: '-',
        condition: '-',
        emoji: row['emoji'] as String? ?? '📦',
        category: 'Lainnya',
        bgColor: const Color(0xFFEFF6FF),
        imageUrl: row['imageUrl'] as String? ?? '',
      );
      return OrderItem(
        product: product,
        orderedAt: DateTime.parse(row['orderedAt'] as String),
        status: row['status'] as String,
      );
    }).toList();
  }

  Future<void> updateStatus(String orderId, String status) {
    return _dbHelper.updateOrderStatus(orderId, status);
  }
}
