import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:jetlag_widgets/jetlag_widgets.dart';
import 'package:mobile/core/constants/endpoints.dart';
import 'package:mobile/features/authentication/presentation/bloc/authentication/authentication_bloc.dart';
import 'package:mobile/features/authentication/presentation/bloc/authentication/authentication_states.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';

class ScanMembershipView extends StatefulWidget {
  const ScanMembershipView({super.key});

  @override
  State<ScanMembershipView> createState() => _ScanMembershipViewState();
}

class _ScanMembershipViewState extends State<ScanMembershipView> {
  bool _isProcessing = false;

  final MobileScannerController _controller = MobileScannerController(
    facing: CameraFacing.back,
    torchEnabled: false,
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // FULLSCREEN RESULT — AIRPORT STYLE
  // ------------------------------------------------------------
  Future<void> _showFullScreenResult({
    required bool isValid,
    required String title,
    required String name,
    required String membership,
    String? avatar,
    String? details,
  }) async {
    final Color borderColor = isValid ? Colors.greenAccent : Colors.redAccent;
    final String statusText = isValid ? "VALID" : "NOT VALID";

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

                if (avatar != null && avatar.isNotEmpty)
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: NetworkImage(avatar),
                  ),

                const SizedBox(height: 30),

                Text(
                  name.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 32,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 15),

                Text(
                  membership.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24, color: Colors.white70),
                ),

                if (details != null) ...[
                  const SizedBox(height: 30),
                  Text(
                    details,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white54, fontSize: 18),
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
      final String? qrValue = barcode.rawValue;

      if (qrValue == null || qrValue.isEmpty) {
        showSnackBar(context, "Invalid QR Code", style: SnackBarStyle.error);
        _isProcessing = false;
        return;
      }

      await _validateMembership(qrValue);
    } catch (_) {
      _isProcessing = false;
    }
  }

  // ------------------------------------------------------------
  // API CALL — validate-membership
  // ------------------------------------------------------------
  Future<void> _validateMembership(String qr) async {
    final authState = context.read<AuthenticationBloc>().state;
    if (authState is! Authenticated) {
      showSnackBar(
        context,
        "You must be logged in to scan memberships.",
        style: SnackBarStyle.error,
      );
      _isProcessing = false;
      return;
    }

    try {
      final uri = Uri.parse(
        '${jetlagApiUrl}validate-membership',
      );

      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer ${authState.token}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'qr': qr}),
      );

      if (!mounted) return;

      Map<String, dynamic> data = {};
      try {
        data = jsonDecode(response.body);
      } catch (_) {
        showSnackBar(context, "Invalid response", style: SnackBarStyle.error);
        _isProcessing = false;
        return;
      }

      final status = data['status']?.toString() ?? "invalid";
      final isValid = status == "valid";

      await _showFullScreenResult(
        isValid: isValid,
        title: isValid ? "Access Granted" : "Access Denied",
        name: data['name']?.toString() ?? "UNKNOWN",
        membership: data['membership_name']?.toString() ?? "Membership",
        avatar: data['avatar']?.toString(),
        details: data['message']?.toString(),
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
          onPressed: () => context.go('/profile'), // ← FIX
        ),
        title: const Text(
          'Scan Jetlag Card',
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
                'Point the camera to the Jetlag Membership QR.',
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
