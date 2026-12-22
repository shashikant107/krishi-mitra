import 'dart:convert';

import 'package:flutter/material.dart';
import 'app_language.dart';
import 'package:http/http.dart' as http;

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final _cityController = TextEditingController(text: 'Bengaluru');
  bool _loading = false;
  String? _error;
  String _place = 'Bengaluru';
  Map<String, dynamic>? _current;
  Map<String, dynamic>? _daily;
  List<dynamic> _hourlyProbabilities = [];

  @override
  void initState() {
    super.initState();
    _loadWeather('Bengaluru');
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _loadWeather(String city) async {
    final query = city.trim();
    if (query.isEmpty) {
      setState(() => _error = 'Enter a town or city name.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final geoUri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
        'name': query,
        'count': '1',
        'language': 'en',
        'format': 'json',
      });
      final geoResponse = await http.get(geoUri).timeout(const Duration(seconds: 15));
      if (geoResponse.statusCode != 200) throw Exception('Could not find that place. Check your internet and try again.');
      final geoData = jsonDecode(geoResponse.body) as Map<String, dynamic>;
      final results = geoData['results'] as List<dynamic>?;
      if (results == null || results.isEmpty) throw Exception('Place not found. Try a nearby town or district.');
      final place = Map<String, dynamic>.from(results.first as Map);
      final latitude = (place['latitude'] as num).toDouble();
      final longitude = (place['longitude'] as num).toDouble();

      final weatherUri = Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current': 'temperature_2m,relative_humidity_2m,apparent_temperature,precipitation,weather_code,wind_speed_10m',
        'hourly': 'precipitation_probability',
        'daily': 'precipitation_probability_max,precipitation_sum,weather_code',
        'forecast_days': '3',
        'timezone': 'auto',
      });
      final response = await http.get(weatherUri).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) throw Exception('Weather service is unavailable. Please try again later.');
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        _place = '${place['name']}, ${place['admin1'] ?? place['country'] ?? ''}'.trim();
        _current = Map<String, dynamic>.from(data['current'] as Map);
        _daily = Map<String, dynamic>.from(data['daily'] as Map);
        final hourly = data['hourly'] as Map<String, dynamic>;
        _hourlyProbabilities = hourly['precipitation_probability'] as List<dynamic>? ?? [];
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  String _condition(int code) {
    if (code == 0) return 'Clear sky';
    if ([1, 2, 3].contains(code)) return 'Partly cloudy';
    if ([45, 48].contains(code)) return 'Fog';
    if ([51, 53, 55, 56, 57].contains(code)) return 'Drizzle';
    if ([61, 63, 65, 66, 67].contains(code)) return 'Rain';
    if ([71, 73, 75, 77].contains(code)) return 'Snow';
    if ([80, 81, 82].contains(code)) return 'Rain showers';
    if ([85, 86].contains(code)) return 'Snow showers';
    if ([95, 96, 99].contains(code)) return 'Thunderstorm';
    return 'Weather update';
  }

  int _asInt(dynamic value) => value is num ? value.round() : 0;
  double _asDouble(dynamic value) => value is num ? value.toDouble() : 0;

  @override
  Widget build(BuildContext context) {
    final current = _current;
    final daily = _daily;
    final rainChance = daily == null ? 0 : _asInt((daily['precipitation_probability_max'] as List?)?.first);
    final rainAmount = daily == null ? 0.0 : _asDouble((daily['precipitation_sum'] as List?)?.first);
    final weatherCode = current == null ? 0 : _asInt(current['weather_code']);
    final showRainAlert = rainChance >= 60 || rainAmount >= 2;
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Weather & Rain Alerts')),
        backgroundColor: const Color(0xFF176B3A),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Check local weather before planning farm work.',
              style: TextStyle(fontSize: 15, color: Colors.black54)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _cityController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.search,
                  onSubmitted: _loadWeather,
                  decoration: const InputDecoration(
                    labelText: 'Town or city',
                    hintText: 'e.g. Mysuru',
                    prefixIcon: Icon(Icons.location_on_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _loading ? null : () => _loadWeather(_cityController.text),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF176B3A),
                  padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 14),
                ),
                child: const Icon(Icons.search),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (_loading)
            const Center(child: Padding(
              padding: EdgeInsets.all(28),
              child: CircularProgressIndicator(),
            )),
          if (_error != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(14)),
              child: Text(_error!, style: const TextStyle(color: Colors.brown)),
            ),
          if (current != null && daily != null && !_loading) ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF176B3A),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_place, style: const TextStyle(color: Colors.white70, fontSize: 16)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.cloud, color: Colors.white, size: 46),
                      const SizedBox(width: 12),
                      Text('${_asInt(current['temperature_2m'])}°C',
                          style: const TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Text(_condition(weatherCode), style: const TextStyle(color: Colors.white, fontSize: 17)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (showRainAlert)
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(color: Colors.orange.shade100, borderRadius: BorderRadius.circular(14)),
                child: Row(
                  children: [
                    const Icon(Icons.umbrella, color: Colors.deepOrange, size: 30),
                    const SizedBox(width: 10),
                    Expanded(child: Text(
                      'Rain alert: ${rainChance}% chance of rain today. Plan spraying and harvesting carefully.',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    )),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(color: const Color(0xFFE5F3E7), borderRadius: BorderRadius.circular(14)),
                child: Text('No high-rain alert right now. Today’s rain chance: $rainChance%.',
                    style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF176B3A))),
              ),
            const SizedBox(height: 14),
            Card(
              color: Colors.white,
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _metric('Feels like', '${_asInt(current['apparent_temperature'])}°C', Icons.thermostat),
                    const Divider(),
                    _metric('Humidity', '${_asInt(current['relative_humidity_2m'])}%', Icons.water_drop_outlined),
                    const Divider(),
                    _metric('Wind speed', '${_asInt(current['wind_speed_10m'])} km/h', Icons.air),
                    const Divider(),
                    _metric('Rain today (forecast)', '${rainAmount.toStringAsFixed(1)} mm', Icons.grain),
                    const Divider(),
                    _metric('Rain chance today', '$rainChance%', Icons.umbrella_outlined),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Rain chance over the next 24 hours',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            const SizedBox(height: 8),
            if (_hourlyProbabilities.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _hourlyProbabilities.take(24).toList().asMap().entries.map((entry) {
                  return Chip(label: Text('${entry.key}h  ${_asInt(entry.value)}%'));
                }).toList(),
              ),
            const SizedBox(height: 12),
            const Text('Forecasts are estimates, not official warnings. Check local government advisories during severe weather.',
                style: TextStyle(color: Colors.black54, fontSize: 12)),
          ],
        ],
      ),
    );
  }

  Widget _metric(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF176B3A)),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
