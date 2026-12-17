class WeatherSnapshot {
  const WeatherSnapshot({
    required this.latitude,
    required this.longitude,
    required this.temperature,
    required this.description,
    required this.observedAtUtc,
  });

  final double latitude;
  final double longitude;
  final double temperature;
  final String description;
  final DateTime observedAtUtc;

  factory WeatherSnapshot.fromJson(Map<String, dynamic> json) {
    final coord = json['coord'];
    final main = json['main'];
    final weather = json['weather'];
    final dt = json['dt'];

    if (coord is! Map<String, dynamic> ||
        coord['lat'] is! num ||
        coord['lon'] is! num ||
        main is! Map<String, dynamic> ||
        main['temp'] is! num ||
        weather is! List ||
        weather.isEmpty ||
        dt is! num) {
      throw const FormatException('Invalid weather JSON structure');
    }

    final firstWeather = weather.first;
    if (firstWeather is! Map<String, dynamic> ||
        firstWeather['description'] is! String) {
      throw const FormatException('Invalid weather description');
    }

    return WeatherSnapshot(
      latitude: (coord['lat'] as num).toDouble(),
      longitude: (coord['lon'] as num).toDouble(),
      temperature: (main['temp'] as num).toDouble(),
      description: firstWeather['description'] as String,
      observedAtUtc: DateTime.fromMillisecondsSinceEpoch(
        dt.toInt() * 1000,
        isUtc: true,
      ),
    );
  }
}

