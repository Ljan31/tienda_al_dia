import 'package:material_ui/material_ui.dart';

const _icons = <String, IconData>{
  'local_drink': Icons.local_drink_outlined,
  'sports_bar': Icons.sports_bar_outlined,
  'cleaning_services': Icons.cleaning_services_outlined,
  'soap': Icons.soap_outlined,
  'shopping_basket': Icons.shopping_basket_outlined,
  'inventory_2': Icons.inventory_2_outlined,
  'cookie': Icons.cookie_outlined,
  'icecream': Icons.icecream_outlined,
  'coffee': Icons.coffee_outlined,
  'restaurant': Icons.restaurant_outlined,
  'eco': Icons.eco_outlined,
};

IconData categoryIconFor(String iconName) =>
    _icons[iconName] ?? Icons.category_outlined;
