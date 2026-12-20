import 'package:sifonet/modules/delivery/core/class/crud.dart';
import 'package:sifonet/modules/delivery/linkapi.dart';

class VerifyCodeSignUpData {
  final Crud crud;
  VerifyCodeSignUpData(this.crud);

  Future<Map<String, dynamic>> postData(String email, String verifyCode) async {
    var response = await crud.postData(AppLink.verifycodessignup, {
      "email": email,
      "code": verifyCode, // Ù…Ø·Ø§Ø¨Ù‚ Ù„Ù„Ù€ PHP
    });

    // Ø§Ø³ØªØ®Ø¯Ø§Ù… fold Ù„Ø¥Ø±Ø¬Ø§Ø¹ response Ø§Ù„Ù†Ù‡Ø§Ø¦ÙŠ Ø¨Ø´ÙƒÙ„ Map<String,dynamic>
    return response.fold((l) => l, (r) => r) as Map<String, dynamic>;
  }
}

