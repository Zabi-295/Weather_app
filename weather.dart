class Place {
  final String displayName;
  final double latitude;
  final double longitude;
  final String? queryUsed;

  Place({
    required this.displayName,
    required this.latitude,
    required this.longitude,
    this.queryUsed,
  });
}

class CurrentWeather {
  final DateTime time;
  final double temperature;
  final int weatherCode;
  final double windspeed;
  final double? humidity;
  final double? pressure;

  CurrentWeather({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    required this.windspeed,
    this.humidity,
    this.pressure,
  });

  String get description {
    // Minimal descriptions based on weather code groups
    if (weatherCode == 0) return "Clear sky";
    if ([1, 2, 3].contains(weatherCode)) return "Partly cloudy";
    if ([45, 48].contains(weatherCode)) return "Foggy";
    if ([51, 53, 55, 56, 57].contains(weatherCode)) return "Drizzle";
    if ([61, 63, 65, 66, 67, 80, 81, 82].contains(weatherCode)) return "Rain";
    if ([71, 73, 75, 77, 85, 86].contains(weatherCode)) return "Snow";
    if ([95, 96, 99].contains(weatherCode)) return "Thunderstorm";
    return "Cloudy";
  }
}

class DailyForecast {
  final DateTime date;
  final double tempMax;
  final double tempMin;
  final int weatherCode;

  DailyForecast({
    required this.date,
    required this.tempMax,
    required this.tempMin,
    required this.weatherCode,
  });

  String get description {
    if (weatherCode == 0) return "Sunny";
    if ([1, 2, 3].contains(weatherCode)) return "Clouds";
    if ([45, 48].contains(weatherCode)) return "Fog";
    if ([51, 53, 55, 56, 57].contains(weatherCode)) return "Drizzle";
    if ([61, 63, 65, 66, 67, 80, 81, 82].contains(weatherCode)) return "Rain";
    if ([71, 73, 75, 77, 85, 86].contains(weatherCode)) return "Snow";
    if ([95, 96, 99].contains(weatherCode)) return "Thunder";
    return "Clouds";
  }
}

class WeatherBundle {
  final Place place;
  final CurrentWeather current;
  final List<DailyForecast> daily;
  WeatherBundle({
    required this.place,
    required this.current,
    required this.daily,
  });
}
