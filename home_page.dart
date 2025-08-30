import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';
import 'search_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final WeatherService _service = WeatherService();
  WeatherBundle? _bundle;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadByLocation();
  }

  Future<void> _loadByLocation() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final b = await _service.fetchByDeviceLocation();
      setState(() {
        _bundle = b;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _loadByCity(String city) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final b = await _service.fetchByCity(city);
      setState(() {
        _bundle = b;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather ☀️'),
        actions: [
          IconButton(
            tooltip: 'Search city',
            icon: const Icon(Icons.search),
            onPressed: () async {
              final q = await Navigator.push<String?>(
                context,
                MaterialPageRoute(builder: (_) => const SearchPage()),
              );
              if (q != null && q.trim().isNotEmpty) {
                await _loadByCity(q.trim());
              }
            },
          ),
          IconButton(
            tooltip: 'Use my location',
            icon: const Icon(Icons.my_location),
            onPressed: _loadByLocation,
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            if (_bundle != null) {
              if (_bundle!.place.queryUsed != null) {
                await _loadByCity(_bundle!.place.queryUsed!);
              } else {
                await _loadByLocation();
              }
            } else {
              await _loadByLocation();
            }
          },
          child: _content(),
        ),
      ),
    );
  }

  Widget _content() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 12),
              Text('Error: $_error', textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: _loadByLocation,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    if (_bundle == null) {
      return const Center(child: Text('No data'));
    }

    final b = _bundle!;
    final current = b.current;
    final city = b.place.displayName;
    final date = DateFormat.yMMMMEEEEd().format(current.time);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Header card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Theme.of(context).colorScheme.primaryContainer,
                Theme.of(context).colorScheme.secondaryContainer,
              ],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(_iconForCode(current.weatherCode), size: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          city,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          date,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    '${current.temperature.toStringAsFixed(0)}°C',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    current.description,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  _chip(
                    Icons.air,
                    'Wind',
                    '${current.windspeed.toStringAsFixed(0)} km/h',
                  ),
                  _chip(
                    Icons.water_drop,
                    'Humidity',
                    '${current.humidity?.toStringAsFixed(0) ?? '--'}%',
                  ),
                  _chip(
                    Icons.compress,
                    'Pressure',
                    '${current.pressure?.toStringAsFixed(0) ?? '--'} hPa',
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          '7‑Day Forecast',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...b.daily.map(
          (d) => Card(
            elevation: 0,
            color: Theme.of(
              context,
            ).colorScheme.surfaceVariant.withOpacity(0.4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              leading: Icon(_iconForCode(d.weatherCode), size: 28),
              title: Text(DateFormat.EEEE().format(d.date)),
              subtitle: Text(d.description),
              trailing: Text(
                '${d.tempMax.toStringAsFixed(0)}° / ${d.tempMin.toStringAsFixed(0)}°',
              ),
            ),
          ),
        ),
        const SizedBox(height: 48),
      ],
    );
  }

  Widget _chip(IconData icon, String label, String value) {
    return Chip(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      avatar: Icon(icon, size: 18),
      label: Text('$label: $value'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  static IconData _iconForCode(int code) {
    // Open-Meteo weather codes mapping (simplified)
    if (code == 0) return Icons.wb_sunny_outlined;
    if ([1, 2, 3].contains(code)) return Icons.cloud_outlined;
    if ([45, 48].contains(code)) return Icons.foggy;
    if ([51, 53, 55, 56, 57].contains(code)) return Icons.grain;
    if ([61, 63, 65, 66, 67, 80, 81, 82].contains(code))
      return Icons.umbrella_outlined;
    if ([71, 73, 75, 77, 85, 86].contains(code)) return Icons.ac_unit;
    if ([95, 96, 99].contains(code)) return Icons.thunderstorm_outlined;
    return Icons.cloud;
  }
}
