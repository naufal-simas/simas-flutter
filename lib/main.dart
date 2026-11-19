import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simas_mobile/app/bootstrap/app_bootstrap.dart';
import 'package:simas_mobile/app/router/app_router.dart';
import 'package:simas_mobile/app/theme/app_theme.dart';

Future<void> main() async {
  //WAJIB: pembersihan Keychain (iOS) harus selesai sebelum auth session
  //membaca token dari storage.
  await AppBootstrap.initialize();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'SIMAS',
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
