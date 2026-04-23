import 'package:flutter_riverpod/flutter_riverpod.dart';

class ApiUrl {
  static const baseUrl = 'http://smartdevice.roundpay.net/api/';
  static const lockHistoryPage = '${baseUrl}Lock/history?page=1';
  static const login = '${baseUrl}Auth/login';
  static const lockDevice = '${baseUrl}Lock/lock';
  static const unlockDevice = '${baseUrl}Lock/unlock';
}

final apiUrlProvider = Provider<ApiUrl>((ref) => ApiUrl());
