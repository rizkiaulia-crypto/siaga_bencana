class WeatherData {
  final String locationName;
  final String timezone;
  final WeatherCurrent current;
  final List<HourlyWeather> hourly;
  final List<DailyWeather> daily;

  WeatherData({
    required this.locationName,
    required this.timezone,
    required this.current,
    required this.hourly,
    required this.daily,
  });

  factory WeatherData.fromJson(
    Map<String, dynamic> json, {
    required String locationName,
  }) {
    final currentJson = Map<String, dynamic>.from(json['current'] ?? {});
    final hourlyJson = Map<String, dynamic>.from(json['hourly'] ?? {});
    final dailyJson = Map<String, dynamic>.from(json['daily'] ?? {});

    final hourlyTimes = List<String>.from(
      hourlyJson['time'] ?? [],
    );

    final dailyTimes = List<String>.from(
      dailyJson['time'] ?? [],
    );

    List<dynamic> values(String key) =>
        List<dynamic>.from(hourlyJson[key] ?? []);

    List<dynamic> dailyValues(String key) =>
        List<dynamic>.from(dailyJson[key] ?? []);

    dynamic at(List<dynamic> list, int index) =>
        index < list.length ? list[index] : 0;

    final hourly = List.generate(hourlyTimes.length, (i) {
      return HourlyWeather(
        time: hourlyTimes[i],
        temperature: _number(at(values('temperature_2m'), i)),
        weatherCode: _number(at(values('weather_code'), i)).toInt(),
        precipitation: _number(at(values('precipitation'), i)),
        precipitationProbability: _number(
          at(values('precipitation_probability'), i),
        ),
        windSpeed: _number(at(values('wind_speed_10m'), i)),
        windDirection: _number(
          at(values('wind_direction_10m'), i),
        ),
      );
    });

    final daily = List.generate(dailyTimes.length, (i) {
      return DailyWeather(
        date: dailyTimes[i],
        weatherCode: _number(
          at(dailyValues('weather_code'), i),
        ).toInt(),
        temperatureMax: _number(
          at(dailyValues('temperature_2m_max'), i),
        ),
        temperatureMin: _number(
          at(dailyValues('temperature_2m_min'), i),
        ),
        precipitationProbability: _number(
          at(dailyValues('precipitation_probability_max'), i),
        ),
        precipitationSum: _number(
          at(dailyValues('precipitation_sum'), i),
        ),
        windSpeedMax: _number(
          at(dailyValues('wind_speed_10m_max'), i),
        ),
        windDirection: _number(
          at(dailyValues('wind_direction_10m_dominant'), i),
        ),
      );
    });

    return WeatherData(
      locationName: locationName,
      timezone: json['timezone']?.toString() ?? '',
      current: WeatherCurrent.fromJson(currentJson),
      hourly: hourly,
      daily: daily,
    );
  }

  static double _number(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class WeatherCurrent {
  final double temperature;
  final double apparentTemperature;
  final double humidity;
  final double precipitation;
  final double windSpeed;
  final double windDirection;
  final double windGusts;
  final int weatherCode;
  final int isDay;

  WeatherCurrent({
    required this.temperature,
    required this.apparentTemperature,
    required this.humidity,
    required this.precipitation,
    required this.windSpeed,
    required this.windDirection,
    required this.windGusts,
    required this.weatherCode,
    required this.isDay,
  });

  factory WeatherCurrent.fromJson(Map<String, dynamic> json) {
    double number(String key) {
      final value = json[key];
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '') ?? 0;
    }

    return WeatherCurrent(
      temperature: number('temperature_2m'),
      apparentTemperature: number('apparent_temperature'),
      humidity: number('relative_humidity_2m'),
      precipitation: number('precipitation'),
      windSpeed: number('wind_speed_10m'),
      windDirection: number('wind_direction_10m'),
      windGusts: number('wind_gusts_10m'),
      weatherCode: number('weather_code').toInt(),
      isDay: number('is_day').toInt(),
    );
  }
}

class HourlyWeather {
  final String time;
  final double temperature;
  final int weatherCode;
  final double precipitation;
  final double precipitationProbability;
  final double windSpeed;
  final double windDirection;

  HourlyWeather({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    required this.precipitation,
    required this.precipitationProbability,
    required this.windSpeed,
    required this.windDirection,
  });
}

class DailyWeather {
  final String date;
  final int weatherCode;
  final double temperatureMax;
  final double temperatureMin;
  final double precipitationProbability;
  final double precipitationSum;
  final double windSpeedMax;
  final double windDirection;

  DailyWeather({
    required this.date,
    required this.weatherCode,
    required this.temperatureMax,
    required this.temperatureMin,
    required this.precipitationProbability,
    required this.precipitationSum,
    required this.windSpeedMax,
    required this.windDirection,
  });
}
