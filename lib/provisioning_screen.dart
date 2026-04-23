// lib/provisioning_screen.dart
// Shop wala ye screen use karega - naye phone pe QR scan karwayega
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';

class ProvisioningScreen extends StatefulWidget {
  const ProvisioningScreen({super.key});

  @override
  State<ProvisioningScreen> createState() => _ProvisioningScreenState();
}

class _ProvisioningScreenState extends State<ProvisioningScreen> {
  final _deviceIdCtrl = TextEditingController();
  final _customerCtrl = TextEditingController();
  String? _qrData;

  // Android Enterprise QR provisioning format
  // Ref: https://developers.google.com/android/management/provision-device
  String _buildQrPayload(String deviceId, String customerName) {
    final payload = {
      "android.app.extra.PROVISIONING_DEVICE_ADMIN_COMPONENT_NAME":
          "com.emi_locker.emi_locker/.EmiDeviceAdminReceiver",
      "android.app.extra.PROVISIONING_DEVICE_ADMIN_PACKAGE_NAME":
          "com.emi_locker.emi_locker",
      "android.app.extra.PROVISIONING_SKIP_ENCRYPTION": false,
      "android.app.extra.PROVISIONING_WIFI_SSID": "",
      "android.app.extra.PROVISIONING_ADMIN_EXTRAS_BUNDLE": {
        "device_id": deviceId,
        "customer_name": customerName,
        "enrolled_at": DateTime.now().toIso8601String(),
      },
    };
    return jsonEncode(payload);
  }

  @override
  void dispose() {
    _deviceIdCtrl.dispose();
    _customerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A22),
        title: Text(
          'Device Provisioning',
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 15),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E3A5F),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFF3B82F6).withOpacity(0.4),
                ),
              ),
              child: Row(
                crossAxisAlignment: .start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: Color(0xFF60A5FA),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "On a new phone: In the setup wizard, type ‘afw#setup’ in the email field, then scan this QR code.",
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF93C5FD),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Device ID field
            Text(
              'Device ID',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 11,
                color: const Color(0xFF9CA3AF),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _deviceIdCtrl,
              style: GoogleFonts.jetBrainsMono(
                color: Colors.white,
                fontSize: 13,
              ),
              decoration: _inputDecoration('DEV_2041'),
            ),
            const SizedBox(height: 16),

            // Customer name field
            Text(
              'Customer Name',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 11,
                color: const Color(0xFF9CA3AF),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _customerCtrl,
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
              decoration: _inputDecoration('Ramesh Sharma'),
            ),
            const SizedBox(height: 24),

            // Generate button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  if (_deviceIdCtrl.text.isEmpty ||
                      _customerCtrl.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Device ID aur Customer Name bharo'),
                      ),
                    );
                    return;
                  }
                  setState(() {
                    _qrData = _buildQrPayload(
                      _deviceIdCtrl.text.trim(),
                      _customerCtrl.text.trim(),
                    );
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'QR Code Generate Karo',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            // QR Code display
            if (_qrData != null) ...[
              const SizedBox(height: 32),
              Center(
                child: Column(
                  children: [
                    Text(
                      'Ye QR naye phone pe scan karo',
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF9CA3AF),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: QrImageView(
                        data: _qrData!,
                        version: QrVersions.auto,
                        size: 220,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Device: ${_deviceIdCtrl.text}  ·  ${_customerCtrl.text}',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 10,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Copy raw data button
                    TextButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: _qrData!));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('QR data copied!')),
                        );
                      },
                      icon: const Icon(
                        Icons.copy,
                        size: 14,
                        color: Color(0xFF6B7280),
                      ),
                      label: Text(
                        'Raw data copy karo',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 11,
                          color: const Color(0xFF6B7280),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // ADB fallback instructions
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A22),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF374151)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ADB se bhi kar sakte ho (testing ke liye):',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: const Color(0xFF9CA3AF),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _codeBlock(
                      '# Step 1: Phone factory reset karo\n# Step 2: Google account setup SKIP karo\n# Step 3: USB connect karo\nadb shell dpm set-device-owner \\\n  com.emi_locker.emi_locker/.EmiDeviceAdminReceiver',
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: GoogleFonts.jetBrainsMono(
      color: const Color(0xFF4B5563),
      fontSize: 12,
    ),
    filled: true,
    fillColor: const Color(0xFF1A1A22),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFF374151)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFF374151)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFFEF4444)),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  );

  Widget _codeBlock(String code) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: const Color(0xFF111118),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      code,
      style: GoogleFonts.jetBrainsMono(
        fontSize: 10,
        color: const Color(0xFF10B981),
        height: 1.6,
      ),
    ),
  );
}
