class LoginModel {
  bool? success;
  String? message;
  LoginData? data;

  LoginModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null
        ? LoginData.fromJson(Map<String, dynamic>.from(json['data']))
        : null;
  }
}

class LoginData {
  String? accessToken;
  String? tokenType;
  String? username;
  String? role;

  LoginData.fromJson(Map<String, dynamic> json) {
    accessToken = json['accessToken'];
    tokenType = json['tokenType'];
    username = json['username'];
    role = json['role'];
  }
}
