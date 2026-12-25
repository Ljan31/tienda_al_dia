import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'shell_providers.g.dart';

enum AppTab { home, products, inventory, profile }

enum InventoryFilter { all, low, out }

@riverpod
class ShellTabController extends _$ShellTabController {
  @override
  AppTab build() => AppTab.home;

  void select(AppTab tab) => state = tab;
}

@riverpod
class InventoryFilterController extends _$InventoryFilterController {
  @override
  InventoryFilter build() => InventoryFilter.all;

  void select(InventoryFilter filter) => state = filter;
}
