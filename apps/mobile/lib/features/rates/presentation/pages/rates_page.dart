import 'dart:async';

import 'package:cambiami/core/di/service_locator.dart';
import 'package:cambiami/core/domain/entities/rate.dart';
import 'package:cambiami/core/domain/entities/selected_rate.dart';
import 'package:cambiami/core/domain/enums/rate_type.dart';
import 'package:cambiami/core/theme/app_colors.dart';
import 'package:cambiami/core/theme/app_typography.dart';
import 'package:cambiami/features/rates/presentation/cubit/rates_cubit.dart';
import 'package:cambiami/features/rates/presentation/cubit/rates_state.dart';
import 'package:cambiami/features/rates/presentation/cubit/selection_cubit.dart';
import 'package:cambiami/features/rates/presentation/cubit/selection_state.dart';
import 'package:cambiami/features/rates/presentation/widgets/coins_sheet.dart';
import 'package:cambiami/features/rates/presentation/widgets/freshness_strip.dart';
import 'package:cambiami/features/rates/presentation/widgets/method_note.dart';
import 'package:cambiami/features/rates/presentation/widgets/mi_tasa_sheet.dart';
import 'package:cambiami/features/rates/presentation/widgets/rate_card.dart';
import 'package:cambiami/features/rates/presentation/widgets/section_header.dart';
import 'package:cambiami/l10n/arb/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class RatesPage extends StatelessWidget {
  const RatesPage({super.key});

  static const Key pageKey = Key('tasas-page');

  @override
  Widget build(BuildContext context) {
    // Si el cubit ya está registrado (DI real), lo usamos; si no, mostramos
    // placeholder para no romper tests de router que montan sin DI.
    if (getIt.isRegistered<RatesCubit>() &&
        getIt.isRegistered<SelectionCubit>()) {
      return MultiBlocProvider(
        providers: [
          BlocProvider.value(value: getIt<RatesCubit>()),
          BlocProvider.value(value: getIt<SelectionCubit>()),
        ],
        child: const _RatesView(),
      );
    }
    return const _RatesScaffold(child: Center(child: Text('Tasas')));
  }
}

class _RatesView extends StatefulWidget {
  const _RatesView();

  @override
  State<_RatesView> createState() => _RatesViewState();
}

class _RatesViewState extends State<_RatesView> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<RatesCubit>();
    if (cubit.state is RatesLoading) {
      unawaited(cubit.load());
    }
  }

  Future<void> _openCoins(BuildContext context, List<Rate> rates) async {
    final selectionCubit = context.read<SelectionCubit>();
    final current = selectionCubit.state;
    final selected = current is SelectionLoaded ? current.selected : null;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (_) => CoinsSheet(
        rates: rates,
        selected: selected,
        onApply: (rate) => unawaited(selectionCubit.select(rate)),
        onOpenCustomRate: () => _openMiTasa(context),
      ),
    );
  }

  Future<void> _openMiTasa(BuildContext context) async {
    final selectionCubit = context.read<SelectionCubit>();
    final current = selectionCubit.state;
    final initial = current is SelectionLoaded && current.selected is CustomRate
        ? (current.selected as CustomRate).value.toString()
        : '';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (_) => MiTasaSheet(
        initialValue: initial,
        onSave: (raw) {
          final normalized = raw.replaceAll('.', '').replaceAll(',', '.');
          final value = double.tryParse(normalized);
          if (value == null || value <= 0) {
            unawaited(selectionCubit.clearCustom());
          } else {
            unawaited(selectionCubit.saveCustom(value));
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<RatesCubit, RatesState>(
      builder: (context, state) {
        final rates = state is RatesLoaded ? state.rates : const <Rate>[];
        return _RatesScaffold(
          title: l10n.ratesTitle,
          onOpenCoins: rates.isEmpty ? null : () => _openCoins(context, rates),
          child: switch (state) {
            RatesLoading() => _LoadingSkeleton(label: l10n.ratesUpdating),
            RatesEmpty() => _EmptyState(
              message: l10n.ratesEmpty,
              retryLabel: l10n.ratesRetry,
              onRetry: () => context.read<RatesCubit>().retry(),
            ),
            RatesError(:final message) => _ErrorState(
              message: message,
              retryLabel: l10n.ratesRetry,
              onRetry: () => context.read<RatesCubit>().retry(),
            ),
            RatesLoaded() => _LoadedList(state: state),
          },
        );
      },
    );
  }
}

class _RatesScaffold extends StatelessWidget {
  const _RatesScaffold({required this.child, this.title, this.onOpenCoins});

  final Widget child;
  final String? title;
  final VoidCallback? onOpenCoins;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      key: RatesPage.pageKey,
      backgroundColor: AppColors.bgCanvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title ?? l10n.ratesTitle,
                      style: AppTypography.h2.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  if (onOpenCoins != null)
                    IconButton(
                      key: const Key('open_coins_button'),
                      onPressed: onOpenCoins,
                      icon: const Icon(Icons.tune),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadedList extends StatelessWidget {
  const _LoadedList({required this.state});
  final RatesLoaded state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final official = state.rates.where((r) => r.official).toList();
    final p2p = state.rates.where((r) => !r.official).toList();
    Rate? oficialUsd;
    for (final r in state.rates) {
      if (r.currencyCode == 'USD' && r.type == RateType.oficial) {
        oficialUsd = r;
        break;
      }
    }
    Rate? p2pAvg;
    for (final r in p2p) {
      if (r.type == RateType.p2pAvg) {
        p2pAvg = r;
        break;
      }
    }
    final gap = (p2pAvg != null && oficialUsd != null && oficialUsd.value > 0)
        ? (p2pAvg.value - oficialUsd.value) / oficialUsd.value
        : null;

    return ListView(
      children: [
        FreshnessStrip(status: state.status, fetchedAt: state.fetchedAt),
        const SizedBox(height: 16),
        if (official.isNotEmpty) ...[
          SectionHeader(title: l10n.ratesSectionOfficial),
          for (final r in official) ...[
            RateCard(rate: r),
            const SizedBox(height: 12),
          ],
        ],
        if (p2p.isNotEmpty) ...[
          SectionHeader(title: l10n.ratesSectionP2P),
          // Mostrar solo p2p_avg como valor principal si existe; si no, todas.
          if (p2pAvg != null) ...[
            RateCard(rate: p2pAvg, gapRatio: gap),
            const SizedBox(height: 12),
          ] else ...[
            for (final r in p2p) ...[
              RateCard(rate: r),
              const SizedBox(height: 12),
            ],
          ],
          MethodNote(text: l10n.ratesMethodNote),
        ],
      ],
    );
  }
}

class _LoadingSkeleton extends StatelessWidget {
  const _LoadingSkeleton({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: ListView(
        children: [
          Container(
            key: const Key('rates_skeleton'),
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.borderSubtle,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < 2; i++) ...[
            Container(
              height: 96,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.borderSubtle,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          TextButton(
            key: const Key('rates_retry_empty'),
            onPressed: onRetry,
            child: Text(retryLabel),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          TextButton(
            key: const Key('rates_retry_error'),
            onPressed: onRetry,
            child: Text(retryLabel),
          ),
        ],
      ),
    );
  }
}
