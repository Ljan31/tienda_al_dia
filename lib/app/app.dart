import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/app/shell/app_shell.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/features/auth/presentation/pages/auth_gate.dart';

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TiendaAlDía',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: AuthGate(authenticatedBuilder: (_) => const AppShell()),
    );
  }
}
