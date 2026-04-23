import 'dart:convert';
import 'package:emi_locker/auth/login_model.dart';
import 'package:emi_locker/network/base_api_services.dart';
import 'package:emi_locker/network/network_provider.dart';
import 'package:emi_locker/routes/api_url.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LoginRepository {
  final BaseApiServices apiServices;

  LoginRepository(this.apiServices);

  Future<LoginModel> login(String username, String password) async {
    final response = await apiServices.getPostApiResponse(ApiUrl.login, {
      'username': username,
      'password': password,
    });
    final json = Map<String, dynamic>.from(jsonDecode(jsonEncode(response)));
    return LoginModel.fromJson(json);
  }
}

final loginRepoProvider = Provider<LoginRepository>((ref) {
  return LoginRepository(ref.read(networkApiProvider));
});
