import 'package:cambiami/core/domain/enums/rate_status.dart';
import 'package:cambiami/core/formatters/es_ve_formatter.dart';
import 'package:cambiami/core/theme/app_colors.dart';
import 'package:cambiami/core/theme/app_typography.dart';
import 'package:cambiami/l10n/arb/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class FreshnessStrip extends StatelessWidget {
  const FreshnessStrip({
    super.key,
    required this.status,
    required this.fetchedAt,
  });

  final RateStatus status;
  final DateTime? fetchedAt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (bg, ink, label) = switch (status) {
      RateStatus.alDia => (
        AppColors.stateOkBg,
        AppColors.stateOkInk,
        l10n.ratesStatusOk,
      ),
      RateStatus.desactualizado => (
        AppColors.stateWarnBg,
        AppColors.stateWarnInk,
        l10n.ratesStatusStale,
      ),
      RateStatus.sinConexion => (
        AppColors.stateOfflineBg,
        AppColors.stateOfflineInk,
        l10n.ratesStatusOffline,
      ),
    };
    final when = fetchedAt == null
        ? ''
        : '${EsVeFormatter.date(fetchedAt!)} ${EsVeFormatter.time(fetchedAt!)}';
    return Container(
      key: const Key('freshness_strip'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              when.isEmpty ? l10n.ratesUpdated : '${l10n.ratesUpdated}: $when',
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Text(label, style: AppTypography.micro.copyWith(color: ink)),
        ],
      ),
    );
  }
}
