import 'dart:convert';
import 'package:emi_locker/admin/model/lock_unlock_model.dart';
import 'package:emi_locker/auth/token_service.dart';
import 'package:emi_locker/network/base_api_services.dart';
import 'package:emi_locker/network/network_provider.dart';
import 'package:emi_locker/routes/api_url.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LockUnlockRepository {
  final BaseApiServices apiServices;
  LockUnlockRepository(this.apiServices);

  Future<LockUnlockModel> lockDevice(String imei, String reason) async {
    final token = await TokenService.getToken();
    final response = await apiServices.getPostApiResponse(
      ApiUrl.lockDevice,
      {'imei': imei, 'reason': reason},
      token: token,
    );
    final json = Map<String, dynamic>.from(jsonDecode(jsonEncode(response)));
    return LockUnlockModel.fromJson(json);
  }

  Future<LockUnlockModel> unlockDevice(String imei, String reason) async {
    final token = await TokenService.getToken();
    final response = await apiServices.getPostApiResponse(
      ApiUrl.unlockDevice,
      {'imei': imei, 'reason': reason},
      token: token,
    );
    final json = Map<String, dynamic>.from(jsonDecode(jsonEncode(response)));
    return LockUnlockModel.fromJson(json);
  }
}

final lockUnlockRepoProvider = Provider<LockUnlockRepository>((ref) {
  return LockUnlockRepository(ref.read(networkApiProvider));
});
