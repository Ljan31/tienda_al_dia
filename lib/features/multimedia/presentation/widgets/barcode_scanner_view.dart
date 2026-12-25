import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tienda_al_dia/core/theme/app_colors.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';

class BarcodeScannerView extends StatelessWidget {
  const BarcodeScannerView({required this.controller, super.key});

  final MobileScannerController controller;

  static const _readingAreaWidth = 280.0;
  static const _readingAreaHeight = 170.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(controller: controller),
        IgnorePointer(
          child: Center(
            child: SizedBox(
              width: _readingAreaWidth,
              height: _readingAreaHeight,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                  border: Border.all(color: AppColors.onAccent, width: 3),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: AppTheme.spaceLg,
          right: AppTheme.spaceLg,
          bottom: AppTheme.spaceLg * 2,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.textPrimary.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(AppTheme.radius),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spaceMd),
                child: Text(
                  'Coloca el código de barras dentro del recuadro',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.onAccent,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
