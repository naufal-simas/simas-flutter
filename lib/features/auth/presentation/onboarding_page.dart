import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

// ============================================================
// DOMAIN LAYER
// ============================================================

/// Entity – satu slide onboarding.
class OnboardingItem {
  const OnboardingItem({
    required this.illustrationPath,
    required this.title,
    required this.description,
  });

  final String illustrationPath;
  final String title;
  final String description;
}

/// Repository contract.
abstract class OnboardingRepository {
  List<OnboardingItem> getItems();
}

/// Use-case – ambil daftar slide onboarding.
class GetOnboardingItemsUseCase {
  const GetOnboardingItemsUseCase(this._repository);

  final OnboardingRepository _repository;

  List<OnboardingItem> call() => _repository.getItems();
}

// ============================================================
// DATA LAYER
// ============================================================

class OnboardingRepositoryImpl implements OnboardingRepository {
  const OnboardingRepositoryImpl();

  @override
  List<OnboardingItem> getItems() => const [
        OnboardingItem(
          illustrationPath: 'assets/images/onboarding-1.svg',
          title: 'Rekapan Kehadiran Lebih Teratur',
          description:
              'Lihat riwayat kehadiran siswa dalam satu tempat dan\n'
              'buat rekap dengan lebih cepat',
        ),
        OnboardingItem(
          illustrationPath: 'assets/images/onboarding-2.svg',
          title: 'Kelola Kehadiran Siswa Lebih Praktis',
          description:
              'Catat absensi kelas dan pantau kehadiran siswa\n'
              'langsung melalui SIMAS',
        ),
        OnboardingItem(
          illustrationPath: 'assets/images/onboarding-3.svg',
          title: 'Pantau Aktivitas Anak dengan Mudah',
          description:
              'Dapatkan informasi kehadiran anak dari waktu tiba\n'
              'hingga aktivitasnya di sekolah',
        ),
      ];
}

// ============================================================
// PRESENTATION LAYER – constants
// ============================================================

abstract final class _AppColors {
  static const primary = Color(0xFF1A9E8F);
  static const textPrimary = Color(0xFF1A1A1A);
  static const textSecondary = Color(0xFF6B6B6B);
  static const indicatorInactive = Color(0xFFB0C4C1);
  static const white = Colors.white;
}

// ============================================================
// PRESENTATION LAYER – page
// ============================================================

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _useCase = const GetOnboardingItemsUseCase(OnboardingRepositoryImpl());

  late final List<OnboardingItem> _items;
  final CarouselSliderController _carouselController =
      CarouselSliderController();
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _items = _useCase();
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    super.dispose();
  }

  void _onPageChanged(int index, CarouselPageChangedReason _) =>
      setState(() => _currentIndex = index);

  void _onLoginTap() {
    // TODO: navigasi ke halaman login
    debugPrint('Navigate to Login');
  }

  void _onRegisterTap() {
    // TODO: navigasi ke halaman daftar
    debugPrint('Navigate to Register');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // extendBodyBehindAppBar = true:
      // Body dimulai dari atas layar (di balik AppBar).
      // SVG background hijau menyatu seamless dengan AppBar hijau,
      // sehingga ilustrasi terlihat "meluap ke atas" secara visual.
      extendBodyBehindAppBar: true,
      backgroundColor: _AppColors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: SvgPicture.asset(
          'assets/icons/icon-text.svg',
          height: 25,
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // constraints.maxHeight mencakup seluruh layar (inkl. AppBar + status bar)
          // karena extendBodyBehindAppBar = true.
          // Carousel mengisi sisanya setelah dikurangi bagian bawah.
          final carouselHeight =
              constraints.maxHeight * 0.55;

          return Column(
            children: [
              // ── Carousel ilustrasi ─────────────────────────────────
              // SVG di-align ke bawah: karakter selalu terlihat penuh
              // di batas bawah, sisa atas menyatu dengan AppBar hijau.
              _IllustrationCarousel(
                items: _items,
                controller: _carouselController,
                onPageChanged: _onPageChanged,
                height: carouselHeight,
              ),

              // ── Judul & deskripsi slide aktif ──────────────────────
              const SizedBox(height: 10),
              _SlideText(item: _items[_currentIndex]),

              // ── Indikator halaman ──────────────────────────────────
              const SizedBox(height: 20),
              _PageIndicator(
                count: _items.length,
                current: _currentIndex,
              ),

              const Spacer(),

              // ── Tombol Masuk & Daftar ──────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 400),
                  child: Column(
                    children: [
                      _PrimaryButton(label: 'Masuk', onTap: _onLoginTap),
                      const SizedBox(height: 12),
                      _OutlinedActionButton(
                          label: 'Daftar', onTap: _onRegisterTap),
                    ],
                  ),
                ),
              ),

              // ── Legal notice ───────────────────────────────────────
              const _LegalNotice(),

              // Hormati safe area bawah (home indicator, dsb)
              SizedBox(height: MediaQuery.paddingOf(context).bottom + 16),
            ],
          );
        },
      ),
    );
  }
}

// ============================================================
// PRESENTATION LAYER – widgets
// ============================================================

/// Carousel ilustrasi SVG. SVG di-align ke bottomCenter:
/// kurva putih + karakter selalu terlihat di bawah,
/// kelebihan background hijau overflow ke atas (di balik AppBar).
class _IllustrationCarousel extends StatelessWidget {
  const _IllustrationCarousel({
    required this.items,
    required this.controller,
    required this.onPageChanged,
    required this.height,
  });

  final List<OnboardingItem> items;
  final CarouselSliderController controller;
  final void Function(int, CarouselPageChangedReason) onPageChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;

    return CarouselSlider(
      carouselController: controller,
      options: CarouselOptions(
        height: height,
        viewportFraction: 1.0,
        enableInfiniteScroll: true,
        autoPlay: true,
        autoPlayInterval: const Duration(seconds: 4),
        autoPlayAnimationDuration: const Duration(milliseconds: 600),
        autoPlayCurve: Curves.easeInOut,
        onPageChanged: onPageChanged,
      ),
      items: items
          .map(
            (item) => SvgPicture.asset(
              item.illustrationPath,
              width: screenWidth,
              // fitWidth mempertahankan aspect ratio SVG asli (393x431).
              // Dengan alignment bottomCenter: bagian bawah SVG (karakter +
              // kurva putih) selalu terlihat; kelebihan atas tidak terlihat
              // dan menyatu dengan AppBar hijau.
              fit: BoxFit.fitHeight,
              alignment: Alignment.bottomCenter,
              allowDrawingOutsideViewBox: true,
            ),
          )
          .toList(),
    );
  }
}

/// Teks judul + deskripsi dengan animasi fade saat slide berganti.
class _SlideText extends StatelessWidget {
  const _SlideText({required this.item});

  final OnboardingItem item;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Column(
        key: ValueKey(item.title),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              item.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              item.description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _AppColors.textSecondary,
                fontSize: 13,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Indikator titik-titik dengan animasi lebar.
class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final isActive = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 6,
          width: isActive ? 20 : 8,
          decoration: BoxDecoration(
            color: isActive
                ? _AppColors.primary
                : _AppColors.indicatorInactive,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}

/// Tombol solid – Masuk.
class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 35,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: _AppColors.primary,
          foregroundColor: _AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// Tombol outlined – Daftar.
class _OutlinedActionButton extends StatelessWidget {
  const _OutlinedActionButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 35,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: _AppColors.primary,
          side: const BorderSide(color: _AppColors.primary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// Teks legal di bagian bawah halaman.
class _LegalNotice extends StatelessWidget {
  const _LegalNotice();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: const TextStyle(
            color: _AppColors.textSecondary,
            fontSize: 12,
            height: 1.5,
          ),
          children: const [
            TextSpan(
              text: 'Dengan masuk atau mendaftar, Anda menyetujui ',
            ),
            TextSpan(
              text: 'Ketentuan Layanan dan Kebijakan Privasi',
              style: TextStyle(
                color: _AppColors.primary,
                decoration: TextDecoration.underline,
                fontWeight: FontWeight.w500,
              ),
              // TODO: tambahkan TapGestureRecognizer untuk buka URL ToS
            ),
            TextSpan(text: ' SIMAS.'),
          ],
        ),
      ),
    );
  }
}
