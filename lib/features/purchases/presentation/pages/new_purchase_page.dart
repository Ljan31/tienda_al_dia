import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/app_primary_button.dart';
import 'package:tienda_al_dia/core/widgets/app_text_field.dart';
import 'package:tienda_al_dia/core/widgets/currency_text.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/purchase_line.dart';
import 'package:tienda_al_dia/features/purchases/presentation/providers/purchase_controllers.dart';
import 'package:tienda_al_dia/features/purchases/presentation/pages/purchase_line_page.dart';
import 'package:tienda_al_dia/features/purchases/presentation/widgets/purchase_line_card.dart';

class NewPurchasePage extends ConsumerStatefulWidget {
  const NewPurchasePage({super.key});

  @override
  ConsumerState<NewPurchasePage> createState() => _NewPurchasePageState();
}

class _NewPurchasePageState extends ConsumerState<NewPurchasePage> {
  late final _supplier = TextEditingController(
    text: ref.read(purchaseDraftControllerProvider).supplier,
  );

  @override
  void dispose() {
    _supplier.dispose();
    super.dispose();
  }

  Widget _card(PurchaseLine line, {VoidCallback? onRemove}) => PurchaseLineCard(
    productName: line.productName,
    packages: line.packagesQuantity,
    purchaseUnit: line.purchaseUnit.name,
    factor: line.conversionFactor,
    total: line.totalBaseQuantity,
    baseUnit: line.baseUnit.abbreviation,
    cost: line.totalPackageCost,
    unitCost: line.unitCost,
    onRemove: onRemove,
  );

  Widget _total(double total) => Row(
    children: [
      Expanded(
        child: Text(
          'Total de la compra',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      CurrencyText(total, style: Theme.of(context).textTheme.headlineSmall),
    ],
  );

  Future<void> _addLine() async {
    final line = await Navigator.of(context).push(
      MaterialPageRoute<PurchaseLine>(builder: (_) => const PurchaseLinePage()),
    );
    if (line != null && mounted) {
      ref.read(purchaseDraftControllerProvider.notifier).add(line);
    }
  }

  Future<void> _confirm() async {
    FocusScope.of(context).unfocus();
    final draft = ref.read(purchaseDraftControllerProvider);
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Confirmar compra'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppTheme.spaceSm,
          children: [
            if (draft.supplier.trim().isNotEmpty)
              Text('Proveedor: ${draft.supplier.trim()}'),
            for (final line in draft.lines) _card(line),
            _total(draft.total),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Volver'),
          ),
          AppPrimaryButton(
            label: 'Registrar',
            useSecondaryColor: true,
            expand: false,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (accepted != true || !mounted) return;

    final result = await ref
        .read(purchaseDraftControllerProvider.notifier)
        .submit();
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    result.fold<void>(
      (failure) =>
          messenger.showSnackBar(SnackBar(content: Text(failure.message))),
      (_) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Compra registrada.')),
        );
        Navigator.of(context).pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(purchaseDraftControllerProvider);
    final controller = ref.read(purchaseDraftControllerProvider.notifier);

    return PopScope(
      canPop: !draft.isSubmitting,
      child: Scaffold(
        appBar: AppBar(title: const Text('Nueva compra')),
        body: ListView(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          children: [
            AppTextField(
              label: 'Proveedor (opcional)',
              controller: _supplier,
              textCapitalization: TextCapitalization.words,
              onChanged: controller.setSupplier,
            ),
            const SizedBox(height: AppTheme.spaceMd),
            for (final (index, line) in draft.lines.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: AppTheme.spaceSm),
                child: _card(
                  line,
                  onRemove: draft.isSubmitting
                      ? null
                      : () => controller.removeAt(index),
                ),
              ),
            OutlinedButton.icon(
              onPressed: draft.isSubmitting ? null : _addLine,
              icon: const Icon(Icons.add),
              label: const Text('Agregar producto'),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spaceLg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: AppTheme.spaceSm,
              children: [
                _total(draft.total),
                AppPrimaryButton(
                  label: 'Revisar y confirmar',
                  useSecondaryColor: true,
                  isLoading: draft.isSubmitting,
                  onPressed: draft.lines.isEmpty ? null : _confirm,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
