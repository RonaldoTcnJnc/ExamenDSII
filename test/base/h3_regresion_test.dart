import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/firestore_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/errors/wallet_data_exception.dart';

void main() {
  group('Regresiones propias de H3', () {
    test('actualizar un ID inexistente falla y no crea el documento', () async {
      final firestore = FakeFirebaseFirestore();
      final repository = FirestoreWalletRepository(
        firestore: firestore,
        uidProvider: () => 'user-a',
      );

      await expectLater(
        repository.updateMovement(_movement('missing-id')),
        throwsA(isA<WalletDataException>()),
      );

      final documents = await firestore
          .collection('users')
          .doc('user-a')
          .collection('transactions')
          .get();
      expect(documents.docs, isEmpty);
    });

    test('borrar el movimiento de A conserva el historial de B', () async {
      final firestore = FakeFirebaseFirestore();
      final repositoryA = FirestoreWalletRepository(
        firestore: firestore,
        uidProvider: () => 'user-a',
      );
      final repositoryB = FirestoreWalletRepository(
        firestore: firestore,
        uidProvider: () => 'user-b',
      );
      await repositoryA.addMovement(_movement('a-1'));
      await repositoryB.addMovement(_movement('b-1'));

      await repositoryA.removeMovement('a-1');

      final summaryA = await repositoryA.watchSummary().first;
      final summaryB = await repositoryB.watchSummary().first;
      expect(summaryA.movements, isEmpty);
      expect(summaryB.movements.map((item) => item.id), <String>['b-1']);
    });
  });
}

Movement _movement(String id) => Movement(
  id: id,
  title: 'Movimiento de prueba',
  category: 'Pruebas',
  amount: 10,
  type: MovementType.expense,
  date: DateTime(2026, 12, 29),
);
