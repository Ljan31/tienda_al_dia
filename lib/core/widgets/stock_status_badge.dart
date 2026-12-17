import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_colors.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/theme/app_typography.dart';

/// Badge que muestra el estado y la cantidad de stock de un producto.
class StockStatusBadge extends StatelessWidget {
  /// Crea un [StockStatusBadge].
  const new({
    required this.stock,
    required this.minStock,
    required this.unitAbbreviation,
    super.key,
  });

  /// Stock actual en la unidad base de venta.
  final double stock;

  /// Umbral (inclusive) a partir del cual se considera stock bajo.
  final double minStock;

  /// Abreviatura de la unidad base, por ejemplo `kg` o `und`.
  final String unitAbbreviation;

  static double _round(double value) => (value * 100).roundToDouble() / 100;

  static String _formatQuantity(double value) {
    final rounded = _round(value);
    if (rounded == 0) return '0';
    return rounded == rounded.truncateToDouble()
        ? rounded.toStringAsFixed(0)
        : rounded.toStringAsFixed(2);
  }

  ({String label, Color indicator, Color background, Color text}) get _status {
    final value = _round(stock);
    if (value <= 0) {
      return (
        label: 'Agotado',
        indicator: AppColors.stockOut,
        background: AppColors.stockOutBackground,
        text: AppColors.stockOutText,
      );
    }
    if (value <= _round(minStock)) {
      return (
        label: 'Stock bajo',
        indicator: AppColors.stockLow,
        background: AppColors.stockLowBackground,
        text: AppColors.stockLowText,
      );
    }
    return (
      label: 'Disponible',
      indicator: AppColors.stockOptimal,
      background: AppColors.stockOptimalBackground,
      text: AppColors.stockOptimalText,
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = _status;
    final style = AppTypography.numeric(Theme.of(context).textTheme.labelMedium)
        .copyWith(color: status.text);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: status.background,
        borderRadius: BorderRadius.circular(AppTheme.pillRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceMd,
          vertical: AppTheme.spaceXs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: status.indicator,
                shape: BoxShape.circle,
              ),
              child: const SizedBox.square(dimension: AppTheme.iconSizeSm),
            ),
            const SizedBox(width: AppTheme.spaceSm),
            Flexible(
              child: Text(
                '${status.label} · '
                '${_formatQuantity(stock)} $unitAbbreviation',
                style: style,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
