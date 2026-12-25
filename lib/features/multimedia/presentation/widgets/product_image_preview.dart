import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/widgets/product_image_avatar.dart';
import 'package:tienda_al_dia/features/multimedia/presentation/providers/multimedia_provider.dart';

class ProductImagePreview extends ConsumerWidget {
  const ProductImagePreview({
    required this.relativePath,
    this.size = 112,
    super.key,
  });

  final String? relativePath;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Semantics(
      label: relativePath == null
          ? 'Producto sin fotografía'
          : 'Fotografía del producto',
      child: ProductImageAvatar(
        relativeImagePath: relativePath,
        categoryIcon: Icons.photo_camera_outlined,
        size: size,
        documentsDirectory: ref.watch(documentsDirectoryProvider),
      ),
    );
  }
}
