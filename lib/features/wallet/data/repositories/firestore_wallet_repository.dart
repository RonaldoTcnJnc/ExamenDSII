import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wallet_unsaac/features/wallet/data/mappers/movement_mapper.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/errors/wallet_data_exception.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';

/// Repositorio de producción sobre Cloud Firestore.
///
/// Modelo de datos:
/// ```text
/// users/{uid}/transactions/{txId}
///   title:    string
///   category: string
///   amount:   number (positivo)
///   type:     "income" | "expense"
///   date:     Timestamp
/// ```
///
/// El `uid` se obtiene de [uidProvider], que en la aplicación lee el usuario
/// autenticado. El repositorio nunca acepta un `uid` desde la interfaz: la
/// ruta se deriva de la sesión. Las reglas de `firestore.rules` deben exigir
/// que `request.auth.uid == uid`.
///
/// Cada operación se limita al usuario devuelto por [uidProvider]. La app en
/// modo demo continúa usando el repositorio en memoria.
class FirestoreWalletRepository implements WalletRepository {
  FirestoreWalletRepository({
    required FirebaseFirestore firestore,
    required String Function() uidProvider,
  }) : _firestore = firestore,
       _uidProvider = uidProvider;

  final FirebaseFirestore _firestore;
  final String Function() _uidProvider;

  String get _uid {
    final uid = _uidProvider().trim();
    if (uid.isEmpty) {
      throw const WalletDataException(
        'No hay una sesión activa para leer la billetera.',
      );
    }
    return uid;
  }

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('users').doc(_uid).collection('transactions');

  @override
  Stream<WalletSummary> watchSummary() {
    return _collection
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => WalletSummary(
            movements: snapshot.docs
                .map(
                  (document) => MovementMapper.fromFirestore(
                    document.id,
                    document.data(),
                  ),
                )
                .toList(growable: false),
          ),
        );
  }

  @override
  Future<void> addMovement(Movement movement) async {
    final collection = _collection;
    final document = movement.id.isEmpty
        ? collection.doc()
        : collection.doc(movement.id);
    await document.set(MovementMapper.toFirestore(movement));
  }

  @override
  Future<void> updateMovement(Movement movement) async {
    if (movement.id.isEmpty) {
      throw const WalletDataException(
        'El movimiento no tiene un identificador para actualizar.',
      );
    }

    final document = _collection.doc(movement.id);
    final current = await document.get();
    if (!current.exists) {
      throw const WalletDataException(
        'El movimiento que intentas actualizar no existe.',
      );
    }
    await document.update(MovementMapper.toFirestore(movement));
  }

  @override
  Future<void> removeMovement(String movementId) async {
    if (movementId.isEmpty) return;
    await _collection.doc(movementId).delete();
  }

  @override
  Future<void> clearMovements() async {
    final documents = (await _collection.get()).docs;
    for (var start = 0; start < documents.length; start += 500) {
      final batch = _firestore.batch();
      final end = start + 500 < documents.length
          ? start + 500
          : documents.length;
      for (final document in documents.sublist(start, end)) {
        batch.delete(document.reference);
      }
      await batch.commit();
    }
  }
}
