import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/app/app.dart';
import 'package:tienda_al_dia/core/auth/auth_current_user_gateway.dart';
import 'package:tienda_al_dia/features/products/presentation/providers/products_provider.dart';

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
