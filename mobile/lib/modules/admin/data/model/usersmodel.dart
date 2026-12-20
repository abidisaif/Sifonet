class UsersModel {
  String? usersId;
  String? usersName;
  String? usersPassword;
  String? usersEmail;
  String? usersPhone;
  String? usersVerifycode;
  String? usersApprove;
  String? usersCreate;

  UsersModel({
    this.usersId,
    this.usersName,
    this.usersPassword,
    this.usersEmail,
    this.usersPhone,
    this.usersVerifycode,
    this.usersApprove,
    this.usersCreate,
  });

  factory UsersModel.fromJson(Map<String, dynamic> json) {
    return UsersModel(
      usersId: json['users_id'].toString(),
      usersName: json['users_name'],
      usersPassword: json['users_password'],
      usersEmail: json['users_email'],
      usersPhone: json['users_phone'],
      usersVerifycode: json['users_verifycode'].toString(),
      usersApprove: json['users_approve'].toString(),
      usersCreate: json['users_create'],
    );
  }
}
