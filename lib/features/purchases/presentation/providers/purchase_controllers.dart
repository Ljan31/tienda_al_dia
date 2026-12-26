import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tienda_al_dia/features/auth/presentation/controllers/session_controller.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/purchase.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/purchase_line.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/purchases_query.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/register_purchase_params.dart';
import 'package:tienda_al_dia/features/purchases/domain/failures/purchases_failure.dart';
import 'package:tienda_al_dia/features/sales/domain/services/sale_money.dart';
import 'package:tienda_al_dia/features/purchases/presentation/providers/purchases_providers.dart';

part 'purchase_controllers.freezed.dart';
part 'purchase_controllers.g.dart';

@freezed
abstract class PurchaseDraft with _$PurchaseDraft {
  const factory PurchaseDraft({
    @Default('') String supplier,
    @Default(<PurchaseLine>[]) List<PurchaseLine> lines,
    @Default(false) bool isSubmitting,
  }) = _PurchaseDraft;

  const PurchaseDraft._();

  double get total => SaleMoney.sum(lines.map((line) => line.totalPackageCost));
}

@Riverpod(keepAlive: true)
class PurchaseDraftController extends _$PurchaseDraftController {
  @override
  PurchaseDraft build() {
    // ref.watch(sessionControllerProvider.select((user) => user?.id));
    ref.watch(sessionControllerProvider);
    return const PurchaseDraft();
  }

  void setSupplier(String value) => state = state.copyWith(supplier: value);

  void add(PurchaseLine line) =>
      state = state.copyWith(lines: [...state.lines, line]);

  void removeAt(int index) =>
      state = state.copyWith(lines: [...state.lines]..removeAt(index));

  Future<Either<PurchasesFailure, String>> submit() async {
    final user = ref.read(sessionControllerProvider);
    if (user == null) return left(const PurchaseUnauthorizedFailure());
    if (state.isSubmitting) {
      return left(
        const PurchaseQuantityFailure('La compra ya se está registrando.'),
      );
    }

    state = state.copyWith(isSubmitting: true);
    try {
      final result = await ref.read(registerPurchaseProvider)(
        RegisterPurchaseParams(
          userId: user.id,
          supplierName: state.supplier,
          items: [
            for (final line in state.lines)
              RegisterPurchaseItemParams(
                productId: line.productId,
                purchaseUnitId: line.purchaseUnit.id,
                expectedBaseUnitId: line.baseUnit.id,
                packagesQuantity: line.packagesQuantity,
                conversionFactor: line.conversionFactor,
                totalPackageCost: line.totalPackageCost,
              ),
          ],
        ),
      );
      if (result.isRight()) {
        state = const PurchaseDraft();
        ref
          ..invalidate(purchaseHistoryProvider)
          ..invalidate(dailyPurchasesSummaryProvider);
      }
      return result;
    } finally {
      state = state.copyWith(isSubmitting: false);
    }
  }
}

@riverpod
class PurchaseFilter extends _$PurchaseFilter {
  @override
  PurchasesQuery build() => const PurchasesQuery();

  void supplier(String value) => state = state.copyWith(supplier: value);

  void dates(DateTime? from, DateTime? to) =>
      state = state.copyWith(from: from, to: to);
}

typedef PurchasePage = ({List<Purchase> items, bool hasMore});

@riverpod
class PurchaseHistory extends _$PurchaseHistory {
  bool _loadingMore = false;

  @override
  Future<PurchasePage> build() => _fetch(ref.watch(purchaseFilterProvider), 0);

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || _loadingMore) return;
    _loadingMore = true;
    final filter = ref.read(purchaseFilterProvider);
    try {
      final next = await _fetch(filter, current.items.length);
      if (!ref.mounted || filter != ref.read(purchaseFilterProvider)) return;
      state = AsyncData((
        items: [...current.items, ...next.items],
        hasMore: next.hasMore,
      ));
    } finally {
      _loadingMore = false;
    }
  }

  Future<PurchasePage> _fetch(PurchasesQuery filter, int offset) async {
    final query = filter.copyWith(offset: offset);
    final result = await ref.read(getPurchaseHistoryProvider)(query);
    return result.fold(
      (failure) => throw failure,
      (items) => (items: items, hasMore: items.length == query.limit),
    );
  }
}
