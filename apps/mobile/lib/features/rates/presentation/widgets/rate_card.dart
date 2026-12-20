import 'package:cambiami/core/domain/entities/rate.dart';
import 'package:cambiami/core/formatters/es_ve_formatter.dart';
import 'package:cambiami/core/theme/app_colors.dart';
import 'package:cambiami/core/theme/app_radius.dart';
import 'package:cambiami/core/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

class RateCard extends StatelessWidget {
  const RateCard({super.key, required this.rate, this.gapRatio});

  final Rate rate;
  final double? gapRatio;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: Key('rate_card_${rate.currencyCode}_${rate.type.name}'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  rate.currencyName,
                  style: AppTypography.h3.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Text(
                EsVeFormatter.rate(rate.value),
                style: AppTypography.amount.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${rate.sourceName} · ${rate.currencyCode}',
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (gapRatio != null) ...[
            const SizedBox(height: 8),
            Text(
              'Brecha: ${EsVeFormatter.gap(gapRatio!)}',
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
