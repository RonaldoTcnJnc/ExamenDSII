import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wallet_unsaac/features/auth/data/repositories/firebase_auth_repository.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/app_user.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}

class _MockFirebaseUser extends Mock implements User {}

class _MockUserCredential extends Mock implements UserCredential {}

void main() {
  late _MockFirebaseAuth auth;
  late FirebaseAuthRepository repository;

  setUp(() {
    auth = _MockFirebaseAuth();
    repository = FirebaseAuthRepository(auth: auth);
  });

  test('currentUser returns null when Firebase has no session', () {
    when(() => auth.currentUser).thenReturn(null);

    expect(repository.currentUser, isNull);
  });

  test('currentUser maps Firebase identity to the domain entity', () {
    final user = _MockFirebaseUser();
    when(() => user.uid).thenReturn('uid-1');
    when(() => user.email).thenReturn(null);
    when(() => auth.currentUser).thenReturn(user);

    expect(repository.currentUser, const AppUser(uid: 'uid-1', email: ''));
  });

  test('authStateChanges maps signed-out and signed-in users', () async {
    final user = _MockFirebaseUser();
    when(() => user.uid).thenReturn('uid-2');
    when(() => user.email).thenReturn('student@unsaac.edu.pe');
    when(
      () => auth.authStateChanges(),
    ).thenAnswer((_) => Stream<User?>.fromIterable([null, user]));

    await expectLater(
      repository.authStateChanges(),
      emitsInOrder([
        isNull,
        const AppUser(uid: 'uid-2', email: 'student@unsaac.edu.pe'),
        emitsDone,
      ]),
    );
  });

  test('signIn trims email and maps the returned user', () async {
    final user = _MockFirebaseUser();
    final credential = _MockUserCredential();
    when(() => user.uid).thenReturn('uid-login');
    when(() => user.email).thenReturn('ronaldo@unsaac.edu.pe');
    when(() => credential.user).thenReturn(user);
    when(
      () => auth.signInWithEmailAndPassword(
        email: 'ronaldo@unsaac.edu.pe',
        password: 'demo1234',
      ),
    ).thenAnswer((_) async => credential);

    final result = await repository.signIn(
      email: '  ronaldo@unsaac.edu.pe  ',
      password: 'demo1234',
    );

    expect(
      result,
      const AppUser(uid: 'uid-login', email: 'ronaldo@unsaac.edu.pe'),
    );
    verify(
      () => auth.signInWithEmailAndPassword(
        email: 'ronaldo@unsaac.edu.pe',
        password: 'demo1234',
      ),
    ).called(1);
  });

  test('signUp trims email and maps the created user', () async {
    final user = _MockFirebaseUser();
    final credential = _MockUserCredential();
    when(() => user.uid).thenReturn('uid-created');
    when(() => user.email).thenReturn('new@unsaac.edu.pe');
    when(() => credential.user).thenReturn(user);
    when(
      () => auth.createUserWithEmailAndPassword(
        email: 'new@unsaac.edu.pe',
        password: 'secure-pass',
      ),
    ).thenAnswer((_) async => credential);

    final result = await repository.signUp(
      email: ' new@unsaac.edu.pe ',
      password: 'secure-pass',
    );

    expect(
      result,
      const AppUser(uid: 'uid-created', email: 'new@unsaac.edu.pe'),
    );
  });

  test('signIn rejects a Firebase credential without a user', () async {
    final credential = _MockUserCredential();
    when(() => credential.user).thenReturn(null);
    when(
      () => auth.signInWithEmailAndPassword(
        email: 'ronaldo@unsaac.edu.pe',
        password: 'demo1234',
      ),
    ).thenAnswer((_) async => credential);

    await expectLater(
      repository.signIn(email: 'ronaldo@unsaac.edu.pe', password: 'demo1234'),
      throwsA(isA<StateError>()),
    );
  });

  test('signOut delegates to Firebase Auth', () async {
    when(auth.signOut).thenAnswer((_) async {});

    await repository.signOut();

    verify(auth.signOut).called(1);
  });
}
