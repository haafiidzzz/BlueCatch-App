import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:projekappsatu/config/app_theme.dart';
import 'package:projekappsatu/data/wishlist_store.dart';
import 'package:projekappsatu/main.dart';
import 'package:projekappsatu/models/product.dart';
import 'package:projekappsatu/models/store.dart';
import 'package:projekappsatu/widgets/app_bottom_nav.dart';
import 'package:projekappsatu/widgets/category_chip.dart';
import 'package:projekappsatu/widgets/product_card.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    GoogleFonts.config.allowRuntimeFetching = false;
    await Supabase.initialize(
      url: 'https://example.supabase.co',
      publishableKey: 'sb_publishable_test-key',
    );
  });

  testWidgets('launches to the login screen when signed out', (tester) async {
    await tester.pumpWidget(const BlueCatchApp());
    await tester.pumpAndSettle();

    expect(find.text('Selamat Datang di\nBlueCatch'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });

  testWidgets(
    'login content remains scrollable on a small screen with keyboard',
    (tester) async {
      tester.view.physicalSize = const Size(320, 520);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);

      await tester.pumpWidget(const BlueCatchApp());
      await tester.pumpAndSettle();

      expect(find.text('Masuk'), findsOneWidget);
      expect(find.text('Belum punya akun? Daftar di sini'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('category chip applies unified design tokens for states', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              CategoryChip(label: 'Ikan', isSelected: false, onTap: () {}),
              CategoryChip(label: 'Udang', isSelected: true, onTap: () {}),
            ],
          ),
        ),
      ),
    );

    final fishIcon = tester.widget<Icon>(find.byIcon(Icons.phishing_rounded));
    final shrimpIcon = tester.widget<Icon>(find.byIcon(Icons.set_meal_rounded));
    final tiles = tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .toList();

    expect(fishIcon.color, AppColors.primary);
    expect((tiles[0].decoration! as BoxDecoration).color, AppColors.primaryLight);
    expect(shrimpIcon.color, Colors.white);
    expect((tiles[1].decoration! as BoxDecoration).color, AppColors.primary);
  });

  testWidgets('product card displays price, discount, rating, and store', (
    tester,
  ) async {
    const store = Store(
      id: 's1',
      name: 'Nelayan Jaya',
      logoUrl: '',
      city: 'Banyuwangi',
      rating: 4.8,
      description: 'Mitra resmi hasil laut segar.',
    );
    const product = Product(
      id: 'p1',
      name: 'Ikan Kakap Merah Segar',
      category: 'Ikan',
      price: 80000,
      discountPercent: 20,
      imageUrl: '',
      description: 'Daging tebal dan segar.',
      origin: 'Banyuwangi',
      rating: 4.7,
      stockKg: 12,
      storeId: 's1',
      store: store,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 180,
            height: 280,
            child: ProductCard(product: product, onTap: () {}),
          ),
        ),
      ),
    );

    expect(find.text('Ikan Kakap Merah Segar'), findsOneWidget);
    expect(find.text('Rp64.000'), findsOneWidget);
    expect(find.text('Rp80.000'), findsOneWidget);
    expect(find.text('20%'), findsOneWidget);
    expect(find.text('Nelayan Jaya'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('formatRupiah and formatKg format values cleanly', () {
    expect(formatRupiah(64000), 'Rp64.000');
    expect(formatRupiah(1250000), 'Rp1.250.000');
    expect(formatKg(1.0), '1');
    expect(formatKg(1.5), '1,5');
  });

  testWidgets('product card handles 2-line title + discount without overflow', (
    tester,
  ) async {
    WishlistStore.clear();
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const store = Store(
      id: 's1',
      name: 'Nelayan Muncar Jaya',
      logoUrl: '',
      city: 'Sidoarjo',
      rating: 4.8,
      description: 'Mitra resmi hasil laut segar.',
    );
    const product = Product(
      id: 'p7',
      name: 'Ikan Bandeng Tanpa Duri',
      category: 'Ikan',
      price: 45000,
      discountPercent: 12,
      imageUrl: '',
      description: 'Segar tanpa duri.',
      origin: 'Sidoarjo',
      rating: 4.4,
      stockKg: 40,
      storeId: 's1',
      store: store,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.59,
            ),
            itemCount: 2,
            itemBuilder: (_, _) => ProductCard(product: product, onTap: () {}),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);

    // Tapping heart toggles wishlist state
    await tester.tap(find.byIcon(Icons.favorite_border_rounded).first);
    await tester.pump();
    expect(WishlistStore.isFavorite('p7'), isTrue);
    expect(find.byIcon(Icons.favorite_rounded), findsNWidgets(2));
  });

  testWidgets('5-tab bottom nav fits cleanly on narrow 320px screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: AppBottomNav(
            activeIndex: 0,
            items: [
              AppBottomNavItem(
                icon: Icons.home_outlined,
                label: 'Beranda',
                onTap: () {},
              ),
              AppBottomNavItem(
                icon: Icons.local_offer_outlined,
                label: 'Promo',
                onTap: () {},
              ),
              AppBottomNavItem(
                icon: Icons.favorite_border_rounded,
                label: 'Favorit',
                badgeCount: 3,
                onTap: () {},
              ),
              AppBottomNavItem(
                icon: Icons.receipt_long_outlined,
                label: 'Pesanan',
                onTap: () {},
              ),
              AppBottomNavItem(
                icon: Icons.person_outline_rounded,
                label: 'Profil',
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Promo'), findsOneWidget);
    expect(find.text('Favorit'), findsOneWidget);
    expect(find.text('Pesanan'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
