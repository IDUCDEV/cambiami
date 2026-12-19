import 'package:cambiami/core/theme/app_colors.dart';
import 'package:cambiami/core/theme/app_typography.dart';
import 'package:cambiami/l10n/arb/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class MiTasaSheet extends StatefulWidget {
  const MiTasaSheet({
    super.key,
    required this.initialValue,
    required this.onSave,
  });

  final String initialValue;
  final ValueChanged<String> onSave;

  @override
  State<MiTasaSheet> createState() => _MiTasaSheetState();
}

class _MiTasaSheetState extends State<MiTasaSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: Container(
        key: const Key('mi_tasa_sheet'),
        height: 301,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        decoration: const BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.myRateTitle,
              style: AppTypography.h3.copyWith(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('my_rate_input'),
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(hintText: l10n.myRateHint),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.myRateHelper,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('my_rate_save'),
                onPressed: () {
                  widget.onSave(_controller.text);
                  Navigator.of(context).pop();
                },
                child: Text(l10n.myRateSave),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
