import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tienda_al_dia/core/database/database_provider.dart';
import 'package:tienda_al_dia/features/auth/presentation/controllers/session_controller.dart';
import 'package:tienda_al_dia/features/auth/presentation/providers/auth_providers.dart';
import 'package:tienda_al_dia/features/purchases/presentation/providers/purchases_providers.dart';
import 'package:tienda_al_dia/app/home/dashboard/data/dashboard_repository_impl.dart';
import 'package:tienda_al_dia/app/home/dashboard/domain/dashboard_entities.dart';
import 'package:tienda_al_dia/app/home/dashboard/domain/dashboard_repository.dart';
import 'package:tienda_al_dia/app/home/dashboard/domain/get_dashboard_report.dart';

part 'dashboard_providers.freezed.dart';
part 'dashboard_providers.g.dart';

@Riverpod(keepAlive: true)
DashboardRepository dashboardRepository(Ref ref) =>
    DashboardRepositoryImpl(ref.watch(appDatabaseProvider));

@riverpod
GetDashboardReport getDashboardReport(Ref ref) => GetDashboardReport(
  ref.watch(dashboardRepositoryProvider),
  ref.watch(sessionGuardProvider),
  ref.watch(authRepositoryProvider),
  ref.watch(getPurchaseHistoryProvider),
);

@freezed
abstract class DashboardFilterState with _$DashboardFilterState {
  const factory DashboardFilterState({
    @Default(PeriodPreset.today) PeriodPreset preset,
    @Default(TopSort.amount) TopSort sort,
    ({DateTime first, DateTime last})? custom,
  }) = _DashboardFilterState;
}

@riverpod
class DashboardFilter extends _$DashboardFilter {
  @override
  DashboardFilterState build() => const DashboardFilterState();

  void preset(PeriodPreset preset) => state = state.copyWith(preset: preset);

  void custom(DateTime first, DateTime last) => state = state.copyWith(
    preset: PeriodPreset.custom,
    custom: (first: first, last: last),
  );

  void sort(TopSort sort) => state = state.copyWith(sort: sort);
}

/// Contador que sube con cada escritura confirmada en la base.
@riverpod
Stream<int> dashboardRevision(Ref ref) {
  var revision = 0;
  return ref
      .watch(dashboardRepositoryProvider)
      .watchChanges()
      .map((_) => ++revision);
}

@riverpod
Future<DashboardReport> dashboardReport(Ref ref) async {
  ref
    ..watch(dashboardRevisionProvider)
    ..watch(sessionControllerProvider);
  final filter = ref.watch(dashboardFilterProvider);
  final result = await ref.watch(getDashboardReportProvider)(
    periodRange(filter.preset, DateTime.now(), custom: filter.custom),
    filter.sort,
  );
  return result.fold((failure) => throw failure, (report) => report);
}
