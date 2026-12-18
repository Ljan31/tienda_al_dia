import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/app_primary_button.dart';
import 'package:tienda_al_dia/core/widgets/app_text_field.dart';
import 'package:tienda_al_dia/features/auth/domain/utils/either_extensions.dart';
import 'package:tienda_al_dia/features/auth/presentation/providers/auth_providers.dart';
import 'package:tienda_al_dia/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:tienda_al_dia/features/auth/presentation/widgets/auth_layout.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _name = TextEditingController();
  final _pin = TextEditingController();
  final _confirmation = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _pin.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    final result = await ref.read(setupOwnerUseCaseProvider)(
      name: _name.text,
      pin: _pin.text,
      pinConfirmation: _confirmation.text,
    );
    if (!mounted) return;
    final failure = result.failureOrNull;
    if (failure == null) {
      ref.invalidate(setupStatusProvider);
      return;
    }
    setState(() {
      _submitting = false;
      _error = failure.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppTheme.spaceMd);
    final error = _error;

    return AuthLayout(
      title: 'Configura tu tienda',
      subtitle: 'Crea tu cuenta de propietario. Con este PIN '
          'administrarás empleados, compras y respaldos.',
      children: [
        AppTextField(
          label: 'Nombre del propietario',
          controller: _name,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
        ),
        gap,
        AppTextField(
          label: 'PIN (mínimo 4 dígitos)',
          controller: _pin,
          obscureText: true,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
        ),
        gap,
        AppTextField(
          label: 'Confirmar PIN',
          controller: _confirmation,
          obscureText: true,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _submit(),
        ),
        if (error != null) ...[gap, AuthErrorBanner(error)],
        const SizedBox(height: AppTheme.spaceLg),
        AppPrimaryButton(
          label: 'Guardar y continuar',
          icon: Icons.check,
          isLoading: _submitting,
          onPressed: _submit,
        ),
      ],
    );
  }
}
