import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/product.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../widgets/product_card.dart';
import '../widgets/category_item.dart';
import 'detail_screen.dart';
import 'cart_screen.dart';

class HomeScreen extends StatefulWidget {
  final void Function(int)? onGoToTab;
  const HomeScreen({super.key, this.onGoToTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentBanner = 0;
  final PageController _pageCtrl = PageController();
  String? _selectedCategory;
  Timer? _autoSlideTimer;
  final GlobalKey _produkKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!_pageCtrl.hasClients) return;
      final nextPage = (_currentBanner + 1) % _banners.length;
      _pageCtrl.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  final List<Map<String, dynamic>> _banners = [
    {
      'tag': 'PROMO HARI INI',
      'title': 'Barang Bekas\nBerkualitas',
      'emoji': '📱',
      'color1': const Color(0xFF1D4ED8),
      'color2': const Color(0xFF2563EB),
      'category': null, // null = tampilkan semua
    },
    {
      'tag': 'TERLARIS',
      'title': 'Elektronik\nHarga Murah',
      'emoji': '💻',
      'color1': const Color(0xFF065F46),
      'color2': const Color(0xFF059669),
      'category': 'Elektronik',
    },
    {
      'tag': 'BARU MASUK',
      'title': 'Fashion\nBekas Mulus',
      'emoji': '👗',
      'color1': const Color(0xFF7C3AED),
      'color2': const Color(0xFF8B5CF6),
      'category': 'Fashion',
    },
  ];

  final List<Map<String, dynamic>> _categories = [
    {'emoji': '📱', 'label': 'Elektronik', 'color': const Color(0xFFEFF6FF)},
    {'emoji': '👗', 'label': 'Fashion',    'color': const Color(0xFFFDF4FF)},
    {'emoji': '🏍️', 'label': 'Kendaraan', 'color': const Color(0xFFF0FDF4)},
    {'emoji': '🪑', 'label': 'Furnitur',  'color': const Color(0xFFFFFBEB)},
    {'emoji': '📚', 'label': 'Buku',      'color': const Color(0xFFFFF1F2)},
    {'emoji': '🎮', 'label': 'Gaming',    'color': const Color(0xFFF5F3FF)},
  ];

  List<Product> _filteredProducts(List<Product> all) {
    if (_selectedCategory == null) return all;
    return all.where((p) => p.category == _selectedCategory).toList();
  }

  void _onBannerCtaTap(String? category) {
    setState(() => _selectedCategory = category);
    // Scroll otomatis ke section produk supaya user langsung lihat hasil filter.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _produkKey.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateData>();
    final cartCount = appState.cartCount;
    final allProducts = [...appState.postedProducts, ...dummyProducts];
    final products = _filteredProducts(allProducts);
    final user = appState.currentUser;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(cartCount, user),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 14),
                    _buildBanner(),
                    const SizedBox(height: 18),
                    _buildKategori(),
                    const SizedBox(height: 18),
                    _buildTrending(appState),
                    const SizedBox(height: 18),
                    _buildProduk(products),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(int cartCount, UserData? user) {
    return Container(
      color: AppTheme.primaryColor,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: const TextSpan(
                      children: [
                        TextSpan(
                          text: 'TERMU',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.3,
                          ),
                        ),
                        TextSpan(
                          text: 'LATOR',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.accentColor,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (user != null)
                    Text(
                      'Halo, ${user.name} 👋',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: AppTheme.fontXS,
                      ),
                    ),
                ],
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CartScreen()),
                  );
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(Icons.shopping_cart_outlined,
                          color: Colors.white, size: 20),
                      if (cartCount > 0)
                        Positioned(
                          right: 4,
                          top: 4,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: AppTheme.accentColor,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                cartCount > 9 ? '9+' : '$cartCount',
                                style: const TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E3A8A),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => widget.onGoToTab?.call(1),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: const [
                  Icon(Icons.search, color: AppTheme.mutedColor, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Cari barang bekas...',
                    style: TextStyle(
                        color: AppTheme.mutedColor, fontSize: AppTheme.fontMD),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBanner() {
    return Column(
      children: [
        SizedBox(
          height: 160,
          child: PageView.builder(
            controller: _pageCtrl,
            itemCount: _banners.length,
            onPageChanged: (i) => setState(() => _currentBanner = i),
            itemBuilder: (ctx, i) {
              final b = _banners[i];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GestureDetector(
                  onTap: () => _onBannerCtaTap(b['category'] as String?),
                  child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [b['color1'] as Color, b['color2'] as Color],
                    ),
                    borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                b['tag'] as String,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: AppTheme.fontXS,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              b['title'] as String,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppTheme.accentColor,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Lihat Sekarang',
                                style: TextStyle(
                                  color: Color(0xFF1E3A8A),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(b['emoji'] as String,
                          style: const TextStyle(fontSize: 56)),
                    ],
                  ),
                ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _banners.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: _currentBanner == i ? 14 : 5,
              height: 5,
              decoration: BoxDecoration(
                color: _currentBanner == i
                    ? AppTheme.primaryColor
                    : const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Menampilkan produk hasil integrasi API eksternal (fakestoreapi.com),
  /// diambil lewat ApiService (Dio) dan di-parsing jadi List<Product>.
  /// Ini section terpisah dari produk lokal/Firestore di bawahnya.
  Widget _buildTrending(AppStateData appState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Rekomendasi Toko Online',
                style: TextStyle(
                  fontSize: AppTheme.fontMD,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textColor,
                ),
              ),
              if (appState.trendingError != null)
                GestureDetector(
                  onTap: () => appState.fetchTrendingProducts(),
                  child: const Text(
                    'Coba lagi',
                    style: TextStyle(
                      fontSize: AppTheme.fontSM,
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 215,
          child: appState.isLoadingTrending
              ? const Center(child: CircularProgressIndicator())
              : appState.trendingError != null
                  ? const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Gagal memuat rekomendasi. Periksa koneksi internet.',
                        style: TextStyle(color: AppTheme.mutedColor, fontSize: AppTheme.fontSM),
                      ),
                    )
                  : ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: appState.trendingProducts.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (ctx, i) => SizedBox(
                        width: 140,
                        child: ProductCard(
                          product: appState.trendingProducts[i],
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => DetailScreen(product: appState.trendingProducts[i]),
                            ),
                          ),
                        ),
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _buildKategori() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Kategori',
                style: TextStyle(
                  fontSize: AppTheme.fontMD,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textColor,
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _selectedCategory = null),
                child: const Text(
                  'Semua',
                  style: TextStyle(
                    fontSize: AppTheme.fontSM,
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 80,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (ctx, i) {
              final cat = _categories[i];
              final isSelected = _selectedCategory == cat['label'];
              return Stack(
                children: [
                  CategoryItem(
                    emoji: cat['emoji'] as String,
                    label: cat['label'] as String,
                    bgColor: isSelected
                        ? AppTheme.primaryColor.withValues(alpha: 0.15)
                        : cat['color'] as Color,
                    onTap: () {
                      setState(() {
                        _selectedCategory =
                            isSelected ? null : cat['label'] as String;
                      });
                    },
                  ),
                  if (isSelected)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: const BoxDecoration(
                          color: AppTheme.primaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check, color: Colors.white, size: 10),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildProduk(List<Product> products) {
    return Column(
      key: _produkKey,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _selectedCategory != null ? _selectedCategory! : 'Produk Terbaru',
                style: const TextStyle(
                  fontSize: AppTheme.fontMD,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textColor,
                ),
              ),
              Text(
                '${products.length} barang',
                style: const TextStyle(
                  fontSize: AppTheme.fontSM,
                  color: AppTheme.mutedColor,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        products.isEmpty
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  children: [
                    Text('📦', style: TextStyle(fontSize: 40)),
                    SizedBox(height: 8),
                    Text(
                      'Tidak ada barang di kategori ini',
                      style: TextStyle(color: AppTheme.mutedColor),
                    ),
                  ],
                ),
              )
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: products.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.68,
                  ),
                  itemBuilder: (ctx, i) => ProductCard(
                    product: products[i],
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => DetailScreen(product: products[i]),
                      ),
                    ),
                  ),
                ),
              ),
      ],
    );
  }
}