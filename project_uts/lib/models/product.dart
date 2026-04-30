import 'package:flutter/material.dart';
class Product {
  final String id;
  final String name; final double price;final String location;
  final String condition; final String emoji;final String category;
  final Color bgColor;final String seller;final String description;

  const Product({
    required this.id,required this.name,required this.price,required this.location,
    required this.condition,required this.emoji,required this.category,required this.bgColor,
    this.seller = 'Penjual', this.description = 'Barang bekas dalam kondisi baik, terawat, dan siap pakai.',
  });

  String get formattedPrice {
    final intPrice = price.toInt();
    final str = intPrice.toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) buffer.write('.');
      buffer.write(str[i]);
      count++;
    }
    return 'Rp ${buffer.toString().split('').reversed.join()}';
  }
}

// DATA DUMMY PRODUK
final List<Product> dummyProducts = [
  Product(
    id: '1',name: 'iPhone 12 Pro 256GB',price: 5200000,location: 'Jakarta',condition: 'Mulus',
    emoji: '📱',category: 'Elektronik',bgColor: const Color(0xFFEFF6FF),seller: 'Budi Santoso',
    description:'iPhone 12 Pro 256GB warna Graphite. Kondisi mulus, tidak ada goresan. Baterai 89%. Lengkap dengan charger original dan dus.',
  ),
  Product(
    id: '2',
    name: 'Laptop ASUS VivoBook 14',
    price: 3800000,
    location: 'Depok',
    condition: 'Baik',
    emoji: '💻',
    category: 'Elektronik',
    bgColor: const Color(0xFFF0FDF4),
    seller: 'Siti Rahma',
    description:
        'Laptop ASUS VivoBook 14 RAM 8GB SSD 512GB. Prosesor Intel Core i5 Gen 11. Normal semua, ada sedikit baret kecil di cover.',
  ),
  Product(
    id: '3',
    name: 'PS4 Slim 500GB',
    price: 2500000,
    location: 'Bandung',
    condition: 'Mulus',
    emoji: '🎮',
    category: 'Gaming',
    bgColor: const Color(0xFFFFFBEB),
    seller: 'Andi Wijaya',
    description:
        'PS4 Slim 500GB hitam. Kondisi sangat mulus, jarang dipakai. Include 2 controller dan 3 kaset game (FIFA 23, GTA V, Mortal Kombat).',
  ),
  Product(
    id: '4',
    name: 'Jaket Kulit Original',
    price: 450000,
    location: 'Surabaya',
    condition: 'Baik',
    emoji: '👗',
    category: 'Fashion',
    bgColor: const Color(0xFFFDF4FF),
    seller: 'Dewi Putri',
    description:
        'Jaket kulit asli, warna hitam, ukuran L. Sudah dipakai beberapa kali, kondisi masih sangat baik, tidak ada kerusakan.',
  ),
  Product(
    id: '5',
    name: 'Sepeda Gunung MTB',
    price: 1200000,
    location: 'Medan',
    condition: 'Baik',
    emoji: '🚲',
    category: 'Kendaraan',
    bgColor: const Color(0xFFF0FDF4),
    seller: 'Rizky Hamdani',
    description:
        'Sepeda gunung MTB 26 inci, warna merah hitam. Kondisi layak pakai, ban masih tebal, gear smooth. Dijual karena jarang dipakai.',
  ),
  Product(
    id: '6',
    name: 'Kamera DSLR Canon',
    price: 4500000,
    location: 'Yogyakarta',
    condition: 'Mulus',
    emoji: '📷',
    category: 'Elektronik',
    bgColor: const Color(0xFFFFF1F2),
    seller: 'Fajar Nugroho',
    description:
        'Canon EOS 700D body only. Shutter count 8000an, kondisi sangat mulus. Lengkap dengan baterai, charger, strap, dan card reader.',
  ),
  Product(
    id: '7',
    name: 'Meja Belajar Kayu',
    price: 350000,
    location: 'Jakarta',
    condition: 'Baik',
    emoji: '🪑',
    category: 'Furnitur',
    bgColor: const Color(0xFFFFFBEB),
    seller: 'Hana Lestari',
    description:
        'Meja belajar kayu ukuran 100x60cm. Kondisi masih kokoh, ada sedikit goresan di permukaan. Harus ambil sendiri.',
  ),
  Product(
    id: '8',
    name: 'Koleksi Novel Best Seller',
    price: 120000,
    location: 'Bandung',
    condition: 'Baik',
    emoji: '📚',
    category: 'Buku',
    bgColor: const Color(0xFFFFF1F2),
    seller: 'Nisa Amalia',
    description:
        'Paket 5 novel best seller: Laskar Pelangi, Negeri 5 Menara, Bumi, Dilan 1990, dan Perahu Kertas. Kondisi baik, tidak ada halaman robek.',
  ),
];
