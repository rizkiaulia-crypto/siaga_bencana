import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum WarningType {
  gempa,
  cuaca,
  banjir,
  anginKencang,
  hujanLebat,
  lainnya,
}

enum WarningLevel {
  aman,
  waspada,
  siaga,
  bahaya,
}

enum WarningSource {
  bmkg,
  openMeteo,
  appEstimate,
}

class DisasterWarning {
  final String id;
  final WarningType type;
  final WarningLevel level;
  final WarningSource source;
  final String title;
  final String description;
  final String region;
  final DateTime publishedAt;
  final DateTime? validUntil;
  final List<String> safetySteps;

  DisasterWarning({
    required this.id,
    required this.type,
    required this.level,
    required this.source,
    required this.title,
    required this.description,
    required this.region,
    required this.publishedAt,
    this.validUntil,
    required this.safetySteps,
  });

  String get typeLabel {
    switch (type) {
      case WarningType.gempa:
        return 'Gempa Bumi';
      case WarningType.cuaca:
        return 'Cuaca Ekstrem';
      case WarningType.banjir:
        return 'Banjir / Banjir Bandang';
      case WarningType.anginKencang:
        return 'Angin Kencang';
      case WarningType.hujanLebat:
        return 'Hujan Lebat';
      case WarningType.lainnya:
        return 'Bencana Lainnya';
    }
  }

  String get levelLabel {
    switch (level) {
      case WarningLevel.aman:
        return 'Aman';
      case WarningLevel.waspada:
        return 'Waspada';
      case WarningLevel.siaga:
        return 'Siaga';
      case WarningLevel.bahaya:
        return 'Bahaya';
    }
  }

  String get sourceLabel {
    switch (source) {
      case WarningSource.bmkg:
        return 'BMKG';
      case WarningSource.openMeteo:
        return 'Open-Meteo';
      case WarningSource.appEstimate:
        return 'Estimasi Aplikasi';
    }
  }

  bool get isOfficial => source == WarningSource.bmkg;

  Color get levelColor {
    switch (level) {
      case WarningLevel.aman:
        return const Color(0xFF2EAD67);
      case WarningLevel.waspada:
        return const Color(0xFFFFB300);
      case WarningLevel.siaga:
        return const Color(0xFFFF8A3D);
      case WarningLevel.bahaya:
        return const Color(0xFFE53935);
    }
  }

  IconData get typeIcon {
    switch (type) {
      case WarningType.gempa:
        return Icons.warning_amber_rounded;
      case WarningType.cuaca:
        return Icons.wb_sunny;
      case WarningType.banjir:
        return Icons.flood;
      case WarningType.anginKencang:
        return Icons.air;
      case WarningType.hujanLebat:
        return Icons.water_drop;
      case WarningType.lainnya:
        return Icons.warning_amber_rounded;
    }
  }

  String get publishedText {
    return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(publishedAt);
  }

  String get validUntilText {
    if (validUntil == null) return '-';
    return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(validUntil!);
  }

  factory DisasterWarning.fromEarthquake(Map<String, dynamic> eq) {
    final magnitude = double.tryParse(eq['magnitudo']?.toString() ?? '0') ?? 0;
    final wilayah = eq['wilayah']?.toString() ?? 'Wilayah tidak diketahui';
    final tanggal = eq['tanggal']?.toString() ?? '';
    final jam = eq['jam']?.toString() ?? '';
    final potensi = eq['potensi']?.toString() ?? '';
    final kedalaman = eq['kedalaman']?.toString() ?? '';

    final publishedAt = _parseDateTime('$tanggal $jam');

    WarningLevel level;
    if (magnitude >= 7.0) {
      level = WarningLevel.bahaya;
    } else if (magnitude >= 5.5) {
      level = WarningLevel.siaga;
    } else if (magnitude >= 4.5) {
      level = WarningLevel.waspada;
    } else {
      level = WarningLevel.aman;
    }

    String title;
    String description;
    List<String> safetySteps;

    if (level == WarningLevel.bahaya) {
      title = 'Gempa Bumi Berpotensi Tsunami';
      description = 'Gempa berkekuatan $magnitude SR terjadi di $wilayah '
          'pada $tanggal $jam dengan kedalaman $kedalaman km. '
          'Potensi: $potensi.';
      safetySteps = [
        'Segera evakuasi ke tempat terbuka yang tinggi.',
        'Hindari bangunan yang retak atau rusak.',
        'Waspada terhadap gempa susulan.',
        'Ikuti instruksi dari petugas pengemudi evakuasi.',
      ];
    } else if (level == WarningLevel.siaga) {
      title = 'Gempa Bumi Kuat';
      description = 'Gempa berkekuatan $magnitude SR terjadi di $wilayah '
          'pada $tanggal $jam dengan kedalaman $kedalaman km.';
      safetySteps = [
        'Keluar dari gedung dengan tertib.',
        'Waspada terhadap gempa susulan.',
        'Pantau informasi resmi dari BMKG.',
      ];
    } else if (level == WarningLevel.waspada) {
      title = 'Gempa Bumi Dirasakan';
      description = 'Gempa berkekuatan $magnitude SR terjadi di $wilayah '
          'pada $tanggal $jam dengan kedalaman $kedalaman km.';
      safetySteps = [
        'Tetap tenang dan pantau perkembangan.',
        'Hindari bangunan yang rapuh.',
        'Pantau informasi resmi dari BMKG.',
      ];
    } else {
      title = 'Gempa Ringan';
      description = 'Gempa berkekuatan $magnitude SR terjadi di $wilayah '
          'pada $tanggal $jam dengan kedalaman $kedalaman km.';
      safetySteps = [
        'Tidak ada ancaman langsung.',
        'Tetap pantau informasi resmi dari BMKG.',
      ];
    }

    return DisasterWarning(
      id: 'eq_${eq['datetime'] ?? DateTime.now().millisecondsSinceEpoch}',
      type: WarningType.gempa,
      level: level,
      source: WarningSource.bmkg,
      title: title,
      description: description,
      region: wilayah,
      publishedAt: publishedAt,
      safetySteps: safetySteps,
    );
  }

  factory DisasterWarning.fromWeather(Map<String, dynamic> weather) {
    final code = (weather['weather_code'] as num?)?.toInt() ?? 0;
    final wind = (weather['wind_speed_10m'] as num?)?.toDouble() ?? 0;
    final rain = (weather['precipitation'] as num?)?.toDouble() ?? 0;
    final gust = (weather['wind_gusts_10m'] as num?)?.toDouble() ?? 0;
    final region = weather['location']?.toString() ?? 'Lokasi Anda';
    final timeStr = weather['time']?.toString() ?? '';
    final publishedAt = _parseDateTime(timeStr);

    WarningLevel level;
    String title;
    String description;
    List<String> safetySteps;

    if (code >= 95 || gust >= 70) {
      level = WarningLevel.bahaya;
      title = 'Badai Petir / Angin Kencang';
      description = 'Indikasi badai petir atau angin kencang di $region. '
          'Kode cuaca WMO: $code, kecepatan angin: $wind km/jam, '
          'hembusan angin: $gust km/jam.';
      safetySteps = [
        'Berlindung di dalam bangunan yang aman.',
        'Hindari pohon tinggi dan peralatan listrik.',
        'Jangan beraktivitas di luar ruangan.',
      ];
    } else if (code >= 80 || rain >= 20 || wind >= 50) {
      level = WarningLevel.siaga;
      title = 'Hujan Lebat / Angin Kencang';
      description = 'Indikasi hujan lebat atau angin kencang di $region. '
          'Kode cuaca WMO: $code, curah hujan: $rain mm, '
          'kecepatan angin: $wind km/jam.';
      safetySteps = [
        'Hindari daerah rawan banjir dan genangan air.',
        'Siapkan payung atau jas hujan.',
        'Hindari pohon besar dan bangunan tidak kokoh.',
      ];
    } else if (code >= 61 || rain >= 10 || wind >= 30) {
      level = WarningLevel.waspada;
      title = 'Hujan / Angin Sedang';
      description = 'Indikasi hujan atau angin sedang di $region. '
          'Kode cuaca WMO: $code, curah hujan: $rain mm.';
      safetySteps = [
        'Siapkan payung ketika bepergian.',
        'Pantau perkembangan cuaca.',
      ];
    } else {
      level = WarningLevel.aman;
      title = 'Cuaca Normal';
      description = 'Kondisi cuaca relatif normal di $region. '
          'Kode cuaca WMO: $code.';
      safetySteps = [
        'Tidak ada peringatan khusus.',
        'Tetap pantau informasi cuaca terkini.',
      ];
    }

    return DisasterWarning(
      id: 'wx_${DateTime.now().millisecondsSinceEpoch}',
      type: WarningType.cuaca,
      level: level,
      source: WarningSource.openMeteo,
      title: title,
      description: description,
      region: region,
      publishedAt: publishedAt,
      safetySteps: safetySteps,
    );
  }

  static DateTime _parseDateTime(String? value) {
    if (value == null || value.isEmpty) return DateTime.now();
    try {
      return DateTime.parse(value);
    } catch (_) {
      return DateTime.now();
    }
  }
}
