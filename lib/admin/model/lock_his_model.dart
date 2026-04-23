class LockedUsersModel {
  bool? success;
  String? message;
  List<Data>? data;
  dynamic errors;
  String? timestamp;

  LockedUsersModel({
    this.success,
    this.message,
    this.data,
    this.errors,
    this.timestamp,
  });

  LockedUsersModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(Data.fromJson(Map<String, dynamic>.from(v)));
      });
    }
    errors = json['errors'];
    timestamp = json['timestamp'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['errors'] = errors;
    data['timestamp'] = timestamp;
    return data;
  }
}

class Data {
  int? id;
  String? imei;
  bool? isLocked;
  String? lockAction;
  String? actionBy;
  String? reason;
  String? actionDate;

  Data({
    this.id,
    this.imei,
    this.isLocked,
    this.lockAction,
    this.actionBy,
    this.reason,
    this.actionDate,
  });

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    imei = json['imei'];
    isLocked = json['isLocked'];
    lockAction = json['lockAction'];
    actionBy = json['actionBy'];
    reason = json['reason'];
    actionDate = json['actionDate'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['imei'] = imei;
    data['isLocked'] = isLocked;
    data['lockAction'] = lockAction;
    data['actionBy'] = actionBy;
    data['reason'] = reason;
    data['actionDate'] = actionDate;
    return data;
  }
}
