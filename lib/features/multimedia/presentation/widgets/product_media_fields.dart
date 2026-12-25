import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/features/multimedia/presentation/widgets/product_barcode_field.dart';
import 'package:tienda_al_dia/features/multimedia/presentation/widgets/product_image_picker.dart';

/// Compatibles con `ProductMediaFieldBuilder` de Products.
Widget buildBarcodeField(
  BuildContext context,
  String? value,
  ValueChanged<String?> onChanged, {
  String? productId,
}) => ProductBarcodeField(
  initialValue: value,
  productId: productId,
  onChanged: onChanged,
);

Widget buildPhotoField(
  BuildContext context,
  String? value,
  ValueChanged<String?> onChanged, {
  String? productId,
}) => ProductImagePicker(
  initialPath: value,
  productId: productId,
  onChanged: onChanged,
);
