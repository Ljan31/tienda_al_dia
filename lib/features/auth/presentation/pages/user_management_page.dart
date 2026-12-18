import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_colors.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/app_primary_button.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/permission.dart';
import 'package:tienda_al_dia/features/auth/domain/utils/either_extensions.dart';
import 'package:tienda_al_dia/features/auth/presentation/controllers/user_management_controller.dart';
import 'package:tienda_al_dia/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:tienda_al_dia/features/auth/presentation/widgets/credentials_dialog.dart';
import 'package:tienda_al_dia/features/auth/presentation/widgets/permission_gate.dart';
import 'package:tienda_al_dia/features/auth/presentation/widgets/user_role_label.dart';

class UserManagementPage extends StatelessWidget {
  const UserManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PermissionGate(
      permission: Permission.manageUsers,
      child: _UserManagementView(),
    );
  }
}

enum _UserAction { rename, changePin, toggleActive }

class _UserManagementView extends ConsumerWidget {
  const _UserManagementView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(userManagementControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Usuarios')),
      body: users.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => const Padding(
          padding: EdgeInsets.all(AppTheme.spaceLg),
          child: AuthErrorBanner('No se pudo cargar la lista de usuarios.'),
        ),
        data: (list) => ListView.separated(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppTheme.spaceSm),
          itemBuilder: (context, index) => _UserCard(user: list[index]),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          child: AppPrimaryButton(
            label: 'Nuevo empleado',
            icon: Icons.person_add_alt_1,
            onPressed: () => _create(context, ref),
          ),
        ),
      ),
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => CredentialsDialog(
        title: 'Nuevo empleado',
        submitLabel: 'Crear',
        askName: true,
        askPin: true,
        onSubmit: (name, pin, confirmation) async {
          final result = await ref
              .read(userManagementControllerProvider.notifier)
              .createCashier(
                name: name,
                pin: pin,
                pinConfirmation: confirmation,
              );
          return result.failureOrNull;
        },
      ),
    );
    if (created ?? false) {
      if (context.mounted) _notify(context, 'Empleado creado.');
    }
  }
}

class _UserCard extends ConsumerWidget {
  const _UserCard({required this.user});

  final AuthUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = user.isActive ? user.role.label : '${user.role.label} · '
        'Desactivado';

    return Card(
      child: ListTile(
        leading: Icon(
          user.isOwner ? Icons.storefront_outlined : Icons.person_outline,
          color: user.isActive ? null : AppColors.disabledForeground,
        ),
        title: Text(user.name),
        subtitle: Text(status),
        trailing: user.isOwner
            ? null
            : PopupMenuButton<_UserAction>(
                tooltip: 'Acciones',
                onSelected: (action) => _handle(context, ref, action),
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: _UserAction.rename,
                    child: Text('Cambiar nombre'),
                  ),
                  const PopupMenuItem(
                    value: _UserAction.changePin,
                    child: Text('Cambiar PIN'),
                  ),
                  PopupMenuItem(
                    value: _UserAction.toggleActive,
                    child: Text(user.isActive ? 'Desactivar' : 'Activar'),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _handle(
    BuildContext context,
    WidgetRef ref,
    _UserAction action,
  ) async {
    final controller = ref.read(userManagementControllerProvider.notifier);

    switch (action) {
      case _UserAction.rename:
        final done = await showDialog<bool>(
          context: context,
          builder: (_) => CredentialsDialog(
            title: 'Cambiar nombre',
            submitLabel: 'Guardar',
            askName: true,
            initialName: user.name,
            onSubmit: (name, _, _) async =>
                (await controller.rename(userId: user.id, name: name))
                    .failureOrNull,
          ),
        );
        if ((done ?? false) && context.mounted) {
          _notify(context, 'Nombre actualizado.');
        }
      case _UserAction.changePin:
        final done = await showDialog<bool>(
          context: context,
          builder: (_) => CredentialsDialog(
            title: 'Cambiar PIN de ${user.name}',
            submitLabel: 'Guardar',
            askPin: true,
            onSubmit: (_, pin, confirmation) async => (await controller
                    .changePin(
                      userId: user.id,
                      pin: pin,
                      pinConfirmation: confirmation,
                    ))
                .failureOrNull,
          ),
        );
        if ((done ?? false) && context.mounted) {
          _notify(context, 'PIN actualizado.');
        }
      case _UserAction.toggleActive:
        await _toggleActive(context, controller);
    }
  }

  Future<void> _toggleActive(
    BuildContext context,
    UserManagementController controller,
  ) async {
    final activating = !user.isActive;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(activating ? 'Activar empleado' : 'Desactivar empleado'),
        content: Text(
          activating
              ? '${user.name} podrá volver a iniciar sesión.'
              : '${user.name} ya no podrá iniciar sesión.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(activating ? 'Activar' : 'Desactivar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final result = await controller.setActive(
      userId: user.id,
      isActive: activating,
    );
    if (!context.mounted) return;
    _notify(
      context,
      result.failureOrNull?.message ??
          (activating ? 'Empleado activado.' : 'Empleado desactivado.'),
    );
  }
}

void _notify(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}
