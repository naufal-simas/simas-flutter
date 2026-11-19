import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/core/enums/screen_size_type.dart';
import 'package:simas_mobile/core/utils/window_size_class_utils.dart';
import 'package:simas_mobile/core/widgets/app_logo.dart';

class TosPage extends StatefulWidget {
  final bool returnAgreement;

  const TosPage({super.key, this.returnAgreement = false});

  @override
  State<TosPage> createState() => _TosPageState();
}

class _TosPageState extends State<TosPage> with SingleTickerProviderStateMixin {
  late final ScrollController _scrollController;
  bool _hasReachedBottom = false;
  bool _hasEverReachedBottom = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScrollPositionChanged);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScrollPositionChanged);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScrollPositionChanged() {
    if (!_scrollController.hasClients) return;

    final scrollExtent = _scrollController.position.maxScrollExtent;
    final currentPosition = _scrollController.position.pixels;
    final threshold = scrollExtent - 50; // 50px threshold before bottom

    final wasAtBottom = _hasReachedBottom;
    final isAtBottom = currentPosition >= threshold;

    if (isAtBottom != wasAtBottom) {
      setState(() {
        _hasReachedBottom = isAtBottom;
        if (isAtBottom) {
          _hasEverReachedBottom = true;
        }
      });
    }
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSizeType = getScreenSizeType(MediaQuery.widthOf(context));
    final isAboveMedium = screenSizeType.index > ScreenSizeType.medium.index;

    return Scaffold(
      appBar: AppBar(
        title: const AppLogo(darkIcon: true),
        centerTitle: true,
        surfaceTintColor: AppColors.secondaryBlue,
        elevation: 0,
        animateColor: true,
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isAboveMedium ? 500 : double.infinity,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Text(
                  'Syarat dan Ketentuan Penggunaan Aplikasi SIMAS Mobile',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                _buildTosContent(context),
                const SizedBox(height: 100), // Extra space for bottom nav
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        elevation: 0,
        shape: CircleBorder(),
        backgroundColor: _hasReachedBottom
            ? AppColors.buttonFill
            : AppColors.primary.withValues(alpha: 0.5),
        onPressed: _hasReachedBottom ? null : _scrollToBottom,
        child: Icon(
          Icons.arrow_downward_rounded,
          color: _hasReachedBottom ? AppColors.buttonGreyText : Colors.white,
        ),
      ),
      persistentFooterButtons: widget.returnAgreement
          ? [
              SizedBox(
                width: isAboveMedium ? 500 : double.infinity,
                height: 45,
                child: ElevatedButton(
                  onPressed: _hasEverReachedBottom ? () => context.pop(true) : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.buttonFill,
                    disabledForegroundColor: AppColors.buttonGreyText,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                  child: const Text('Setuju'),
                ),
              ),
            ]
          : null,
      persistentFooterAlignment: AlignmentDirectional.center,
      persistentFooterDecoration: BoxDecoration(border: null),
    );
  }

  Widget _buildTosContent(BuildContext context) {
    return Text(
      '''
Dengan mengunduh, mengakses, atau menggunakan aplikasi SIMAS Mobile, Anda setuju untuk terikat oleh syarat dan ketentuan penggunaan berikut. Jika Anda tidak setuju dengan salah satu ketentuan ini, Anda tidak diperkenankan menggunakan aplikasi ini.

1. Penerimaan Ketentuan
Dengan mengakses dan menggunakan aplikasi SIMAS Mobile, Anda menyatakan bahwa Anda telah membaca, memahami, dan setuju untuk terikat oleh syarat dan ketentuan ini. Kami berhak mengubah, memodifikasi, atau memperbarui ketentuan ini sewaktu-waktu tanpa pemberitahuan terlebih dahulu.

2. Deskripsi Layanan
SIMAS Mobile adalah aplikasi manajemen absensi dan informasi karyawan yang dikembangkan untuk keperluan internal perusahaan. Aplikasi ini menyediakan fitur seperti absensi masuk dan keluar, riwayat absensi, notifikasi, dan fitur terkait lainnya.

3. Hak Pengguna
Anda berhak menggunakan aplikasi ini sesuai dengan ketentuan yang berlaku. Anda bertanggung jawab untuk menjaga kerahasiaan akun dan kata sandi Anda. Segala aktivitas yang terjadi di bawah akun Anda menjadi tanggung jawab Anda sepenuhnya.

4. Kewajiban Pengguna
Anda setuju untuk:
a. Tidak menggunakan aplikasi ini untuk tujuan ilegal atau tidak sah
b. Tidak mencoba mengakses akun pengguna lain
c. Tidak mengganggu atau merusak fungsi aplikasi
d. Memberikan informasi yang akurat dan up-to-date
e. Mematuhi semua hukum dan peraturan yang berlaku

5. Kebijakan Privasi
Kami mengumpulkan dan memproses data pribadi Anda sesuai dengan Kebijakan Privasi yang berlaku. Dengan menggunakan aplikasi ini, Anda memberikan persetujuan untuk pengumpulan dan penggunaan data Anda sebagaimana dijelaskan dalam kebijakan privasi kami.

6. Batasan Tanggung Jawab
Aplikasi ini disediakan "sebagaimana adanya" tanpa jaminan apa pun. Kami tidak bertanggung jawab atas kerugian langsung, tidak langsung, insidental, atau konsekuensial yang timbul dari penggunaan aplikasi ini.

7. Kekayaan Intelektual
Semua konten, desain, logo, dan fitur dalam aplikasi ini adalah milik kami atau pemberi lisensi kami dan dilindungi oleh undang-undang kekayaan intelektual yang berlaku.

8. Pengakhiran Akses
Kami berhak menangguhkan atau menghentikan akses Anda ke aplikasi ini kapan saja, dengan atau tanpa alasan, tanpa pemberitahuan terlebih dahulu.

9. Hukum yang Berlaku
Ketentuan ini diatur oleh dan ditafsirkan sesuai dengan hukum Republik Indonesia. Setiap perselisihan yang timbul dari penggunaan aplikasi ini akan diselesaikan melalui konsultasi dan negosiasi terlebih dahulu, dan jika tidak berhasil, akan dirujuk ke badan arbitrase yang berwenang.

10. Hubungi Kami
Jika Anda memiliki pertanyaan atau concerns mengenai syarat dan ketentuan ini, silakan hubungi kami melalui saluran resmi yang tersedia di aplikasi.

Terakhir diperbarui: September 2026
''',
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6),
      textAlign: TextAlign.justify,
    );
  }
}
