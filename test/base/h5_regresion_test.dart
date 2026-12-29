import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/features/auth/data/repositories/demo_auth_repository.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/profile_page.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:wallet_unsaac/features/weather/data/repositories/demo_weather_repository.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather_bloc.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather_event.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';

import '../support/test_data.dart';

void main() {
  testWidgets('ProfilePage muestra configuración y permite cambiar tema', (
    tester,
  ) async {
    final themeCubit = ThemeCubit();
    addTearDown(themeCubit.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (_) => AuthBloc(
              repository: DemoAuthRepository(latency: Duration.zero),
            ),
          ),
          BlocProvider<ThemeCubit>.value(value: themeCubit),
        ],
        child: const MaterialApp(home: ProfilePage()),
      ),
    );
    await tester.pump();

    expect(find.text('Perfil'), findsOneWidget);
    expect(
      find.text('Modo demo local (repositorios en memoria)'),
      findsOneWidget,
    );
    expect(find.text('Open-Meteo en vivo'), findsOneWidget);
    expect(find.text('Sin sesión activa'), findsOneWidget);
    expect(themeCubit.state, ThemeMode.light);
    await tester.ensureVisible(find.byType(SwitchListTile));
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(themeCubit.state, ThemeMode.dark);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('DashboardPage no desborda en una pantalla angosta', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<MovementsBloc>(
            create: (_) => MovementsBloc(
              repository: InMemoryWalletRepository(
                latency: Duration.zero,
                movements: sampleMovements,
              ),
            )..add(const MovementsStarted()),
          ),
          BlocProvider<WeatherBloc>(
            create: (_) => WeatherBloc(
              repository: const DemoWeatherRepository(latency: Duration.zero),
            )..add(const WeatherLoadRequested()),
          ),
        ],
        child: const MaterialApp(home: DashboardPage()),
      ),
    );

    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const ValueKey('category-chart')), findsOneWidget);
    expect(find.byKey(const ValueKey('monthly-chart')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
