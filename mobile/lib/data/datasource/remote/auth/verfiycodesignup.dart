import 'package:sifonet/core/class/crud.dart';
import 'package:sifonet/linkapi.dart';

class VerifyCodeSignUpData {
  final Crud crud;
  VerifyCodeSignUpData(this.crud);

  Future<Map<String, dynamic>> postData(String email, String verifyCode) async {
    var response = await crud.postData(AppLink.verifycodessignup, {
      "email": email,
      "code": verifyCode, // مطابق للـ PHP
    });

    // استخدام fold لإرجاع response النهائي بشكل Map<String,dynamic>
    return response.fold((l) => l, (r) => r) as Map<String, dynamic>;
  }
}
