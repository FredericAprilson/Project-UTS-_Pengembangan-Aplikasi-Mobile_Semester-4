import 'package:flutter/material.dart';
import '../models/product.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../theme/app_theme.dart';
import 'chat_screen.dart';
import 'cart_screen.dart';

class DetailScreen extends StatelessWidget {
  final Product product;
  const DetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final appState  = context.watch<AppStateData>();
    final inCart    = appState.isInCart(product.id);
    final user      = appState.currentUser;
    // Cek apakah barang ini milik user yang sedang login
    final isMyItem  = user != null && product.seller == user.name;
    final p         = product;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 260,
                  pinned: true,
                  backgroundColor: AppTheme.primaryColor,
                  leading: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new,
                          color: AppTheme.textColor, size: 18),
                    ),
                  ),
                  actions: [
                    // Keranjang di AppBar (hanya jika bukan barang milik sendiri)
                    if (!isMyItem)
                      GestureDetector(
                        onTap: () {
                          if (inCart) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const CartScreen()),
                            );
                          } else {
                            appState.addToCart(p);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Ditambahkan ke keranjang 🛒'),
                                backgroundColor: AppTheme.greenColor,
                                action: SnackBarAction(
                                  label: 'Lihat',
                                  textColor: Colors.white,
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                        builder: (_) => const CartScreen()),
                                  ),
                                ),
                              ),
                            );
                          }
                        },
                        child: Container(
                          margin: const EdgeInsets.all(8),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            inCart
                                ? Icons.shopping_cart
                                : Icons.shopping_cart_outlined,
                            color: inCart
                                ? AppTheme.primaryColor
                                : AppTheme.textColor,
                            size: 20,
                          ),
                        ),
                      ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      color: p.bgColor,
                      child: p.imageUrl.trim().isEmpty
                          ? Center(
                              child: Text(p.emoji, style: const TextStyle(fontSize: 100)),
                            )
                          : Image.network(
                              p.imageUrl,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              loadingBuilder: (ctx, child, progress) {
                                if (progress == null) return child;
                                return const Center(child: CircularProgressIndicator());
                              },
                              errorBuilder: (ctx, error, stack) => Center(
                                child: Text(p.emoji, style: const TextStyle(fontSize: 100)),
                              ),
                            ),
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Badge barang milik sendiri
                        if (isMyItem)
                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: AppTheme.primaryColor.withValues(alpha: 0.2)),
                            ),
                            child: Row(
                              children: const [
                                Icon(Icons.storefront_outlined,
                                    size: 16, color: AppTheme.primaryColor),
                                SizedBox(width: 8),
                                Text(
                                  'Ini adalah barang iklanmu sendiri',
                                  style: TextStyle(
                                    color: AppTheme.primaryColor,
                                    fontSize: AppTheme.fontSM,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),

                        Row(
                          children: [
                            _chip(p.category,
                                AppTheme.primaryColor.withValues(alpha: 0.1),
                                AppTheme.primaryColor),
                            const SizedBox(width: 8),
                            _chip(p.condition,
                                AppTheme.greenColor.withValues(alpha: 0.1),
                                AppTheme.greenColor),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(p.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textColor,
                              height: 1.3,
                            )),
                        const SizedBox(height: 6),
                        Text(p.formattedPrice,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryColor,
                            )),

                        const SizedBox(height: 16),
                        const Divider(color: Color(0xFFE2E8F0)),
                        const SizedBox(height: 16),

                        // Info Penjual
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Center(
                                  child:
                                      Text('👤', style: TextStyle(fontSize: 20))),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(p.seller,
                                          style: const TextStyle(
                                            fontSize: AppTheme.fontMD,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.textColor,
                                          )),
                                      if (isMyItem) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppTheme.primaryColor,
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: const Text('Kamu',
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w700)),
                                        ),
                                      ]
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      const Icon(Icons.location_on_outlined,
                                          size: 12, color: AppTheme.mutedColor),
                                      const SizedBox(width: 2),
                                      Text(p.location,
                                          style: const TextStyle(
                                              fontSize: AppTheme.fontSM,
                                              color: AppTheme.mutedColor)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            // Tombol Chat hanya muncul jika bukan barang sendiri
                            if (!isMyItem)
                              OutlinedButton(
                                onPressed: () => _openChat(context, appState),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                      color: AppTheme.primaryColor),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8)),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 8),
                                ),
                                child: const Text('Chat',
                                    style: TextStyle(
                                      color: AppTheme.primaryColor,
                                      fontWeight: FontWeight.w600,
                                      fontSize: AppTheme.fontSM,
                                    )),
                              ),
                          ],
                        ),

                        const SizedBox(height: 16),
                        const Divider(color: Color(0xFFE2E8F0)),
                        const SizedBox(height: 16),

                        const Text('Deskripsi',
                            style: TextStyle(
                              fontSize: AppTheme.fontMD,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textColor,
                            )),
                        const SizedBox(height: 8),
                        Text(p.description,
                            style: const TextStyle(
                              fontSize: AppTheme.fontMD,
                              color: Color(0xFF475569),
                              height: 1.6,
                            )),

                        const SizedBox(height: 16),
                        const Divider(color: Color(0xFFE2E8F0)),
                        const SizedBox(height: 16),

                        const Text('Informasi Produk',
                            style: TextStyle(
                              fontSize: AppTheme.fontMD,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textColor,
                            )),
                        const SizedBox(height: 10),
                        _infoRow('Kategori', p.category),
                        _infoRow('Kondisi', p.condition),
                        _infoRow('Lokasi', p.location),
                        _infoRow('Penjual', p.seller),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── TOMBOL BAWAH ──
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: isMyItem
                // Barang milik sendiri: tampilkan info saja 
                ? Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.info_outline,
                            color: AppTheme.primaryColor, size: 18),
                        SizedBox(width: 8),
                        Text('Ini iklan barangmu sendiri',
                          style: TextStyle(
                            color: AppTheme.primaryColor,fontWeight: FontWeight.w600,
                            fontSize: AppTheme.fontMD,
                          ),
                        ),
                      ],
                    ),
                  )
                // Barang orang lain: tombol keranjang + beli 
                : Row(
                    children: [
                      // Kiri: Masukkan Keranjang
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            if (inCart) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (_) => const CartScreen()),
                              );
                            } else {
                              appState.addToCart(p);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Ditambahkan ke keranjang 🛒'),
                                  backgroundColor: AppTheme.greenColor,
                                ),
                              );
                            }
                          },
                          icon: Icon(
                            inCart
                                ? Icons.shopping_cart
                                : Icons.add_shopping_cart,
                            size: 18,
                          ),
                          label: Text(
                              inCart ? 'Lihat Keranjang' : 'Masukkan Keranjang'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.primaryColor,
                            side: const BorderSide(color: AppTheme.primaryColor),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusMD),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Kanan: Beli Sekarang
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16)),
                                title: const Text('Konfirmasi Pembelian',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w700)),
                                content: Text(
                                    'Apakah kamu yakin ingin membeli\n${p.name}?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Batal',
                                        style: TextStyle(
                                            color: AppTheme.mutedColor)),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      appState.addOrder(p);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                              'Pesanan ${p.name} berhasil dibuat!'),
                                          backgroundColor: AppTheme.greenColor,
                                        ),
                                      );
                                    },
                                    child: const Text('Beli Sekarang'),
                                  ),
                                ],
                              ),
                            );
                          },
                          icon: const Icon(Icons.bolt_rounded, size: 18),
                          label: const Text('Beli Sekarang'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusMD),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  void _openChat(BuildContext context, AppStateData appState) {
    final thread = appState.startOrGetThread(product);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ChatScreen(thread: thread)),
    );
  }

  Widget _chip(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(label,
          style: TextStyle(
              fontSize: AppTheme.fontXS,
              fontWeight: FontWeight.w600,
              color: fg)),
    );
  }

  Widget _infoRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(key,
                style: const TextStyle(
                    fontSize: AppTheme.fontSM, color: AppTheme.mutedColor)),
          ),
          const Text(':', style: TextStyle(color: AppTheme.mutedColor)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                  fontSize: AppTheme.fontSM,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textColor,
                )),
          ),
        ],
      ),
    );
  }
}
