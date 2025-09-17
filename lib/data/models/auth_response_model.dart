import 'package:blinkit_clone/data/models/user_model.dart';

class AuthResponseModel {
  final bool? success;
  final String? message;
  final AuthData? data;

  AuthResponseModel({
    this.success,
    this.message,
    this.data,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null
          ? AuthData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "success": success,
      "message": message,
      "data": data?.toJson(),
    };
  }
}

class AuthData {
  final String? type;
  final String? accessToken;
  final String? refreshToken;
  final UserModel? user;

  AuthData({
    this.type,
    this.accessToken,
    this.refreshToken,
    this.user,
  });

  factory AuthData.fromJson(Map<String, dynamic> json) {
    return AuthData(
      type: json['type'] as String?,
      accessToken: json['accessToken'] as String?,
      refreshToken: json['refreshToken'] as String?,
      user: json['user'] != null
          ? UserModel.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "type": type,
      "accessToken": accessToken,
      "refreshToken": refreshToken,
      "user": user?.toJson(),
    };
  }
}


