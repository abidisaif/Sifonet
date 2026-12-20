class CategoriesModel {
  String? categoriesId;
  String? categoriesName;
  String? categoriesNameAr;
  String? categoriesImage;
  String? categoriesDatetime;

  CategoriesModel({
    this.categoriesId,
    this.categoriesName,
    this.categoriesNameAr,
    this.categoriesImage,
    this.categoriesDatetime,
  });

  /// إنشاء الكائن من JSON مع تحويل آمن لأي نوع
  factory CategoriesModel.fromJson(Map<String, dynamic> json) {
    return CategoriesModel(
      categoriesId: json['categories_id']?.toString(),
      categoriesName: json['categories_name']?.toString(),
      categoriesNameAr: json['categories_name_ar']?.toString(),
      categoriesImage: json['categories_image']?.toString(),
      categoriesDatetime: json['categories_datetime']?.toString(),
    );
  }

  /// تحويل الكائن إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'categories_id': categoriesId,
      'categories_name': categoriesName,
      'categories_name_ar': categoriesNameAr,
      'categories_image': categoriesImage,
      'categories_datetime': categoriesDatetime,
    };
  }

  /// إنشاء نسخة محدثة من الكائن مع تعديل الحقول (اختياري)
  CategoriesModel copyWith({
    String? categoriesId,
    String? categoriesName,
    String? categoriesNameAr,
    String? categoriesImage,
    String? categoriesDatetime,
  }) {
    return CategoriesModel(
      categoriesId: categoriesId ?? this.categoriesId,
      categoriesName: categoriesName ?? this.categoriesName,
      categoriesNameAr: categoriesNameAr ?? this.categoriesNameAr,
      categoriesImage: categoriesImage ?? this.categoriesImage,
      categoriesDatetime: categoriesDatetime ?? this.categoriesDatetime,
    );
  }
}
