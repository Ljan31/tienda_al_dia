import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/app_primary_button.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/setup_status.dart';
import 'package:tienda_al_dia/features/auth/presentation/controllers/session_controller.dart';
import 'package:tienda_al_dia/features/auth/presentation/pages/login_page.dart';
import 'package:tienda_al_dia/features/auth/presentation/pages/onboarding_page.dart';
import 'package:tienda_al_dia/features/auth/presentation/providers/auth_providers.dart';
import 'package:tienda_al_dia/features/auth/presentation/widgets/auth_error_banner.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({required this.authenticatedBuilder, super.key});

  final WidgetBuilder authenticatedBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(sessionControllerProvider, (previous, next) {
      if (previous != null && next == null) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    });

    if (ref.watch(sessionControllerProvider) != null) {
      return authenticatedBuilder(context);
    }

    return ref.watch(setupStatusProvider).when(
          loading: () => const _LoadingView(),
          error: (error, _) => _CheckFailedView(
            onRetry: () => ref.invalidate(setupStatusProvider),
          ),
          data: (status) => switch (status) {
            SetupStatus.ownerPending => const OnboardingPage(),
            SetupStatus.ready => const LoginPage(),
            SetupStatus.ownerMissing => const _OwnerMissingView(),
          },
        );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class _CheckFailedView extends StatelessWidget {
  const _CheckFailedView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthErrorBanner(
                'No se pudo leer la información de la tienda.',
              ),
              const SizedBox(height: AppTheme.spaceLg),
              AppPrimaryButton(label: 'Reintentar', onPressed: onRetry),
            ],
          ),
        ),
      ),
    );
  }
}

class _OwnerMissingView extends StatelessWidget {
  const _OwnerMissingView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(AppTheme.spaceLg),
            child: AuthErrorBanner(
              'No se encontró la cuenta del propietario. '
              'Restaura una copia de seguridad o reinstala la aplicación.',
            ),
          ),
        ),
      ),
    );
  }
}
