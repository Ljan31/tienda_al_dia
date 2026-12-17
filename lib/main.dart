import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';

// void main() {
//   // runApp(const MainApp());
//   GoogleFonts.config.allowRuntimeFetching = false;
//   runApp(MaterialApp(theme: AppTheme.light, home: const Scaffold()));
// }

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Evita descargar fuentes desde Internet.
  GoogleFonts.config.allowRuntimeFetching = false;

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const Scaffold(body: Center(child: Text('Tienda al Día'))),
    );
  }
}
