import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wallet_unsaac/features/weather/data/repositories/http_weather_repository.dart';
import 'package:wallet_unsaac/features/weather/domain/errors/weather_exception.dart';

void main() {
  test('una respuesta JSON de tipo lista se clasifica como error de formato', () async {
    final repository = HttpWeatherRepository(
      client: MockClient((request) async => http.Response('[1, 2, 3]', 200)),
    );

    await expectLater(
      repository.fetchCurrent(),
      throwsA(isA<WeatherFormatException>()),
    );
    repository.close();
  });
}
