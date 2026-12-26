import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/app/session/owner_only.dart';
import 'package:tienda_al_dia/app/session/session_providers.dart';
import 'package:tienda_al_dia/core/theme/app_colors.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/features/auth/presentation/controllers/session_controller.dart';
import 'package:tienda_al_dia/features/auth/presentation/pages/user_management_page.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Cerrar sesión?'),
        content: const Text(
          'Tus datos y usuarios se conservan. Volverás a la pantalla de acceso.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    ref.read(sessionControllerProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentAppUserProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil y configuración')),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        children: [
          if (user != null)
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(AppTheme.spaceLg),
                leading: const Icon(
                  Icons.person_outline,
                  size: AppTheme.avatarSize * 0.6,
                  color: AppColors.primary,
                ),
                title: Text(user.name, style: theme.textTheme.titleMedium),
                subtitle: Text(user.roleLabel),
              ),
            ),
          const SizedBox(height: AppTheme.spaceLg),
          if (user?.isOwner ?? false)
            Card(
              child: ListTile(
                leading: const Icon(Icons.group_outlined),
                title: const Text('Gestionar usuarios'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        const OwnerOnly(child: UserManagementPage()),
                  ),
                ),
              ),
            ),
          const SizedBox(height: AppTheme.spaceLg),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(64, AppTheme.buttonHeight),
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
            ),
            onPressed: () => _confirmLogout(context, ref),
            icon: const Icon(Icons.logout, size: AppTheme.iconSize),
            label: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
  }
}
