// lib/services/api_service.dart
import 'package:dio/dio.dart';
import 'package:emi_locker/emi_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  static const String _baseUrl = 'https://api.yourfinanceserver.com/v1';
  static const _storage = FlutterSecureStorage();

  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-App-Version': '1.0.0',
      },
    ),
  )..interceptors.addAll([
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'auth_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        debugPrint('API Error: ${error.message}');
        handler.next(error);
      },
    ),
    if (kDebugMode) LogInterceptor(responseBody: true),
  ]);

  // ── Auth ──────────────────────────────────────────────────────────────────
  static Future<AuthResult> deviceLogin({
    required String deviceId,
    required String imei,
    required String serialNumber,
  }) async {
    try {
      final response = await _dio.post('/auth/device-login', data: {
        'device_id': deviceId,
        'imei': imei,
        'serial_number': serialNumber,
        'platform': 'android',
      });
      final token = response.data['token'] as String?;
      if (token != null) {
        await _storage.write(key: 'auth_token', value: token);
        await _storage.write(key: 'device_id', value: deviceId);
      }
      return AuthResult(success: true, token: token, deviceInfo: response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      return AuthResult(
        success: false,
        error: (e.response?.data as Map?)?['message'] as String? ?? 'Server se connect nahi ho paya',
      );
    }
  }

  // ── EMI Status ────────────────────────────────────────────────────────────
  static Future<EmiStatusResult> getEmiStatus(String deviceId) async {
    try {
      final response = await _dio.get('/device/$deviceId/emi-status');
      final data = response.data as Map<String, dynamic>;
      return EmiStatusResult(
        success: true,
        emiInfo: EmiInfo.fromJson(data['emi_info'] as Map<String, dynamic>),
        action: data['action'] as String? ?? 'OK',
        message: data['message'] as String? ?? '',
      );
    } on DioException catch (e) {
      return EmiStatusResult(
        success: false,
        error: (e.response?.data as Map?)?['message'] as String? ?? 'Status check fail hua',
      );
    }
  }

  // ── Payment ───────────────────────────────────────────────────────────────
  static Future<PaymentResult> recordPayment({
    required String deviceId,
    required double amount,
    required String transactionId,
    required String paymentMethod,
  }) async {
    try {
      final response = await _dio.post('/device/$deviceId/payment', data: {
        'amount': amount,
        'transaction_id': transactionId,
        'payment_method': paymentMethod,
        'timestamp': DateTime.now().toIso8601String(),
      });
      final data = response.data as Map<String, dynamic>;
      return PaymentResult(
        success: true,
        message: data['message'] as String?,
        shouldUnlock: data['unlock_device'] as bool? ?? false,
        remainingEmis: data['remaining_emis'] as int? ?? 0,
      );
    } on DioException catch (e) {
      return PaymentResult(
        success: false,
        error: (e.response?.data as Map?)?['message'] as String? ?? 'Payment record nahi ho paya',
      );
    }
  }

  // ── FCM Token ─────────────────────────────────────────────────────────────
  static Future<void> updateFcmToken({
    required String deviceId,
    required String fcmToken,
  }) async {
    try {
      await _dio.post('/device/$deviceId/fcm-token', data: {
        'fcm_token': fcmToken,
        'platform': 'android',
      });
    } on DioException catch (e) {
      debugPrint('FCM token update failed: ${e.message}');
    }
  }
}

// ── Result Models ─────────────────────────────────────────────────────────────
class AuthResult {
  final bool success;
  final String? token;
  final Map<String, dynamic>? deviceInfo;
  final String? error;
  const AuthResult({required this.success, this.token, this.deviceInfo, this.error});
}

class EmiStatusResult {
  final bool success;
  final EmiInfo? emiInfo;
  final String action;
  final String message;
  final String? error;
  const EmiStatusResult({
    required this.success,
    this.emiInfo,
    this.action = 'OK',
    this.message = '',
    this.error,
  });
}

class PaymentResult {
  final bool success;
  final String? message;
  final bool shouldUnlock;
  final int remainingEmis;
  final String? error;
  const PaymentResult({
    required this.success,
    this.message,
    this.shouldUnlock = false,
    this.remainingEmis = 0,
    this.error,
  });
}