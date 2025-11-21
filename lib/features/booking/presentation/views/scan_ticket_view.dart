import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:jetlag_widgets/jetlag_widgets.dart';
import 'package:mobile/core/constants/endpoints.dart';
import 'package:mobile/features/authentication/presentation/bloc/authentication/authentication_bloc.dart';
import 'package:mobile/features/authentication/presentation/bloc/authentication/authentication_states.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';

class ScanTicketView extends StatefulWidget {
  const ScanTicketView({super.key});

  @override
  State<ScanTicketView> createState() => _ScanTicketViewState();
}

class _ScanTicketViewState extends State<ScanTicketView> {
  bool _isProcessing = false;

  final MobileScannerController _controller = MobileScannerController(
    facing: CameraFacing.back,
    torchEnabled: false,
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  static const String secret = "KJD92jd92_sj29dj29dj29d"; // STESSO DI WP

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // VERIFY QR SIGNATURE
  // ------------------------------------------------------------
  Map<String, dynamic>? _parseAndVerify(String raw) {
    try {
      if (!raw.startsWith("JT:")) return null;

      final parts = raw.split(":");
      if (parts.length != 6) return null;

      final bookingId = int.parse(parts[1]);
      final eventId = int.parse(parts[2]);
      final seats = int.parse(parts[3]);
      final ts = int.parse(parts[4]);
      final sig = parts[5];

      final rawString = "$bookingId|$eventId|$seats|$ts";

      final expected = Hmac(
        sha256,
        utf8.encode(secret),
      ).convert(utf8.encode(rawString)).toString();

      if (expected != sig) return null;

      return {
        "booking_id": bookingId,
        "event_id": eventId,
        "seats": seats,
        "timestamp": ts,
        "signature": sig,
      };
    } catch (_) {
      return null;
    }
  }

  // ------------------------------------------------------------
  // FULLSCREEN RESULT
  // ------------------------------------------------------------
  Future<void> _showFullScreenResult({
    required bool isValid,
    required bool isUsed,
    required String eventName,
    required String userName,
    required String seats,
    String? details,
  }) async {
    final Color borderColor = isValid
        ? Colors.greenAccent
        : isUsed
        ? Colors.orangeAccent
        : Colors.redAccent;

    final String statusText = isValid
        ? "VALID"
        : isUsed
        ? "USED"
        : "INVALID";

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: borderColor, width: 8),
              boxShadow: [
                BoxShadow(
                  color: borderColor.withValues(alpha: 0.5),
                  spreadRadius: 12,
                  blurRadius: 30,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 60,
                    fontWeight: FontWeight.bold,
                    color: borderColor,
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  eventName.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 32,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "Guest: $userName",
                  style: const TextStyle(fontSize: 22, color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Text(
                  "Seats: $seats",
                  style: const TextStyle(fontSize: 22, color: Colors.white70),
                ),
                if (details != null) ...[
                  const SizedBox(height: 20),
                  Text(
                    details,
                    style: const TextStyle(fontSize: 18, color: Colors.white54),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      "SCAN AGAIN",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ------------------------------------------------------------
  // QR DETECTION
  // ------------------------------------------------------------
  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    _isProcessing = true;

    try {
      final barcode = capture.barcodes.first;
      final String? raw = barcode.rawValue;

      if (raw == null || raw.isEmpty) {
        await _showFullScreenResult(
          isValid: false,
          isUsed: false,
          eventName: "EVENT",
          userName: "Guest",
          seats: "?",
          details: "Invalid QR Code",
        );
        _isProcessing = false;
        return;
      }

      final parsed = _parseAndVerify(raw);

      if (parsed == null) {
        await _showFullScreenResult(
          isValid: false,
          isUsed: false,
          eventName: "EVENT",
          userName: "Guest",
          seats: "?",
          details: "QR signature invalid.",
        );
        _isProcessing = false;
        return;
      }

      await _validateTicket(parsed);
    } catch (_) {
      _isProcessing = false;
    }
  }

  // ------------------------------------------------------------
  // API CALL — validate-ticket
  // ------------------------------------------------------------
  Future<void> _validateTicket(Map<String, dynamic> payload) async {
    final authState = context.read<AuthenticationBloc>().state;

    if (authState is! Authenticated) {
      showSnackBar(
        context,
        "You must be logged in to validate tickets.",
        style: SnackBarStyle.error,
      );
      _isProcessing = false;
      return;
    }

    try {
      final uri = Uri.parse(
        '${jetlagApiUrl}validate-ticket',
      );

      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer ${authState.token}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(payload),
      );

      if (!mounted) return;

      final data = jsonDecode(response.body);

      final status = data['status']?.toString() ?? 'invalid';

      await _showFullScreenResult(
        isValid: status == "valid",
        isUsed: status == "used",
        eventName: data['event_name']?.toString() ?? "Event",
        userName: data['user_name']?.toString() ?? "Guest",
        seats: data['seats']?.toString() ?? "?",
        details: data['message'],
      );
    } catch (e) {
      if (mounted) {
        showSnackBar(context, "Network error: $e", style: SnackBarStyle.error);
      }
    } finally {
      _isProcessing = false;
    }
  }

  // ------------------------------------------------------------
  // UI
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => context.go('/profile'), // ← FIX IDENTICO
        ),
        title: const Text(
          'Scan Event Ticket',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          MobileScanner(controller: _controller, onDetect: _onDetect),
          Align(
            alignment: Alignment.center,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.redAccent, width: 3),
              ),
            ),
          ),
          const Align(
            alignment: Alignment(0, 0.7),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0),
              child: Text(
                'Point the camera to the event ticket QR.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
