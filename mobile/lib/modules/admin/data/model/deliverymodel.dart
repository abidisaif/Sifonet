class DeliveryModel {
  String? deliveryId;
  String? deliveryName;
  String? deliveryPassword;
  String? deliveryEmail;
  String? deliveryPhone;
  String? deliveryVerifycode;
  String? deliveryApprove;
  String? deliveryCreate;

  DeliveryModel({
    this.deliveryId,
    this.deliveryName,
    this.deliveryPassword,
    this.deliveryEmail,
    this.deliveryPhone,
    this.deliveryVerifycode,
    this.deliveryApprove,
    this.deliveryCreate,
  });

  factory DeliveryModel.fromJson(Map<String, dynamic> json) {
    return DeliveryModel(
      deliveryId: json['delivery_id'].toString(),
      deliveryName: json['delivery_name'],
      deliveryPassword: json['delivery_password'],
      deliveryEmail: json['delivery_email'],
      deliveryPhone: json['delivery_phone'],
      deliveryVerifycode: json['delivery_verifycode'].toString(),
      deliveryApprove: json['delivery_approve'].toString(),
      deliveryCreate: json['delivery_create'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'delivery_id': deliveryId,
      'delivery_name': deliveryName,
      'delivery_password': deliveryPassword,
      'delivery_email': deliveryEmail,
      'delivery_phone': deliveryPhone,
      'delivery_verifycode': deliveryVerifycode,
      'delivery_approve': deliveryApprove,
      'delivery_create': deliveryCreate,
    };
  }
}
