import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/app/session/session_providers.dart';
import 'package:tienda_al_dia/features/products/presentation/widgets/products_message_view.dart';

/// Protege una pantalla administrativa según el rol que informa Auth.
class OwnerOnly extends ConsumerWidget {
  const OwnerOnly({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(currentAppUserProvider)?.isOwner ?? false) return child;

    return Scaffold(
      appBar: AppBar(title: const Text('Acceso restringido')),
      body: const ProductsMessageView(
        icon: Icons.lock_outline,
        title: 'Acceso restringido',
        message: 'Solo el propietario puede acceder a esta sección.',
      ),
    );
  }
}
