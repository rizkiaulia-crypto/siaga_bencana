class ApiEndpoints {
  static const String baseUrlTews = 'https://data.bmkg.go.id/DataMKG/TEWS';

  // Endpoint Resmi BMKG Gempa
  static const String latestEarthquake = '$baseUrlTews/autogempa.json';
  static const String recentEarthquakes = '$baseUrlTews/gempaterkini.json';
  static const String feltEarthquakes = '$baseUrlTews/gempadirasakan.json';

  // Endpoint Cuaca BMKG (adm4)
  static const String weatherForecastBase =
      'https://api.bmkg.go.id/publik/prakiraan-cuaca';
}
