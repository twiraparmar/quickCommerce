class UserModel {
  final int? userId;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? phone;
  final String? pincode;
  final bool? gdprConsent;
  final String? consentGivenAt;
  final bool? isMobileVerified;
  final bool? isEmailVerified;
  final String? image;
  final String? status;
  final int? userGroupId;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;

  UserModel({
    this.userId,
    this.firstName,
    this.lastName,
    this.email,
    this.phone,
    this.pincode,
    this.gdprConsent,
    this.consentGivenAt,
    this.isMobileVerified,
    this.isEmailVerified,
    this.image,
    this.status,
    this.userGroupId,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['userId'] as int?,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      pincode: json['pincode'] as String?,
      gdprConsent: json['gdprConsent'] as bool?,
      consentGivenAt: json['consentGivenAt'] as String?,
      isMobileVerified: json['isMobileVerified'] as bool?,
      isEmailVerified: json['isEmailVerified'] as bool?,
      image: json['image'] as String?,
      status: json['status'] as String?,
      userGroupId: json['userGroupId'] as int?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
      deletedAt: json['deletedAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'pincode': pincode,
      'gdprConsent': gdprConsent,
      'consentGivenAt': consentGivenAt,
      'isMobileVerified': isMobileVerified,
      'isEmailVerified': isEmailVerified,
      'image': image,
      'status': status,
      'userGroupId': userGroupId,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'deletedAt': deletedAt,
    };
  }
}
