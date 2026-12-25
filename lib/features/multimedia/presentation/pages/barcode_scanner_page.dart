import 'dart:async';

import 'package:fpdart/fpdart.dart' show Either;
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tienda_al_dia/core/theme/app_colors.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/app_primary_button.dart';
import 'package:tienda_al_dia/features/multimedia/data/datasources/barcode_scanner_datasource.dart';
import 'package:tienda_al_dia/features/multimedia/data/repositories/barcode_repository_impl.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/scanned_barcode.dart';
import 'package:tienda_al_dia/features/multimedia/domain/failures/multimedia_failure.dart';
import 'package:tienda_al_dia/features/multimedia/domain/services/barcode_scan_session.dart';
import 'package:tienda_al_dia/features/multimedia/domain/usecases/scan_barcode.dart';
import 'package:tienda_al_dia/features/multimedia/presentation/widgets/barcode_scanner_view.dart';

enum _Phase { scanning, confirming, failed }

/// Devuelve el código elegido con `Navigator.pop`, o `null` si se cancela.
class BarcodeScannerPage extends StatefulWidget {
  const BarcodeScannerPage({super.key});

  static Future<String?> open(BuildContext context) => Navigator.of(
    context,
  ).push<String>(MaterialPageRoute(builder: (_) => const BarcodeScannerPage()));

  @override
  State<BarcodeScannerPage> createState() => _BarcodeScannerPageState();
}

class _BarcodeScannerPageState extends State<BarcodeScannerPage>
    with WidgetsBindingObserver {
  late final MobileScannerController _controller;
  late final MobileScannerSource _source;
  late final BarcodeRepositoryImpl _repository;
  StreamSubscription<Either<MultimediaFailure, ScannedBarcode>>? _subscription;

  _Phase _phase = _Phase.scanning;
  ScannedBarcode? _detected;
  MultimediaFailure? _failure;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController(
      formats: MobileScannerSource.supportedFormats,
    );
    _source = MobileScannerSource(_controller);
    _repository = BarcodeRepositoryImpl(_source, BarcodeScanSession());
    _subscription = ScanBarcode(_repository)().listen(_onResult);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_subscription?.cancel());
    unawaited(_shutdown());
    super.dispose();
  }

  Future<void> _shutdown() async {
    await _source.dispose();
    await _controller.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_phase != _Phase.scanning) return;
    if (state == AppLifecycleState.resumed) {
      unawaited(_repository.resume());
    } else {
      unawaited(_repository.pause());
    }
  }

  void _onResult(Either<MultimediaFailure, ScannedBarcode> result) {
    if (!mounted || _phase == _Phase.confirming) return;
    result.fold(
      (failure) {
        if (failure is InvalidBarcodeFailure) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(failure.message)));
          return;
        }
        unawaited(_repository.pause());
        setState(() {
          _phase = _Phase.failed;
          _failure = failure;
        });
      },
      (barcode) {
        unawaited(_repository.pause());
        setState(() {
          _phase = _Phase.confirming;
          _detected = barcode;
        });
      },
    );
  }

  Future<void> _rescan() async {
    setState(() {
      _phase = _Phase.scanning;
      _detected = null;
      _failure = null;
    });
    await _repository.rescan();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Cancelar',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Escanear código'),
      ),
      body: switch (_phase) {
        _Phase.scanning => BarcodeScannerView(controller: _controller),
        _Phase.confirming => _ConfirmationPanel(
          barcode: _detected!,
          onUse: () => Navigator.of(context).pop(_detected!.value),
          onRescan: _rescan,
        ),
        _Phase.failed => _FailurePanel(
          failure: _failure!,
          onRetry: _rescan,
          onManual: () => Navigator.of(context).pop(),
        ),
      },
    );
  }
}

class _ConfirmationPanel extends StatelessWidget {
  const _ConfirmationPanel({
    required this.barcode,
    required this.onUse,
    required this.onRescan,
  });

  final ScannedBarcode barcode;
  final VoidCallback onUse;
  final VoidCallback onRescan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppTheme.spaceLg,
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: AppTheme.avatarSize,
            color: AppColors.primary,
          ),
          Text(
            'Código detectado',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spaceLg),
              child: SelectableText(
                barcode.value,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
            ),
          ),
          AppPrimaryButton(
            label: 'Usar este código',
            icon: Icons.check,
            onPressed: onUse,
          ),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(64, AppTheme.buttonHeight),
            ),
            onPressed: onRescan,
            icon: const Icon(Icons.refresh, size: AppTheme.iconSize),
            label: const Text('Volver a escanear'),
          ),
        ],
      ),
    );
  }
}

class _FailurePanel extends StatelessWidget {
  const _FailurePanel({
    required this.failure,
    required this.onRetry,
    required this.onManual,
  });

  final MultimediaFailure failure;
  final VoidCallback onRetry;
  final VoidCallback onManual;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppTheme.spaceLg,
        children: [
          const Icon(
            Icons.no_photography_outlined,
            size: AppTheme.avatarSize,
            color: AppColors.error,
          ),
          Text(
            failure.message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          AppPrimaryButton(
            label: 'Reintentar',
            icon: Icons.refresh,
            onPressed: onRetry,
          ),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(64, AppTheme.buttonHeight),
            ),
            onPressed: onManual,
            icon: const Icon(Icons.keyboard_outlined, size: AppTheme.iconSize),
            label: const Text('Ingresar manualmente'),
          ),
        ],
      ),
    );
  }
}
