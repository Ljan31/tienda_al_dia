import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/app_primary_button.dart';
import 'package:tienda_al_dia/core/widgets/app_text_field.dart';
import 'package:tienda_al_dia/features/auth/domain/failures/auth_failure.dart';
import 'package:tienda_al_dia/features/auth/presentation/widgets/auth_error_banner.dart';

typedef CredentialsSubmit = Future<AuthFailure?> Function(
  String name,
  String pin,
  String confirmation,
);

class CredentialsDialog extends StatefulWidget {
  const CredentialsDialog({
    required this.title,
    required this.submitLabel,
    required this.onSubmit,
    this.askName = false,
    this.askPin = false,
    this.initialName = '',
    super.key,
  });

  final String title;
  final String submitLabel;
  final CredentialsSubmit onSubmit;
  final bool askName;
  final bool askPin;
  final String initialName;

  @override
  State<CredentialsDialog> createState() => _CredentialsDialogState();
}

class _CredentialsDialogState extends State<CredentialsDialog> {
  late final _name = TextEditingController(text: widget.initialName);
  final _pin = TextEditingController();
  final _confirmation = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _pin.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    final failure = await widget.onSubmit(
      _name.text,
      _pin.text,
      _confirmation.text,
    );
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _submitting = false;
      _error = failure.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppTheme.spaceMd);
    final error = _error;

    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.askName) ...[
              AppTextField(
                label: 'Nombre',
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
              ),
              gap,
            ],
            if (widget.askPin) ...[
              AppTextField(
                label: 'PIN',
                controller: _pin,
                obscureText: true,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
              ),
              gap,
              AppTextField(
                label: 'Confirmar PIN',
                controller: _confirmation,
                obscureText: true,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
              ),
            ],
            if (error != null) ...[gap, AuthErrorBanner(error)],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed:
              _submitting ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        AppPrimaryButton(
          label: widget.submitLabel,
          isLoading: _submitting,
          expand: false,
          onPressed: _submit,
        ),
      ],
    );
  }
}
