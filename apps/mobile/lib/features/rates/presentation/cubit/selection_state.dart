import 'package:cambiami/core/domain/entities/selected_rate.dart';
import 'package:equatable/equatable.dart';

/// Estados de la seleccion de tasa (catálogo o Mi tasa).
sealed class SelectionState extends Equatable {
  const SelectionState();

  @override
  List<Object?> get props => [];
}

/// Seleccion vigente (catálogo o Mi tasa).
final class SelectionLoaded extends SelectionState {
  const SelectionLoaded(this.selected);

  final SelectedRate selected;

  @override
  List<Object?> get props => <Object?>[selected];
}

/// Error al guardar/cambiar la seleccion.
final class SelectionError extends SelectionState {
  const SelectionError(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
