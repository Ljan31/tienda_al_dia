import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_colors.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/app_primary_button.dart';
import 'package:tienda_al_dia/core/widgets/app_text_field.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';
import 'package:tienda_al_dia/features/auth/domain/failures/auth_failure.dart';
import 'package:tienda_al_dia/features/auth/domain/utils/either_extensions.dart';
import 'package:tienda_al_dia/features/auth/presentation/controllers/session_controller.dart';
import 'package:tienda_al_dia/features/auth/presentation/providers/auth_providers.dart';
import 'package:tienda_al_dia/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:tienda_al_dia/features/auth/presentation/widgets/auth_layout.dart';
import 'package:tienda_al_dia/features/auth/presentation/widgets/user_role_label.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _pin = TextEditingController();
  String? _selectedUserId;
  String? _error;
  bool _submitting = false;
  DateTime? _lockedUntil;
  Timer? _ticker;

  int get _lockSeconds {
    final until = _lockedUntil;
    if (until == null) return 0;
    final millis = until.difference(DateTime.now()).inMilliseconds;
    return millis <= 0 ? 0 : (millis / 1000).ceil();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _pin.dispose();
    super.dispose();
  }

  void _select(AuthUser user) {
    _ticker?.cancel();
    _pin.clear();
    setState(() {
      _selectedUserId = user.id;
      _error = null;
      _lockedUntil = null;
    });
  }

  void _startLockout(Duration remaining) {
    _ticker?.cancel();
    _lockedUntil = DateTime.now().add(remaining);
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_lockSeconds == 0) {
        timer.cancel();
        setState(() => _lockedUntil = null);
      } else {
        setState(() {});
      }
    });
  }

  Future<void> _submit(String userId) async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    final result = await ref.read(sessionControllerProvider.notifier).login(
          userId: userId,
          pin: _pin.text,
        );
    if (!mounted) return;
    final failure = result.failureOrNull;
    if (failure == null) return;

    _pin.clear();
    if (failure is LockedOutFailure) _startLockout(failure.remaining);
    setState(() {
      _submitting = false;
      _error = failure.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final users = ref.watch(loginUsersProvider);

    return AuthLayout(
      title: 'Iniciar sesión',
      subtitle: 'Elige tu usuario e ingresa tu PIN.',
      children: [
        users.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => const AuthErrorBanner(
            'No se pudo cargar la lista de usuarios.',
          ),
          data: _buildForm,
        ),
      ],
    );
  }

  Widget _buildForm(List<AuthUser> users) {
    final selectedId = _selectedUserId ?? users.firstOrNull?.id;
    final locked = _lockSeconds > 0;
    final message = locked
        ? 'Demasiados intentos fallidos. Espera $_lockSeconds s.'
        : _error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final user in users)
          Padding(
            padding: const EdgeInsets.only(bottom: AppTheme.spaceSm),
            child: _UserTile(
              user: user,
              selected: user.id == selectedId,
              onTap: () => _select(user),
            ),
          ),
        const SizedBox(height: AppTheme.spaceMd),
        AppTextField(
          label: 'PIN',
          controller: _pin,
          obscureText: true,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          enabled: !locked,
          onFieldSubmitted: (_) {
            if (selectedId != null && !locked) _submit(selectedId);
          },
        ),
        if (message != null) ...[
          const SizedBox(height: AppTheme.spaceMd),
          AuthErrorBanner(message),
        ],
        const SizedBox(height: AppTheme.spaceLg),
        AppPrimaryButton(
          label: 'Ingresar',
          icon: Icons.login,
          isLoading: _submitting,
          onPressed:
              selectedId == null || locked ? null : () => _submit(selectedId),
        ),
      ],
    );
  }
}

class _UserTile extends StatelessWidget {
  const _UserTile({
    required this.user,
    required this.selected,
    required this.onTap,
  });

  final AuthUser user;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: selected ? AppColors.primaryLight : null,
      child: ListTile(
        onTap: onTap,
        selected: selected,
        selectedColor: AppColors.primaryDark,
        leading: Icon(
          user.isOwner ? Icons.storefront_outlined : Icons.person_outline,
        ),
        title: Text(user.name),
        subtitle: Text(user.role.label),
        trailing: selected ? const Icon(Icons.check_circle) : null,
      ),
    );
  }
}
