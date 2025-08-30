import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherService {
  static const _geoBase = 'https://geocoding-api.open-meteo.com/v1/search';
  static const _weatherBase = 'https://api.open-meteo.com/v1/forecast';

  Future<WeatherBundle> fetchByCity(String city) async {
    final geoUri = Uri.parse(
      '$_geoBase?name=${Uri.encodeQueryComponent(city)}&count=1&language=en&format=json',
    );
    final geoRes = await http.get(geoUri);
    if (geoRes.statusCode != 200) {
      throw Exception('Geocoding failed (${geoRes.statusCode})');
    }
    final g = jsonDecode(geoRes.body);
    if (g['results'] == null || g['results'].isEmpty) {
      throw Exception('City not found');
    }
    final r = g['results'][0];
    final place = Place(
      displayName: '${r['name']}, ${r['country']}',
      latitude: (r['latitude'] as num).toDouble(),
      longitude: (r['longitude'] as num).toDouble(),
      queryUsed: city,
    );
    return await _fetchForPlace(place);
  }

  Future<WeatherBundle> fetchByDeviceLocation() async {
    final perm = await _ensureLocationPermission();
    if (!perm) throw Exception('Location permission denied');
    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    final place = Place(
      displayName: 'Your location',
      latitude: pos.latitude,
      longitude: pos.longitude,
    );
    return await _fetchForPlace(place);
  }

  Future<WeatherBundle> _fetchForPlace(Place place) async {
    final uri = Uri.parse(
      '$_weatherBase?latitude=${place.latitude}&longitude=${place.longitude}'
      '&current=temperature_2m,weather_code,relative_humidity_2m,pressure_msl,wind_speed_10m'
      '&daily=weather_code,temperature_2m_max,temperature_2m_min'
      '&timezone=auto',
    );
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Weather fetch failed (${res.statusCode})');
    }
    final j = jsonDecode(res.body);

    final current = CurrentWeather(
      time: DateTime.parse(j['current']['time']),
      temperature: (j['current']['temperature_2m'] as num).toDouble(),
      weatherCode: (j['current']['weather_code'] as num).toInt(),
      windspeed: (j['current']['wind_speed_10m'] as num).toDouble(),
      humidity: j['current']['relative_humidity_2m'] != null
          ? (j['current']['relative_humidity_2m'] as num).toDouble()
          : null,
      pressure: j['current']['pressure_msl'] != null
          ? (j['current']['pressure_msl'] as num).toDouble()
          : null,
    );

    final List<DailyForecast> daily = [];
    final dates = (j['daily']['time'] as List).cast<String>();
    final tmax = (j['daily']['temperature_2m_max'] as List).cast<num>();
    final tmin = (j['daily']['temperature_2m_min'] as List).cast<num>();
    final codes = (j['daily']['weather_code'] as List).cast<num>();
    for (int i = 0; i < dates.length; i++) {
      daily.add(
        DailyForecast(
          date: DateTime.parse(dates[i]),
          tempMax: tmax[i].toDouble(),
          tempMin: tmin[i].toDouble(),
          weatherCode: codes[i].toInt(),
        ),
      );
    }

    return WeatherBundle(
      place: place,
      current: current,
      daily: daily.take(7).toList(),
    );
  }

  Future<bool> _ensureLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      return false;
    }
    return true;
  }
}
