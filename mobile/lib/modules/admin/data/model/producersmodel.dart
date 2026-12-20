class ProducersModel {
  String? producersId;
  String? producersName;
  String? producersNameAr;
  String? producersDescription;
  String? producersDescriptionAr;
  String? producersImage;
  String? producersDatetime;

  ProducersModel({
    this.producersId,
    this.producersName,
    this.producersNameAr,
    this.producersDescription,
    this.producersDescriptionAr,
    this.producersImage,
    this.producersDatetime,
  });

  factory ProducersModel.fromJson(Map<String, dynamic> json) {
    return ProducersModel(
      producersId: json['producers_id']?.toString(),
      producersName: json['producers_name']?.toString(),
      producersNameAr: json['producers_name_ar']?.toString(),
      producersDescription: json['producers_description']?.toString(),
      producersDescriptionAr: json['producers_description_ar']?.toString(),
      producersImage: json['producers_image']?.toString(),
      producersDatetime: json['producers_datetime']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'producers_id': producersId,
      'producers_name': producersName,
      'producers_name_ar': producersNameAr,
      'producers_description': producersDescription,
      'producers_description_ar': producersDescriptionAr,
      'producers_image': producersImage,
      'producers_datetime': producersDatetime,
    };
  }
}
