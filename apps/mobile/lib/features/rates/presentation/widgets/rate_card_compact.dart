import 'package:cambiami/core/domain/entities/rate.dart';
import 'package:cambiami/core/formatters/es_ve_formatter.dart';
import 'package:cambiami/core/theme/app_colors.dart';
import 'package:cambiami/core/theme/app_radius.dart';
import 'package:cambiami/core/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

class RateCardCompact extends StatelessWidget {
  const RateCardCompact({super.key, required this.rate});

  final Rate rate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              rate.currencyName,
              style: AppTypography.bodyStrong.copyWith(
                color: AppColors.textPrimary,
              ),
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
    );
  }
}
