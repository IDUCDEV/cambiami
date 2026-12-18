import 'package:equatable/equatable.dart';

/// Estados del campo de "Mi tasa" (custom_rate_sheet).
sealed class CustomRateState extends Equatable {
  const CustomRateState();

  @override
  List<Object?> get props => [];
}

/// Edicion en curso. `input` conserva lo que escribio el usuario.
final class CustomRateEditing extends CustomRateState {
  const CustomRateEditing({this.input = '', this.isValid = false});

  final String input;
  final bool isValid;

  @override
  List<Object?> get props => <Object?>[input, isValid];
}

/// Guardado exitoso (Mi tasa persistida).
final class CustomRateSaved extends CustomRateState {
  const CustomRateSaved();
}

/// Borrado exitoso (Mi tasa eliminada).
final class CustomRateCleared extends CustomRateState {
  const CustomRateCleared();
}

/// Error al guardar o borrar.
final class CustomRateError extends CustomRateState {
  const CustomRateError(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
