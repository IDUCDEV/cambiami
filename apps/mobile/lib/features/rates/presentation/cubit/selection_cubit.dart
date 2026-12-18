import 'dart:async';

import 'package:cambiami/core/domain/entities/selected_rate.dart';
import 'package:cambiami/core/utils/error_mapper.dart';
import 'package:cambiami/features/rates/domain/usecases/clear_custom_rate.dart';
import 'package:cambiami/features/rates/domain/usecases/save_custom_rate.dart';
import 'package:cambiami/features/rates/domain/usecases/select_rate.dart';
import 'package:cambiami/features/rates/domain/usecases/watch_selected_rate.dart';
import 'package:cambiami/features/rates/presentation/cubit/selection_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Estado de la seleccion activa (catálogo o Mi tasa).
///
/// Escucha `WatchSelectedRate` (D10) y expone comandos para cambiarla.
@lazySingleton
class SelectionCubit extends Cubit<SelectionState> {
  SelectionCubit({
    required WatchSelectedRate watchSelectedRate,
    required this._selectRate,
    required this._saveCustomRate,
    required this._clearCustomRate,
  }) : super(const SelectionLoaded(CustomRate(0))) {
    _sub = watchSelectedRate().listen((selected) {
      emit(SelectionLoaded(selected));
    });
  }

  final SelectRate _selectRate;
  final SaveCustomRate _saveCustomRate;
  final ClearCustomRate _clearCustomRate;
  StreamSubscription<SelectedRate>? _sub;

  Future<void> select(SelectedRate rate) async {
    final result = await _selectRate(rate);
    result.fold(
      (failure) => emit(SelectionError(ErrorMapper.map(failure).message)),
      (_) {},
    );
  }

  Future<void> saveCustom(double value) async {
    final result = await _saveCustomRate(value);
    result.fold(
      (failure) => emit(SelectionError(ErrorMapper.map(failure).message)),
      (_) {},
    );
  }

  Future<void> clearCustom() async {
    final result = await _clearCustomRate();
    result.fold(
      (failure) => emit(SelectionError(ErrorMapper.map(failure).message)),
      (_) {},
    );
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    await super.close();
  }
}
