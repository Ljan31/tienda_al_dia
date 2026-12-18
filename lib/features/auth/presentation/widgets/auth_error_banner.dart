import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_colors.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';

class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context)
        .textTheme
        .bodyMedium
        ?.copyWith(color: AppColors.onErrorBackground);

    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.errorBackground,
          borderRadius: BorderRadius.circular(AppTheme.radius),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceMd),
          child: Row(
            children: [
              const Icon(
                Icons.error_outline,
                size: AppTheme.iconSize,
                color: AppColors.onErrorBackground,
              ),
              const SizedBox(width: AppTheme.spaceSm),
              Expanded(child: Text(message, style: style)),
            ],
          ),
        ),
      ),
    );
  }
}
