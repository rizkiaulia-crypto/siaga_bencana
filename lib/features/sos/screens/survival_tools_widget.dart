import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SurvivalToolsWidget extends StatefulWidget {
  const SurvivalToolsWidget({super.key});

  @override
  State<SurvivalToolsWidget> createState() => _SurvivalToolsWidgetState();
}

class _SurvivalToolsWidgetState extends State<SurvivalToolsWidget> {
  bool _isStrobeActive = false;
  bool _flashOn = false;
  Timer? _timer;

  void _toggleStrobe() {
    setState(() {
      _isStrobeActive = !_isStrobeActive;
    });

    if (_isStrobeActive) {
      _timer = Timer.periodic(const Duration(milliseconds: 250), (timer) {
        if (!mounted) return;
        setState(() => _flashOn = !_flashOn);
      });
    } else {
      _timer?.cancel();
      setState(() => _flashOn = false);
    }
  }

  Future<void> _sendEmergencySms() async {
    const message =
        'DARURAT! Saya membutuhkan bantuan segera akibat bencana gempa bumi. Tolong hubungi saya atau kirim bantuan ke lokasi saya!';
    final Uri smsUri = Uri(
      scheme: 'sms',
      queryParameters: <String, String>{'body': message},
    );
    if (await canLaunchUrl(smsUri)) {
      await launchUrl(smsUri);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_isStrobeActive)
          Container(
            height: 120,
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: _flashOn ? Colors.white : Colors.red,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                'SINYAL SOS AKTIF',
                style: TextStyle(
                  color: _flashOn ? Colors.red : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _isStrobeActive ? Colors.grey[800] : Colors.amber[800],
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _toggleStrobe,
                icon: Icon(
                    _isStrobeActive
                        ? Icons.flashlight_off
                        : Icons.flashlight_on,
                    color: Colors.white),
                label: Text(
                  _isStrobeActive ? 'Matikan Sinyal' : 'Sinyal Cahaya SOS',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2EAD67),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _sendEmergencySms,
                icon: const Icon(Icons.sms, color: Colors.white),
                label: const Text(
                  'Kirim SMS Darurat',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
