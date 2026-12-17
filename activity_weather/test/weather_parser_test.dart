import 'package:flutter_test/flutter_test.dart';
import 'package:activity_weather/models/weather_snapshot.dart';

void main() {
  group('WeatherSnapshot.fromJson', () {
    test('parses valid weather JSON correctly', () {
      final fixture = <String, dynamic>{
        'coord': {'lat': 13.7563, 'lon': 100.5018},
        'main': {'temp': 31.5},
        'weather': [
          {'description': 'light rain'},
        ],
        'dt': 1764666000,
      };

      final result = WeatherSnapshot.fromJson(fixture);

      expect(result.latitude, 13.7563);
      expect(result.longitude, 100.5018);
      expect(result.temperature, 31.5);
      expect(result.description, 'light rain');
      expect(
        result.observedAtUtc,
        DateTime.fromMillisecondsSinceEpoch(1764666000 * 1000, isUtc: true),
      );
    });

    test('throws FormatException when main.temp is missing', () {
      final malformed = <String, dynamic>{
        'coord': {'lat': 13.7563, 'lon': 100.5018},
        'main': <String, dynamic>{},
        'weather': [
          {'description': 'light rain'},
        ],
        'dt': 1764666000,
      };

      expect(
        () => WeatherSnapshot.fromJson(malformed),
        throwsA(isA<FormatException>()),
      );
    });
  });
}

