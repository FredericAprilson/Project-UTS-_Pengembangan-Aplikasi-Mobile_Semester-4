import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/product.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';

class JualScreen extends StatefulWidget {
  const JualScreen({super.key});

  @override
  State<JualScreen> createState() => _JualScreenState();
}

class _JualScreenState extends State<JualScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _namaCtrl   = TextEditingController();
  final _hargaCtrl  = TextEditingController();
  final _descCtrl   = TextEditingController();
  final _lokasiCtrl = TextEditingController();
  final _imageUrlCtrl = TextEditingController();

  String? _selectedCategory;
  String? _selectedCondition;
  bool _isLoading = false;

  final List<String> _categories = [
    'Elektronik', 'Fashion', 'Kendaraan', 'Furnitur', 'Buku', 'Gaming', 'Lainnya',
  ];
  final List<String> _conditions = ['Mulus', 'Baik', 'Cukup'];

  String _emojiForCategory(String? cat) {
    switch (cat) {
      case 'Elektronik': return '📱';
      case 'Fashion': return '👗';
      case 'Kendaraan': return '🏍️';
      case 'Furnitur': return '🪑';
      case 'Buku': return '📚';
      case 'Gaming': return '🎮';
      default: return '📦';
    }
  }

  Color _colorForCategory(String? cat) {
    switch (cat) {
      case 'Elektronik': return const Color(0xFFEFF6FF);
      case 'Fashion': return const Color(0xFFFDF4FF);
      case 'Kendaraan': return const Color(0xFFF0FDF4);
      case 'Furnitur': return const Color(0xFFFFFBEB);
      case 'Buku': return const Color(0xFFFFF1F2);
      case 'Gaming': return const Color(0xFFF5F3FF);
      default: return const Color(0xFFF8FAFC);
    }
  }

  @override
  void initState() {
    super.initState();
    // Supaya preview gambar ter-update live saat user mengetik/paste URL.
    _imageUrlCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _hargaCtrl.dispose();
    _descCtrl.dispose();
    _lokasiCtrl.dispose();
    _imageUrlCtrl.dispose();
    super.dispose();
  }

  Future<void> _onPost() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Pilih kategori terlebih dahulu'),
          backgroundColor: Colors.red));
      return;
    }
    if (_selectedCondition == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Pilih kondisi barang terlebih dahulu'),
          backgroundColor: Colors.red));
      return;
    }

    setState(() => _isLoading = true);

    final appState = context.read<AppStateData>();
    final user = appState.currentUser;

    final newProduct = Product(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',name: _namaCtrl.text.trim(),
      price: double.parse(_hargaCtrl.text.trim()),location: _lokasiCtrl.text.trim().isEmpty
          ? 'Jakarta'
          : _lokasiCtrl.text.trim(),
      condition: _selectedCondition!,emoji: _emojiForCategory(_selectedCategory),
      category: _selectedCategory!,bgColor: _colorForCategory(_selectedCategory),
      seller: user?.name ?? 'Pengguna',description: _descCtrl.text.trim(),
      imageUrl: _imageUrlCtrl.text.trim(),
    );

    try {
      await appState.addPostedProduct(newProduct);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('✅', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            const Text('Barang Berhasil Dipasang!',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text('${_namaCtrl.text} sudah tayang di marketplace.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.mutedColor)),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('Oke, Lihat di Home'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Jual Barang',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ganti upload dari device dengan input link/URL gambar,
              // supaya lebih simpel -- tinggal paste link gambar dari internet.
              Container(
                width: double.infinity,
                height: 150,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: _imageUrlCtrl.text.trim().isEmpty
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('🖼️', style: TextStyle(fontSize: 36)),
                          SizedBox(height: 8),
                          Text('Preview gambar akan muncul di sini',
                              style: TextStyle(
                                  color: AppTheme.mutedColor,
                                  fontSize: AppTheme.fontSM)),
                        ],
                      )
                    : Image.network(
                        _imageUrlCtrl.text.trim(),
                        fit: BoxFit.cover,
                        loadingBuilder: (ctx, child, progress) {
                          if (progress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          );
                        },
                        errorBuilder: (ctx, error, stack) => const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('⚠️', style: TextStyle(fontSize: 32)),
                            SizedBox(height: 6),
                            Text('Link gambar tidak valid / tidak bisa dimuat',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: AppTheme.mutedColor,
                                    fontSize: AppTheme.fontXS)),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _imageUrlCtrl,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Link/URL Gambar (opsional)',
                  hintText: 'https://contoh.com/gambar-barang.jpg',
                  prefixIcon: Icon(Icons.link, color: AppTheme.mutedColor),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null; // opsional
                  final uri = Uri.tryParse(v.trim());
                  if (uri == null || !uri.isAbsolute) {
                    return 'Masukkan URL yang valid (harus diawali https://)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              const Text('Informasi Barang',
                  style: TextStyle(
                      fontSize: AppTheme.fontMD,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textColor)),
              const SizedBox(height: 12),
              TextFormField(
                controller: _namaCtrl,
                decoration: const InputDecoration(
                    labelText: 'Nama Barang',
                    hintText: 'Contoh: iPhone 12 Pro 256GB'),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Nama barang tidak boleh kosong';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _hargaCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Harga (Rp)',
                  hintText: 'Contoh: 500000',
                  prefixIcon: Icon(Icons.attach_money, color: AppTheme.mutedColor),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Harga tidak boleh kosong';
                  if (double.tryParse(v) == null) return 'Harga harus berupa angka';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _lokasiCtrl,
                decoration: const InputDecoration(
                  labelText: 'Lokasi',
                  hintText: 'Contoh: Jakarta Selatan',
                  prefixIcon:
                      Icon(Icons.location_on_outlined, color: AppTheme.mutedColor),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: InputDecoration(
                  labelText: 'Kategori',
                  prefixIcon:
                      const Icon(Icons.category_outlined, color: AppTheme.mutedColor),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                ),
                hint: const Text('Pilih Kategori'),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCategory = v),
              ),
              const SizedBox(height: 14),
              const Text('Kondisi Barang',
                  style: TextStyle(
                      fontSize: AppTheme.fontSM,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textColor)),
              const SizedBox(height: 8),
              Row(
                children: _conditions.map((c) {
                  final isSelected = _selectedCondition == c;
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedCondition = c),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 9),
                        decoration: BoxDecoration(
                          color: isSelected ? AppTheme.primaryColor : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primaryColor
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Text(c,
                            style: TextStyle(
                              color: isSelected ? Colors.white : AppTheme.textColor,
                              fontWeight: FontWeight.w600,
                              fontSize: AppTheme.fontSM,
                            )),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  hintText: 'Ceritakan kondisi barang, kelengkapan, alasan dijual, dll.',
                  alignLabelWithHint: true,
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Deskripsi tidak boleh kosong';
                  if (v.length < 20) return 'Deskripsi minimal 20 karakter';
                  return null;
                },
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _onPost,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.5))
                      : const Text('Pasang Iklan'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
