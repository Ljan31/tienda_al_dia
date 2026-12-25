import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/auth/auth_current_user_gateway.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/features/auth/presentation/pages/auth_gate.dart';
import 'package:tienda_al_dia/features/auth/presentation/pages/user_management_page.dart';
import 'package:tienda_al_dia/features/multimedia/presentation/pages/barcode_scanner_page.dart';
import 'package:tienda_al_dia/features/products/presentation/pages/products_page.dart';
import 'package:tienda_al_dia/features/products/presentation/providers/products_provider.dart';

// void main() {
//   // runApp(const MainApp());
//   GoogleFonts.config.allowRuntimeFetching = false;
//   runApp(MaterialApp(theme: AppTheme.light, home: const Scaffold()));
// }

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Evita descargar fuentes desde Internet.
  GoogleFonts.config.allowRuntimeFetching = false;

  runApp(
    ProviderScope(
      overrides: [
        currentUserGatewayProvider.overrideWith(
          (ref) => AuthCurrentUserGateway(ref),
        ),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // home: const Scaffold(body: Center(child: Text('Tienda al Día'))),
      // home: AuthGate(authenticatedBuilder: (_) => const DashboardPage()),
      home: AuthGate(authenticatedBuilder: (_) => const ProductsPage()),
      // home: AuthGate(
      //   authenticatedBuilder: (_) =>
      //       const Scaffold(body: Center(child: Text('Tienda al Día logueado'))),
      // ),
    );
  }
}
