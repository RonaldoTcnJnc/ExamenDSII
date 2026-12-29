import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/core/router/go_router_refresh_stream.dart';
import 'package:wallet_unsaac/features/auth/data/repositories/auth_error_mapper.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/app_user.dart';
import 'package:wallet_unsaac/features/auth/domain/repositories/auth_repository.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth_state.dart';

void main() {
  group('Regresiones propias de H2', () {
    blocTest<AuthBloc, AuthState>(
      'traduce el error del stream y permite reintentar la restauración',
      build: () => AuthBloc(repository: _FailureThenSignedOutRepository()),
      act: (bloc) async {
        bloc.add(const AuthStarted());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(const AuthStarted());
      },
      wait: const Duration(milliseconds: 100),
      expect: () => [
        const AuthLoading(),
        const AuthFailure(AuthErrorMessages.unknown),
        const AuthLoading(),
        const AuthUnauthenticated(),
      ],
    );

    test('cerrar AuthBloc cancela la escucha de sesión', () async {
      var canceled = false;
      final controller = StreamController<AppUser?>(
        onCancel: () => canceled = true,
      );
      final bloc = AuthBloc(
        repository: _StreamAuthRepository(() => controller.stream),
      );
      final loadingState = bloc.stream.first;

      bloc.add(const AuthStarted());
      expect(await loadingState, const AuthLoading());
      await bloc.close();

      expect(canceled, isTrue);
      await controller.close();
    });

    test(
      'GoRouterRefreshStream notifica cuando cambia el stream de sesión',
      () async {
        final controller = StreamController<Object?>.broadcast();
        final refresh = GoRouterRefreshStream(controller.stream);
        var notifications = 0;
        refresh.addListener(() => notifications += 1);

        controller.add(Object());
        await Future<void>.delayed(Duration.zero);

        expect(notifications, 1);
        refresh.dispose();
        await controller.close();
      },
    );
  });
}

class _FailureThenSignedOutRepository extends _StreamAuthRepository {
  int _calls = 0;

  _FailureThenSignedOutRepository() : super(() => const Stream.empty());

  @override
  Stream<AppUser?> authStateChanges() {
    _calls += 1;
    if (_calls == 1) {
      return Stream<AppUser?>.error(Exception('Error interno del proveedor'));
    }
    return Stream<AppUser?>.value(null);
  }
}

class _StreamAuthRepository implements AuthRepository {
  const _StreamAuthRepository(this._streamFactory);

  final Stream<AppUser?> Function() _streamFactory;

  @override
  Stream<AppUser?> authStateChanges() => _streamFactory();

  @override
  AppUser? get currentUser => null;

  @override
  Future<AppUser> signIn({required String email, required String password}) =>
      throw UnimplementedError();

  @override
  Future<AppUser> signUp({required String email, required String password}) =>
      throw UnimplementedError();

  @override
  Future<void> signOut() async {}
}
