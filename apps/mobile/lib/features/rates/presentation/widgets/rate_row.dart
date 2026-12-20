import 'package:cambiami/core/domain/entities/rate.dart';
import 'package:cambiami/core/formatters/es_ve_formatter.dart';
import 'package:cambiami/core/theme/app_colors.dart';
import 'package:cambiami/core/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

class RateRow extends StatelessWidget {
  const RateRow({
    super.key,
    required this.rate,
    required this.selected,
    required this.onTap,
    this.activeLabel,
  });

  final Rate rate;
  final bool selected;
  final VoidCallback onTap;
  final String? activeLabel;

  @override
  Widget build(BuildContext context) {
    final name = rate.official
        ? '${rate.currencyName} BCV'
        : '${rate.currencyName} paralelo';
    return GestureDetector(
      key: Key('rate_row_${rate.currencyCode}_${rate.type.name}'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$name (${rate.currencyCode})',
                    style: AppTypography.bodyStrong.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (selected && activeLabel != null)
                    Text(
                      activeLabel!,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.brandPrimary,
                      ),
                    ),
                ],
              ),
            ),
            Text(
              EsVeFormatter.rate(rate.value),
              style: AppTypography.bodyStrong.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
