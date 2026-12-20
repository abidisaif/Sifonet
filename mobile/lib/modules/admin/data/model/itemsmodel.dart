class ItemsModel {
  String? itemsId;
  String? itemsName;
  String? itemsNameAr; // ✅ جديد
  String? itemsDesc;
  String? itemsDescAr; // ✅ جديد
  String? itemsImage;
  double? itemsPrice;
  int? itemsDiscount;
  String? itemsDate;
  String? itemsCount;
  String? itemsActive;

  String? categoriesId;
  String? categoriesName;
  String? categoriesNameAr;

  ItemsModel({
    this.itemsId,
    this.itemsName,
    this.itemsNameAr,
    this.itemsDesc,
    this.itemsDescAr,
    this.itemsImage,
    this.itemsPrice,
    this.itemsDiscount,
    this.itemsDate,
    this.itemsCount,
    this.itemsActive,
    this.categoriesId,
    this.categoriesName,
    this.categoriesNameAr,
  });

  double get itemsPriceDiscount {
    final price = itemsPrice ?? 0;
    final discount = itemsDiscount ?? 0;
    return price - (price * discount / 100);
  }

  factory ItemsModel.fromJson(Map<String, dynamic> json) {
    return ItemsModel(
      itemsId: json['items_id']?.toString(),
      itemsName: json['items_name']?.toString(),
      itemsNameAr: json['items_name_ar']?.toString(), // ✅
      itemsDesc: json['items_desc']?.toString(),
      itemsDescAr: json['items_desc_ar']?.toString(), // ✅
      itemsImage: json['items_image']?.toString(),
      itemsPrice: double.tryParse(json['items_price']?.toString() ?? '0'),
      itemsDiscount: int.tryParse(json['items_discount']?.toString() ?? '0'),
      itemsDate: json['items_date']?.toString(),
      itemsCount: json['items_count']?.toString(),
      itemsActive: json['items_active']?.toString(),

      categoriesId: json['categories_id']?.toString(),
      categoriesName: json['categories_name']?.toString(),
      categoriesNameAr: json['categories_name_ar']?.toString(),
    );
  }
}
