import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../data/activity_database.dart';
import '../data/city_catalog.dart';
import '../data/weather_api.dart';
import '../data/weather_cache_repository.dart';
import '../models/weather_snapshot.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  static const _apiKey = String.fromEnvironment('OPENWEATHER_API_KEY');

  Database? _db;
  WeatherCacheRepository? _cache;

  City _selectedCity = cities.first;
  bool _isLoading = false;
  String? _errorMessage;
  String? _warningMessage;
  WeatherSnapshot? _snapshot;
  bool _isCached = false;
  DateTime? _fetchedAtLocal;

  @override
  void initState() {
    super.initState();
    _initDb();
  }

  @override
  void dispose() {
    _db?.close();
    super.dispose();
  }

  Future<void> _initDb() async {
    final db = await openActivityDatabase();
    if (!mounted) {
      await db.close();
      return;
    }
    setState(() {
      _db = db;
      _cache = WeatherCacheRepository(db);
    });
  }

  Future<void> _loadWeather() async {
    final requestedCity = _selectedCity;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _warningMessage = null;
    });

    try {
      final json = await fetchCurrentWeather(
        latitude: requestedCity.latitude,
        longitude: requestedCity.longitude,
        apiKey: _apiKey,
      );
      final snapshot = WeatherSnapshot.fromJson(json);
      final nowUtc = DateTime.now().toUtc();

      String? saveWarning;
      if (_cache != null) {
        try {
          await _cache!.save(
            cityKey: requestedCity.key,
            cityName: requestedCity.name,
            snapshot: snapshot,
            fetchedAtUtc: nowUtc,
          );
        } catch (e) {
          saveWarning = 'ดึงข้อมูลสดสำเร็จ แต่บันทึก cache ไม่ได้: $e';
        }
      }

      if (!mounted || _selectedCity.key != requestedCity.key) return;
      setState(() {
        _snapshot = snapshot;
        _isCached = false;
        _fetchedAtLocal = nowUtc.toLocal();
        _warningMessage = saveWarning;
      });
    } on SocketException {
      await _tryLoadFromCache(requestedCity);
    } on TimeoutException {
      await _tryLoadFromCache(requestedCity);
    } on HttpException catch (e) {
      if (!mounted || _selectedCity.key != requestedCity.key) return;
      setState(() {
        _errorMessage = 'HTTP Error: ${e.message}';
      });
    } on FormatException catch (e) {
      if (!mounted || _selectedCity.key != requestedCity.key) return;
      setState(() {
        _errorMessage = 'ข้อมูลไม่ถูกต้อง: ${e.message}';
      });
    } catch (e) {
      if (!mounted || _selectedCity.key != requestedCity.key) return;
      setState(() {
        _errorMessage = 'เกิดข้อผิดพลาด: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _tryLoadFromCache(City requestedCity) async {
    if (_cache == null) {
      if (!mounted || _selectedCity.key != requestedCity.key) return;
      setState(() {
        _errorMessage = 'ไม่สามารถเชื่อมต่อเครือข่ายได้ และฐานข้อมูลยังไม่พร้อม';
      });
      return;
    }

    final cached = await _cache!.read(requestedCity.key);
    if (!mounted || _selectedCity.key != requestedCity.key) return;

    if (cached == null) {
      setState(() {
        _snapshot = null;
        _isCached = false;
        _fetchedAtLocal = null;
        _errorMessage = 'ออฟไลน์: ไม่มีข้อมูลที่บันทึกไว้สำหรับ${requestedCity.name}';
      });
    } else {
      setState(() {
        _snapshot = cached.snapshot;
        _isCached = true;
        _fetchedAtLocal = cached.fetchedAtUtc.toLocal();
        _errorMessage = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('สภาพอากาศ'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<City>(
              value: _selectedCity,
              decoration: const InputDecoration(
                labelText: 'เลือกเมือง',
                border: OutlineInputBorder(),
              ),
              items: cities.map((city) {
                return DropdownMenuItem(
                  value: city,
                  child: Text(city.name),
                );
              }).toList(),
              onChanged: _isLoading
                  ? null
                  : (value) {
                      if (value != null && value.key != _selectedCity.key) {
                        setState(() {
                          _selectedCity = value;
                          _snapshot = null;
                          _errorMessage = null;
                          _warningMessage = null;
                          _isCached = false;
                          _fetchedAtLocal = null;
                        });
                      }
                    },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isLoading ? null : _loadWeather,
              child: const Text('ดึงข้อมูลอากาศ'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _isLoading
                  ? null
                  : () {
                      setState(() {
                        _errorMessage = null;
                        _snapshot = null;
                      });
                      try {
                        WeatherSnapshot.fromJson({
                          'coord': {'lat': 13.7563, 'lon': 100.5018},
                          'main': <String, dynamic>{},
                          'weather': [
                            {'description': 'broken clouds'},
                          ],
                          'dt': 1797487541,
                        });
                      } on FormatException catch (e) {
                        setState(() {
                          _errorMessage = 'ข้อมูลไม่ถูกต้อง: ${e.message}';
                        });
                      }
                    },
              child: const Text('ทดสอบข้อมูลไม่ครบ (ไม่มี main.temp)'),
            ),
            const SizedBox(height: 24),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_errorMessage != null)
              Card(
                color: Colors.red[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              )
            else if (_snapshot != null)
              Card(
                color: _isCached ? Colors.amber[50] : Colors.teal[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_isCached)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber[200],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'ข้อมูลที่บันทึกไว้ (ออฟไลน์)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      if (_warningMessage != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            _warningMessage!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.deepOrange,
                            ),
                          ),
                        ),
                      Text(
                        _selectedCity.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'อุณหภูมิ: ${_snapshot!.temperature.toStringAsFixed(1)} °C',
                        style: const TextStyle(fontSize: 16),
                      ),
                      Text(
                        'สภาพอากาศ: ${_snapshot!.description}',
                        style: const TextStyle(fontSize: 16),
                      ),
                      if (_fetchedAtLocal != null)
                        Text(
                          'เวลาที่ดึงข้อมูล: ${_fetchedAtLocal!.toString().substring(0, 19)}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
