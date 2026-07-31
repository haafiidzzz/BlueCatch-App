import '../models/store.dart';

// Data dummy toko/penjual.
final List<Store> dummyStores = [
  Store(
    id: 's1',
    name: 'Nelayan Muncar Jaya',
    logoUrl: 'https://picsum.photos/seed/tokomuncar/200/200',
    city: 'Banyuwangi, Jawa Timur',
    rating: 4.8,
    description: 'Kelompok nelayan lokal yang menjual hasil tangkapan segar setiap hari.',
  ),
  Store(
    id: 's2',
    name: 'Tambak Sejahtera Lampung',
    logoUrl: 'https://picsum.photos/seed/tambaklampung/200/200',
    city: 'Lampung',
    rating: 4.9,
    description: 'Tambak udang kualitas ekspor dengan sistem budidaya modern.',
  ),
  Store(
    id: 's3',
    name: 'Laut Segar Cilacap',
    logoUrl: 'https://picsum.photos/seed/tokocilacap/200/200',
    city: 'Cilacap, Jawa Tengah',
    rating: 4.6,
    description: 'Menyediakan aneka hasil laut segar dari perairan selatan Jawa.',
  ),
  Store(
    id: 's4',
    name: 'Bitung Tuna Prima',
    logoUrl: 'https://picsum.photos/seed/tokobitung/200/200',
    city: 'Bitung, Sulawesi Utara',
    rating: 4.9,
    description: 'Spesialis tuna kualitas sashimi grade, diekspor ke berbagai negara.',
  ),
  Store(
    id: 's5',
    name: 'Lobster Pacitan Jaya',
    logoUrl: 'https://picsum.photos/seed/tokopacitan/200/200',
    city: 'Pacitan, Jawa Timur',
    rating: 4.7,
    description: 'Lobster laut hidup hasil tangkapan nelayan pesisir selatan Pacitan.',
  ),
  Store(
    id: 's6',
    name: 'Rumput Laut Takalar Makmur',
    logoUrl: 'https://picsum.photos/seed/tokotakalar/200/200',
    city: 'Takalar, Sulawesi Selatan',
    rating: 4.5,
    description: 'Petani rumput laut dengan hasil olahan kering kualitas premium.',
  ),
];

Store storeById(String id) => dummyStores.firstWhere((s) => s.id == id);