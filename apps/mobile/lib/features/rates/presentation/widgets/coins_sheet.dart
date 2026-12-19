import 'package:cambiami/core/domain/entities/rate.dart';
import 'package:cambiami/core/domain/entities/selected_rate.dart';
import 'package:cambiami/core/theme/app_colors.dart';
import 'package:cambiami/core/theme/app_typography.dart';
import 'package:cambiami/features/rates/presentation/widgets/rate_row.dart';
import 'package:cambiami/l10n/arb/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class CoinsSheet extends StatefulWidget {
  const CoinsSheet({
    super.key,
    required this.rates,
    required this.selected,
    required this.onApply,
    this.onOpenCustomRate,
  });

  final List<Rate> rates;
  final SelectedRate? selected;
  final ValueChanged<SelectedRate> onApply;
  final VoidCallback? onOpenCustomRate;

  @override
  State<CoinsSheet> createState() => _CoinsSheetState();
}

class _CoinsSheetState extends State<CoinsSheet> {
  SelectedRate? _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.selected;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final draft = _draft;
    return SafeArea(
      child: Container(
        key: const Key('coins_sheet'),
        height: 404,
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
              l10n.coinsTitle,
              style: AppTypography.h3.copyWith(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: [
                  for (final rate in widget.rates)
                    RateRow(
                      rate: rate,
                      selected:
                          draft is CatalogRate &&
                          draft.rate.currencyCode == rate.currencyCode &&
                          draft.rate.type == rate.type,
                      activeLabel: l10n.coinsInCalculator,
                      onTap: () => setState(() => _draft = CatalogRate(rate)),
                    ),
                  Material(
                    color: Colors.transparent,
                    child: ListTile(
                      key: const Key('my_rate_row'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        l10n.myRateTitle,
                        style: AppTypography.bodyStrong.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        draft is CustomRate
                            ? l10n.coinsInCalculator
                            : l10n.coinsDefine,
                        style: AppTypography.caption.copyWith(
                          color: draft is CustomRate
                              ? AppColors.brandPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                      onTap: widget.onOpenCustomRate,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('coins_apply'),
                onPressed: draft == null
                    ? null
                    : () {
                        widget.onApply(draft);
                        Navigator.of(context).pop();
                      },
                child: Text(l10n.coinsApply),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
