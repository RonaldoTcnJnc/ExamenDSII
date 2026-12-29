import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

/// Bloc que gobierna el resumen de movimientos de Wallet UNSAAC.
///
/// Recibe intenciones ([MovementsEvent]), consulta el repositorio y emite
/// estados ([MovementsState]). No conoce widgets, `BuildContext` ni Firebase:
/// esa separación permite probarlo con `blocTest` en milisegundos.
///
/// El flujo es reactivo: `MovementsStarted` se suscribe a
/// `repository.watchSummary()`; las escrituras (`MovementAdded`,
/// `MovementUpdated`, `MovementRemoved`, `MovementsCleared`) llaman al
/// repositorio y el stream emite el nuevo resumen. El bloc no debe volver a
/// emitir `MovementsReady` por su cuenta después de una escritura.
class MovementsBloc extends Bloc<MovementsEvent, MovementsState> {
  MovementsBloc({required WalletRepository repository})
    : _repository = repository,
      super(const MovementsInitial()) {
    on<MovementsStarted>(_onStarted);
    on<MovementAdded>(_onAdded);
    on<MovementUpdated>(_onUpdated);
    on<MovementRemoved>(_onRemoved);
    on<MovementsCleared>(_onCleared);
  }

  final WalletRepository _repository;

  /// Mensajes estables que la interfaz puede mostrar tal cual. Al vivir en el
  /// bloc, las pruebas verifican el texto sin duplicarlo.
  static const String loadFailureMessage =
      'No se pudieron cargar los movimientos.';
  static const String addFailureMessage = 'No se pudo registrar el movimiento.';
  static const String updateFailureMessage =
      'No se pudo actualizar el movimiento.';
  static const String removeFailureMessage =
      'No se pudo eliminar el movimiento.';
  static const String clearFailureMessage = 'No se pudo vaciar el historial.';

  /// Inicia la escucha del resumen con `emit.forEach`.
  ///
  /// El handler permanece activo mientras el stream esté vivo, por lo que
  /// puede emitir [MovementsReady] en cada cambio. Los demás eventos se
  /// procesan de forma concurrente (comportamiento por defecto de `Bloc`), de
  /// modo que un alta o una baja no quedan bloqueadas por la escucha.
  ///
  /// Al fallar, `emit.forEach` cancela la suscripción; un nuevo
  /// `MovementsStarted` puede reintentar la carga.
  Future<void> _onStarted(
    MovementsStarted event,
    Emitter<MovementsState> emit,
  ) async {
    emit(const MovementsLoading());
    try {
      await emit.forEach<WalletSummary>(
        _repository.watchSummary(),
        onData: MovementsReady.new,
      );
      if (emit.isDone) return;
    } on Exception {
      if (emit.isDone) return;
      emit(const MovementsFailure(loadFailureMessage));
    }
  }

  /// En éxito el stream notifica el nuevo resumen.
  Future<void> _onAdded(
    MovementAdded event,
    Emitter<MovementsState> emit,
  ) async {
    try {
      await _repository.addMovement(event.movement);
      if (emit.isDone) return;
    } on Exception {
      if (emit.isDone) return;
      emit(const MovementsFailure(addFailureMessage));
    }
  }

  /// En éxito el stream emite el resumen actualizado.
  Future<void> _onUpdated(
    MovementUpdated event,
    Emitter<MovementsState> emit,
  ) async {
    try {
      await _repository.updateMovement(event.movement);
      if (emit.isDone) return;
    } on Exception {
      if (emit.isDone) return;
      emit(const MovementsFailure(updateFailureMessage));
    }
  }

  /// Captura errores con un mensaje estable para la interfaz.
  Future<void> _onRemoved(
    MovementRemoved event,
    Emitter<MovementsState> emit,
  ) async {
    try {
      await _repository.removeMovement(event.movementId);
      if (emit.isDone) return;
    } on Exception {
      if (emit.isDone) return;
      emit(const MovementsFailure(removeFailureMessage));
    }
  }

  /// Captura errores con un mensaje estable para la interfaz.
  Future<void> _onCleared(
    MovementsCleared event,
    Emitter<MovementsState> emit,
  ) async {
    try {
      await _repository.clearMovements();
      if (emit.isDone) return;
    } on Exception {
      if (emit.isDone) return;
      emit(const MovementsFailure(clearFailureMessage));
    }
  }
}
