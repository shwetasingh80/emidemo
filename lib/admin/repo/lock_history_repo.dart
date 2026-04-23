import 'dart:convert';
import 'package:emi_locker/admin/model/lock_his_model.dart';
import 'package:emi_locker/auth/token_service.dart';
import 'package:emi_locker/network/base_api_services.dart';
import 'package:emi_locker/network/network_provider.dart';
import 'package:emi_locker/routes/api_url.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LockedHisRepository {
  final BaseApiServices apiServices;
  LockedHisRepository(this.apiServices);

  Future<LockedUsersModel> getLockedUsersApi() async {
    final token = await TokenService.getToken();
    final response = await apiServices.getGetApiResponse(
      '${ApiUrl.lockHistoryPage}&pageSize=10',
      token: token,
    );
    final json = Map<String, dynamic>.from(jsonDecode(jsonEncode(response)));
    return LockedUsersModel.fromJson(json);
  }
}

final lockedHisRepoProvider = Provider<LockedHisRepository>((ref) {
  return LockedHisRepository(ref.read(networkApiProvider));
});
