import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_colors.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';

/// Botón de acción principal de la app.
class AppPrimaryButton extends StatelessWidget {
  /// Crea un [AppPrimaryButton].
  const new({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.useSecondaryColor = false,
    this.expand = true,
    super.key,
  });

  /// Texto del botón.
  final String label;

  /// Acción al tocar. Si es `null`, el botón se muestra deshabilitado.
  final VoidCallback? onPressed;

  /// Ícono opcional a la izquierda del texto.
  final IconData? icon;

  /// Muestra un spinner y bloquea los toques.
  final bool isLoading;

  /// Usa el color de compras/inventario en lugar del de ventas.
  final bool useSecondaryColor;

  /// Ocupa todo el ancho disponible. Usar `false` dentro de un [Row].
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final background = useSecondaryColor
        ? AppColors.secondary
        : AppColors.primary;

    final button = ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: background,
        disabledBackgroundColor: isLoading ? background : null,
      ),
      child: isLoading
          ? SizedBox.square(
              dimension: AppTheme.iconSize,
              child: CircularProgressIndicator(
                strokeWidth: AppTheme.spinnerStroke,
                color: AppColors.onAccent,
                semanticsLabel: '$label, cargando',
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: AppTheme.iconSize),
                  const SizedBox(width: AppTheme.spaceSm),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
