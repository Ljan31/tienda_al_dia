import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';

class ProductsMessageView extends StatelessWidget {
  const ProductsMessageView({
    required this.icon,
    required this.title,
    this.message,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final detail = message;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppTheme.spaceSm,
          children: [
            Icon(icon, size: AppTheme.avatarSize, color: muted),
            Text(
              title,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (detail != null)
              Text(
                detail,
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }
}
