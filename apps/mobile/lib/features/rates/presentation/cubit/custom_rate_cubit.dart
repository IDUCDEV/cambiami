import 'package:cambiami/core/formatters/es_ve_formatter.dart';
import 'package:cambiami/core/utils/error_mapper.dart';
import 'package:cambiami/features/rates/domain/usecases/clear_custom_rate.dart';
import 'package:cambiami/features/rates/domain/usecases/save_custom_rate.dart';
import 'package:cambiami/features/rates/presentation/cubit/custom_rate_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Maneja el formulario de "Mi tasa" (custom_rate_sheet).
@injectable
class CustomRateCubit extends Cubit<CustomRateState> {
  CustomRateCubit({
    required this._saveCustomRate,
    required this._clearCustomRate,
  }) : super(const CustomRateEditing());

  final SaveCustomRate _saveCustomRate;
  final ClearCustomRate _clearCustomRate;

  /// Actualiza el input y recalcula validez.
  void inputChanged(String raw) {
    final value = EsVeFormatter.parse(raw);
    final isValid = value != null && value > 0;
    emit(CustomRateEditing(input: raw, isValid: isValid));
  }

  /// Guarda: si vacio o <= 0 => borra (D6/REQ-CAT-006). Si valido => guarda.
  Future<void> save() async {
    final current = state;
    final raw = current is CustomRateEditing ? current.input : '';
    final value = EsVeFormatter.parse(raw);
    if (value == null || value <= 0) {
      final result = await _clearCustomRate();
      result.fold(
        (failure) => emit(CustomRateError(ErrorMapper.map(failure).message)),
        (_) => emit(const CustomRateCleared()),
      );
      return;
    }

    final result = await _saveCustomRate(value);
    result.fold(
      (failure) => emit(CustomRateError(ErrorMapper.map(failure).message)),
      (_) => emit(const CustomRateSaved()),
    );
  }
}
