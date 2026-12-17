import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

Future<Map<String, dynamic>> fetchCurrentWeather({
  required double latitude,
  required double longitude,
  required String apiKey,
}) async {
  final uri = Uri.https(
    'api.openweathermap.org',
    '/data/2.5/weather',
    {
      'lat': latitude.toString(),
      'lon': longitude.toString(),
      'appid': apiKey,
      'units': 'metric',
    },
  );

  final response = await http
      .get(uri)
      .timeout(const Duration(seconds: 10));

  if (response.statusCode != 200) {
    throw HttpException('Weather request failed (status: ${response.statusCode})');
  }

  final decoded = jsonDecode(response.body);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('Expected a JSON object');
  }

  final main = decoded['main'];
  if (main is! Map<String, dynamic> || main['temp'] is! num) {
    throw const FormatException('Invalid or missing main.temp');
  }

  final weather = decoded['weather'];
  if (weather is! List || weather.isEmpty) {
    throw const FormatException('Invalid or empty weather list');
  }

  final firstWeather = weather.first;
  if (firstWeather is! Map<String, dynamic> ||
      firstWeather['description'] is! String) {
    throw const FormatException('Invalid or missing weather description');
  }

  return decoded;
}

