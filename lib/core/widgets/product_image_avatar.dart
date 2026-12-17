import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:tienda_al_dia/core/theme/app_colors.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';

/// Miniatura de un producto, con el ícono de su categoría como respaldo.
class ProductImageAvatar extends StatefulWidget {
  /// Crea un [ProductImageAvatar].
  const new({
    required this.relativeImagePath,
    required this.categoryIcon,
    this.size = AppTheme.avatarSize,
    this.documentsDirectory = getApplicationDocumentsDirectory,
    super.key,
  });

  /// Ruta relativa al directorio de documentos, por ejemplo `products/a.jpg`.
  final String? relativeImagePath;

  /// Ícono a mostrar cuando no hay imagen disponible.
  final IconData categoryIcon;

  /// Lado del avatar en dp.
  final double size;

  /// Proveedor del directorio base. Reemplazable en pruebas.
  final Future<Directory> Function() documentsDirectory;

  @override
  State<ProductImageAvatar> createState() => _ProductImageAvatarState();
}

class _ProductImageAvatarState extends State<ProductImageAvatar> {
  late Future<File?> _file = _resolve();

  @override
  void didUpdateWidget(ProductImageAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.relativeImagePath != widget.relativeImagePath ||
        oldWidget.documentsDirectory != widget.documentsDirectory) {
      _file = _resolve();
    }
  }

  Future<File?> _resolve() async {
    final relative = widget.relativeImagePath?.trim();
    if (relative == null || relative.isEmpty) return null;

    try {
      final root = (await widget.documentsDirectory()).path;
      final absolute = p.normalize(p.join(root, relative));
      if (!p.isWithin(root, absolute)) return null;

      final file = File(absolute);
      return file.existsSync() ? file : null;
    } on Exception {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fallback = _CategoryPlaceholder(
      icon: widget.categoryIcon,
      size: widget.size,
    );
    final cacheWidth = (widget.size * MediaQuery.devicePixelRatioOf(context))
        .round();

    return SizedBox.square(
      dimension: widget.size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        child: FutureBuilder<File?>(
          future: _file,
          builder: (context, snapshot) {
            final file = snapshot.data;
            if (snapshot.connectionState != ConnectionState.done ||
                file == null) {
              return fallback;
            }
            return Image(
              image: ResizeImage(
                FileImage(file),
                width: cacheWidth,
                height: cacheWidth,
                policy: ResizeImagePolicy.fit,
              ),
              width: widget.size,
              height: widget.size,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => fallback,
            );
          },
        ),
      ),
    );
  }
}

class _CategoryPlaceholder extends StatelessWidget {
  const new({required this.icon, required this.size});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Icon(
          icon,
          size: size * AppTheme.avatarIconRatio,
          color: AppColors.primaryDark,
        ),
      ),
    );
  }
}
