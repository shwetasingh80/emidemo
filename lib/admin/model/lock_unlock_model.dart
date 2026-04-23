class LockUnlockModel {
  bool? success;
  String? message;
  LockUnlockData? data;
  dynamic errors;

  LockUnlockModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null
        ? LockUnlockData.fromJson(Map<String, dynamic>.from(json['data']))
        : null;
    errors = json['errors'];
  }
}

class LockUnlockData {
  int? id;
  String? imei;
  String? deviceName;
  String? model;
  String? manufacturer;
  String? osVersion;
  bool? isLocked;
  bool? isActive;
  String? deviceStatus;

  LockUnlockData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    imei = json['imei'];
    deviceName = json['deviceName'];
    model = json['model'];
    manufacturer = json['manufacturer'];
    osVersion = json['osVersion'];
    isLocked = json['isLocked'];
    isActive = json['isActive'];
    deviceStatus = json['deviceStatus'];
  }
}
