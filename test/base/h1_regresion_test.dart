import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

import '../support/test_data.dart';

void main() {
  group('Regresiones propias de H1', () {
    blocTest<MovementsBloc, MovementsState>(
      'emite el mensaje estable cuando falla la limpieza',
      build: () => MovementsBloc(repository: _FailingClearRepository()),
      seed: () =>
          MovementsReady(WalletSummary(movements: <Movement>[incomeNovember])),
      act: (bloc) => bloc.add(const MovementsCleared()),
      expect: () => [const MovementsFailure(MovementsBloc.clearFailureMessage)],
    );

    blocTest<MovementsBloc, MovementsState>(
      'una edición exitosa tras un alta fallida llega una sola vez por el stream',
      build: () => MovementsBloc(
        repository: InMemoryWalletRepository(
          latency: Duration.zero,
          movements: <Movement>[incomeNovember, foodNovember],
        ),
      ),
      act: (bloc) async {
        bloc.add(const MovementsStarted());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(MovementAdded(foodNovember));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(
          MovementUpdated(foodNovember.copyWith(title: 'Almuerzo corregido')),
        );
      },
      wait: const Duration(milliseconds: 100),
      expect: () => [
        isA<MovementsLoading>(),
        isA<MovementsReady>(),
        const MovementsFailure(MovementsBloc.addFailureMessage),
        isA<MovementsReady>(),
      ],
      verify: (bloc) {
        final readyStates = bloc.state;
        expect(readyStates, isA<MovementsReady>());
        final summary = (readyStates as MovementsReady).summary;
        expect(
          summary.movements
              .firstWhere((item) => item.id == foodNovember.id)
              .title,
          'Almuerzo corregido',
        );
      },
    );
  });
}

class _FailingClearRepository implements WalletRepository {
  @override
  Stream<WalletSummary> watchSummary() => const Stream<WalletSummary>.empty();

  @override
  Future<void> addMovement(Movement movement) async {}

  @override
  Future<void> updateMovement(Movement movement) async {}

  @override
  Future<void> removeMovement(String movementId) async {}

  @override
  Future<void> clearMovements() async {
    throw Exception('Fallo interno de limpieza');
  }
}
