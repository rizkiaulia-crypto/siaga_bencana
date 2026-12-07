class DisasterHelperService {
  static Map<String, String> evaluateEarthquakeRisk({
    required double magnitude,
    required double depthKm,
  }) {
    if (magnitude >= 7.0) {
      return {
        'level': 'BAHAYA TINGGI (KRITIS)',
        'action':
            'Segera evakuasi ke tempat terbuka yang tinggi! Hindari bangunan retak dan potensi tsunami.',
        'color': 'red',
      };
    } else if (magnitude >= 5.5) {
      return {
        'level': 'WASPADA (POTENSI KERUSAKAN)',
        'action':
            'Keluar dari gedung dengan tertib. Waspada terhadap gempa susulan.',
        'color': 'orange',
      };
    } else {
      return {
        'level': 'AMAN / GETARAN RINGAN',
        'action': 'Tetap tenang dan pantau informasi resmi dari BMKG.',
        'color': 'green',
      };
    }
  }

  static getEmergencyContacts() {
    return [
      {
        'name': 'BASARNAS (Badan Nasional Pencarian & Pertolongan)',
        'number': '115',
        'category': 'Evakuasi & SAR',
      },
      {
        'name': 'Posko Siaga Bencana BNPB',
        'number': '021-512345',
        'category': 'Pusat Komando',
      },
      {
        'name': 'Ambulans / Darurat Medis',
        'number': '118',
        'category': 'Medis',
      },
      {
        'name': 'Pemadam Kebakaran & Penyelamatan',
        'number': '113',
        'category': 'Kebakaran/Darurat',
      },
      {
        'name': 'Kepolisian Republik Indonesia (POLRI)',
        'number': '110',
        'category': 'Keamanan',
      },
    ];
  }

  static getEmergencyChecklist() {
    return [
      {
        'item': 'Dokumen Penting (Sertifikat, KTP, KK dalam wadah kedap air)',
        'isDone': true
      },
      {'item': 'Kotak P3K & Obat-obatan pribadi', 'isDone': true},
      {
        'item': 'Air minum kemasan (minimal 2 liter per orang)',
        'isDone': false
      },
      {'item': 'Makanan siap saji / kering tahan lama', 'isDone': false},
      {'item': 'Senter / Headlamp & baterai cadangan', 'isDone': false},
      {'item': 'Powerbank dan kabel pengisi daya ponsel', 'isDone': true},
      {'item': 'Peluit darurat (untuk memberi sinyal)', 'isDone': false},
      {'item': 'Masker N95 atau masker pelindung debu/asap', 'isDone': false},
    ];
  }
}
