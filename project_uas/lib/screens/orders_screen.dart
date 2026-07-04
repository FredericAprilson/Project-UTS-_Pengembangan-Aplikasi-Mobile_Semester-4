import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateData>();
    final orders   = appState.orders;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Pesanan Saya',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: orders.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('📦', style: TextStyle(fontSize: 56)),
                  const SizedBox(height: 16),
                  const Text('Belum ada pesanan',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textColor)),
                  const SizedBox(height: 8),
                  const Text(
                    'Pesananmu akan muncul di sini setelah kamu membeli barang.',
                    style: TextStyle(
                        color: AppTheme.mutedColor, fontSize: AppTheme.fontSM),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Mulai Belanja'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              itemBuilder: (ctx, i) {
                final order = orders[i];
                final p     = order.product;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 6,
                          offset: const Offset(0, 2))
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: p.bgColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                                child: Text(p.emoji,
                                    style: const TextStyle(fontSize: 26))),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: AppTheme.fontSM,
                                        fontWeight: FontWeight.w600)),
                                const SizedBox(height: 3),
                                Text(p.formattedPrice,
                                    style: const TextStyle(
                                        fontSize: AppTheme.fontMD,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.primaryColor)),
                                Text('Penjual: ${p.seller}',
                                    style: const TextStyle(
                                        fontSize: AppTheme.fontXS,
                                        color: AppTheme.mutedColor)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color:
                              _statusColor(order.status).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(_statusIcon(order.status),
                                    size: 16,
                                    color: _statusColor(order.status)),
                                const SizedBox(width: 6),
                                Text(order.status,
                                    style: TextStyle(
                                        fontSize: AppTheme.fontSM,
                                        fontWeight: FontWeight.w600,
                                        color: _statusColor(order.status))),
                              ],
                            ),
                            Text(_fmtDate(order.orderedAt),
                                style: const TextStyle(
                                    fontSize: AppTheme.fontXS,
                                    color: AppTheme.mutedColor)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Diproses': return Colors.orange;
      case 'Dikirim':  return Colors.blue;
      case 'Selesai':  return AppTheme.greenColor;
      default:         return AppTheme.mutedColor;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'Diproses': return Icons.autorenew;
      case 'Dikirim':  return Icons.local_shipping_outlined;
      case 'Selesai':  return Icons.check_circle_outline;
      default:         return Icons.hourglass_empty_outlined;
    }
  }

  String _fmtDate(DateTime dt) {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${dt.day} ${months[dt.month]} ${dt.year}';
  }
}
