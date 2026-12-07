class EarthquakeModel {
  final String tanggal;
  final String jam;
  final String datetime;
  final String koordinat;
  final String lintang;
  final String bujur;
  final String magnitudo;
  final String kedalaman;
  final String wilayah;
  final String potensi;
  final String dirasakan;
  final String shakemap;

  EarthquakeModel({
    required this.tanggal,
    required this.jam,
    required this.datetime,
    required this.koordinat,
    required this.lintang,
    required this.bujur,
    required this.magnitudo,
    required this.kedalaman,
    required this.wilayah,
    required this.potensi,
    required this.dirasakan,
    required this.shakemap,
  });

  factory EarthquakeModel.fromJson(Map<String, dynamic> json) {
    // Menangkap semua kemungkinan variasi key dari BMKG (terutama 'magnitude' huruf kecil)
    final rawMag = json['magnitude'] ??
        json['Magnitude'] ??
        json['Magnitudo'] ??
        json['magnitudo'] ??
        json['Mag'] ??
        json['mag'] ??
        '0';

    return EarthquakeModel(
      tanggal: json['Tanggal']?.toString() ?? '',
      jam: json['Jam']?.toString() ?? '',
      datetime: json['DateTime']?.toString() ?? '',
      koordinat: json['Coordinates']?.toString() ?? '',
      lintang: json['Lintang']?.toString() ?? '',
      bujur: json['Bujur']?.toString() ?? '',
      magnitudo:
          rawMag.toString(), // Mengonversi angka/string apa pun dengan aman
      kedalaman: json['Kedalaman']?.toString() ?? '',
      wilayah: json['Wilayah']?.toString() ?? '',
      potensi: json['Potensi']?.toString() ?? '',
      dirasakan: json['Dirasakan']?.toString() ?? '-',
      shakemap: json['Shakemap']?.toString() ?? '',
    );
  }
}
