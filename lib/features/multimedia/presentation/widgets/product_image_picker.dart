import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/app_primary_button.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/image_origin.dart';
import 'package:tienda_al_dia/features/multimedia/domain/failures/multimedia_failure.dart';
import 'package:tienda_al_dia/features/multimedia/presentation/providers/multimedia_provider.dart';
import 'package:tienda_al_dia/features/multimedia/presentation/widgets/product_image_preview.dart';

class ProductImagePicker extends ConsumerStatefulWidget {
  const ProductImagePicker({
    required this.initialPath,
    required this.onChanged,
    this.productId,
    super.key,
  });

  final String? initialPath;
  final String? productId;
  final ValueChanged<String?> onChanged;

  @override
  ConsumerState<ProductImagePicker> createState() => _ProductImagePickerState();
}

class _ProductImagePickerState extends ConsumerState<ProductImagePicker> {
  late final String? _originalPath = widget.initialPath;
  late String? _currentPath = widget.initialPath;
  ImageOrigin? _processing;
  String? _error;

  bool get _busy => _processing != null;

  Future<void> _attach(ImageOrigin origin) async {
    setState(() {
      _processing = origin;
      _error = null;
    });

    final result = await ref.read(attachProductImageProvider)(
      origin,
      productId: widget.productId,
    );
    if (!mounted) return;

    result.fold(
      (failure) => setState(() {
        _processing = null;
        _error = _messageFor(failure, origin);
      }),
      (image) {
        if (image == null) {
          setState(() => _processing = null);
          return;
        }
        final replaced = _currentPath;
        setState(() {
          _processing = null;
          _currentPath = image.relativePath;
        });
        widget.onChanged(image.relativePath);
        _discardUnsavedSessionImage(replaced);
      },
    );
  }

  void _remove() {
    final replaced = _currentPath;
    setState(() {
      _currentPath = null;
      _error = null;
    });
    widget.onChanged(null);
    _discardUnsavedSessionImage(replaced);
  }

  /// Solo borra archivos creados en esta sesión de edición y nunca persistidos.
  /// El archivo original del producto lo elimina Products tras guardar.
  void _discardUnsavedSessionImage(String? path) {
    if (path == null || path == _originalPath) return;
    ref.read(deleteProductImageProvider)(path);
  }

  static String _messageFor(MultimediaFailure failure, ImageOrigin origin) {
    if (failure is MediaPermissionDeniedFailure &&
        origin == ImageOrigin.camera) {
      return '${failure.message} También puedes elegir una foto de la galería.';
    }
    return failure.message;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasImage = _currentPath != null;
    final error = _error;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppTheme.spaceMd,
          children: [
            Text('Fotografía (opcional)', style: theme.textTheme.titleSmall),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppTheme.spaceLg,
              children: [
                ProductImagePreview(relativePath: _currentPath),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppTheme.spaceSm,
                    children: [
                      AppPrimaryButton(
                        label: hasImage ? 'Tomar otra foto' : 'Tomar foto',
                        icon: Icons.photo_camera_outlined,
                        isLoading: _processing == ImageOrigin.camera,
                        onPressed: _busy
                            ? null
                            : () => _attach(ImageOrigin.camera),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(64, AppTheme.buttonHeight),
                        ),
                        onPressed: _busy
                            ? null
                            : () => _attach(ImageOrigin.gallery),
                        icon: _processing == ImageOrigin.gallery
                            ? const SizedBox.square(
                                dimension: AppTheme.iconSize,
                                child: CircularProgressIndicator(
                                  strokeWidth: AppTheme.spinnerStroke,
                                ),
                              )
                            : const Icon(
                                Icons.photo_library_outlined,
                                size: AppTheme.iconSize,
                              ),
                        label: Text(hasImage ? 'Elegir otra' : 'Galería'),
                      ),
                      if (hasImage)
                        TextButton.icon(
                          onPressed: _busy ? null : _remove,
                          icon: const Icon(
                            Icons.delete_outline,
                            size: AppTheme.iconSize,
                          ),
                          label: const Text('Quitar imagen'),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (_busy)
              Text(
                'Optimizando imagen…',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            if (error != null)
              Text(
                error,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
