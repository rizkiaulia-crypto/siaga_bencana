import 'package:flutter/material.dart';
import 'package:siaga_bencana/features/earthquake/models/earthquake_model.dart';

void showEarthquakeDetail(BuildContext context, EarthquakeModel eq) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF1A1A2E),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      return _EarthquakeDetailSheet(eq: eq);
    },
  );
}

class _EarthquakeDetailSheet extends StatefulWidget {
  final EarthquakeModel eq;

  const _EarthquakeDetailSheet({required this.eq});

  @override
  State<_EarthquakeDetailSheet> createState() => _EarthquakeDetailSheetState();
}

class _EarthquakeDetailSheetState extends State<_EarthquakeDetailSheet> {
  bool _showRiskCalculator = false;
  late RiskAssessment _risk;

  @override
  void initState() {
    super.initState();
    _risk = _calculateRisk(widget.eq);
  }

  RiskAssessment _calculateRisk(EarthquakeModel eq) {
    final mag = double.tryParse(eq.magnitudo) ?? 0.0;
    final depthStr = eq.kedalaman.replaceAll(RegExp(r'[^0-9.]'), '');
    final depth = double.tryParse(depthStr) ?? 0.0;
    final potensi = eq.potensi.toLowerCase();

    // Risk scoring algorithm
    double riskScore = 0;

    // Magnitude factor (0-50 points)
    if (mag >= 7.0) {
      riskScore += 50;
    } else if (mag >= 6.0) {
      riskScore += 40;
    } else if (mag >= 5.0) {
      riskScore += 30;
    } else if (mag >= 4.0) {
      riskScore += 20;
    } else if (mag >= 3.0) {
      riskScore += 10;
    }

    // Depth factor (0-20 points) - shallower = more dangerous
    if (depth <= 10) {
      riskScore += 20;
    } else if (depth <= 30) {
      riskScore += 15;
    } else if (depth <= 70) {
      riskScore += 10;
    } else {
      riskScore += 5;
    }

    // Tsunami potential factor (0-30 points)
    if (potensi.contains('tsunami') || potensi.contains('berpotensi tsunami')) {
      riskScore += 30;
    } else if (potensi.contains('tidak') && !potensi.contains('berpotensi')) {
      riskScore += 0;
    } else {
      riskScore += 10;
    }

    // Felt report factor
    if (eq.dirasakan.toLowerCase().contains('dirasakan') ||
        eq.dirasakan.contains('1')) {
      riskScore += 10;
    }

    // Clamp
    riskScore = riskScore.clamp(0, 100).toDouble();

    RiskLevel level;
    Color color;
    String label;
    String instruction;

    if (riskScore >= 75) {
      level = RiskLevel.kritis;
      color = Colors.red;
      label = 'KRITIS';
      instruction =
          'EVACUASI SEGERA ke tempat tinggi/jauh dari pantai. Ikuti perintah BPBD. Jangan kembali sebelum status aman resmi.';
    } else if (riskScore >= 50) {
      level = RiskLevel.waspada;
      color = Colors.orange;
      label = 'WASPADA TINGGI';
      instruction =
          'Siapkan tas siaga & rencana evakuasi. Jauhi area rawan longsor/tsunami. Pantau info BMKG & BPBD.';
    } else if (riskScore >= 25) {
      level = RiskLevel.waspada;
      color = Colors.yellow.shade800;
      label = 'WASPADA';
      instruction =
          'Tetap di tempat aman. Periksa kerusakan bangunan. Waspada gempa susulan & longsor.';
    } else {
      level = RiskLevel.aman;
      color = Colors.green;
      label = 'AMAN RELATIF';
      instruction =
          'Tidak ada ancaman langsung. Tetap waspada gempa susulan. Periksa kondisi bangunan sekitar.';
    }

    return RiskAssessment(
      score: riskScore.toInt(),
      level: level,
      color: color,
      label: label,
      instruction: instruction,
      magnitude: mag,
      depth: depth,
      hasTsunamiRisk:
          potensi.contains('tsunami') || potensi.contains('berpotensi tsunami'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF1A1A2E),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[600],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Header
              Row(
                children: [
                  Icon(Icons.warning_amber_rounded,
                      color: _risk.color, size: 28),
                  const SizedBox(width: 8),
                  const Text(
                    'Detail Informasi Gempa',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  const Spacer(),
                  _RiskLevelBadge(risk: _risk),
                ],
              ),
              const Divider(color: Colors.white24, height: 24),

              // Basic Info
              _buildDetailRow(Icons.map, 'Wilayah', widget.eq.wilayah),
              _buildDetailRow(
                  Icons.bolt, 'Magnitudo', '${widget.eq.magnitudo} SR'),
              _buildDetailRow(Icons.waves, 'Kedalaman', widget.eq.kedalaman),
              _buildDetailRow(Icons.access_time, 'Waktu',
                  '${widget.eq.tanggal} - ${widget.eq.jam}'),
              _buildDetailRow(
                  Icons.location_on, 'Koordinat', widget.eq.koordinat),
              _buildDetailRow(Icons.notification_important, 'Potensi Tsunami',
                  widget.eq.potensi),
              _buildDetailRow(Icons.people, 'Dirasakan', widget.eq.dirasakan),
              const SizedBox(height: 16),

              // Risk Calculator Section
              _buildRiskCalculatorSection(),

              const SizedBox(height: 24),

              // Close Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2EAD67),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.check, color: Colors.white),
                  label: const Text('Tutup',
                      style: TextStyle(color: Colors.white, fontSize: 16)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRiskCalculatorSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.calculate, color: _risk.color, size: 24),
            const SizedBox(width: 8),
            Text(
              'Kalkulator Risiko Mandiri',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _risk.color),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: () =>
                  setState(() => _showRiskCalculator = !_showRiskCalculator),
              icon: Icon(
                  _showRiskCalculator ? Icons.expand_less : Icons.expand_more,
                  color: _risk.color),
              label: Text(
                  _showRiskCalculator ? 'Sembunyikan' : 'Tampilkan Detail',
                  style: TextStyle(color: _risk.color)),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Risk Score Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _risk.color.withAlpha(51),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _risk.color.withAlpha(127)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Skor Risiko: ${_risk.score}/100',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _risk.color),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _risk.label,
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _risk.color),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 80,
                    height: 80,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: _risk.score / 100,
                          strokeWidth: 8,
                          backgroundColor: Colors.white12,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(_risk.color),
                        ),
                        Text(
                          '${_risk.score}',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: _risk.color),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                _risk.instruction,
                style: const TextStyle(
                    fontSize: 13, color: Colors.white70, height: 1.5),
              ),
            ],
          ),
        ),

        if (_showRiskCalculator) ...[
          const SizedBox(height: 16),
          const Divider(color: Colors.white24),
          const SizedBox(height: 12),
          const Text('Detail Penilaian:',
              style:
                  TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          _buildRiskFactor('Magnitudo (${_risk.magnitude} SR)',
              _getMagnitudePoints(_risk.magnitude), 50),
          _buildRiskFactor('Kedalaman (${_risk.depth.toInt()} km)',
              _getDepthPoints(_risk.depth), 20),
          _buildRiskFactor(
              'Potensi Tsunami', _risk.hasTsunamiRisk ? 30 : 0, 30),
          _buildRiskFactor('Dirasakan', eqDirasakanPoints(), 10),
          const SizedBox(height: 8),
          Text(
            'Total skor dihitung dari bobot parameter di atas. Semakin tinggi skor, semakin prioritas evakuasi.',
            style: TextStyle(fontSize: 11, color: Colors.grey[500]),
          ),
        ],
      ],
    );
  }

  int _getMagnitudePoints(double mag) {
    if (mag >= 7.0) return 50;
    if (mag >= 6.0) return 40;
    if (mag >= 5.0) return 30;
    if (mag >= 4.0) return 20;
    if (mag >= 3.0) return 10;
    return 0;
  }

  int _getDepthPoints(double depth) {
    if (depth <= 10) return 20;
    if (depth <= 30) return 15;
    if (depth <= 70) return 10;
    return 5;
  }

  int eqDirasakanPoints() {
    final dirasakan = widget.eq.dirasakan.toLowerCase();
    return (dirasakan.contains('dirasakan') || dirasakan.contains('1'))
        ? 10
        : 0;
  }

  Widget _buildRiskFactor(String label, int points, int maxPoints) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: const TextStyle(fontSize: 13, color: Colors.white70)),
          ),
          Text(
            '$points/$maxPoints',
            style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 80,
            child: LinearProgressIndicator(
              value: points / maxPoints,
              minHeight: 6,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(
                points > maxPoints * 0.7
                    ? Colors.red
                    : points > maxPoints * 0.4
                        ? Colors.orange
                        : Colors.green,
              ),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 12),
          SizedBox(
              width: 110,
              child: Text(label,
                  style: const TextStyle(color: Colors.grey, fontSize: 13))),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

class _RiskLevelBadge extends StatelessWidget {
  final RiskAssessment risk;

  const _RiskLevelBadge({required this.risk});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: risk.color.withAlpha(51),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: risk.color.withAlpha(127)),
      ),
      child: Text(
        risk.label,
        style: TextStyle(
            fontSize: 11, fontWeight: FontWeight.bold, color: risk.color),
      ),
    );
  }
}

class RiskAssessment {
  final int score;
  final RiskLevel level;
  final Color color;
  final String label;
  final String instruction;
  final double magnitude;
  final double depth;
  final bool hasTsunamiRisk;

  RiskAssessment({
    required this.score,
    required this.level,
    required this.color,
    required this.label,
    required this.instruction,
    required this.magnitude,
    required this.depth,
    required this.hasTsunamiRisk,
  });
}

enum RiskLevel { aman, waspada, kritis }
