import 'package:sifonet/modules/delivery/core/class/statusrequest.dart';
import 'package:sifonet/modules/delivery/core/constant/routes.dart';
import 'package:sifonet/modules/delivery/core/functions/handingdatacontroller.dart';
import 'package:sifonet/modules/delivery/data/datasource/remote/auth/signup.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

abstract class SignUpController extends GetxController {
  signUp();
  goToSignIn();
}

class SignUpControllerImp extends SignUpController {
  GlobalKey<FormState> formstate = GlobalKey<FormState>();

  late TextEditingController username;
  late TextEditingController email;
  late TextEditingController phone;
  late TextEditingController password;

  StatusRequest? statusRequest;

  SignupData signupData = SignupData(Get.find());

  List data = [];

  @override
  signUp() async {
    if (formstate.currentState!.validate()) {
      statusRequest = StatusRequest.loading;
      update();

      var response = await signupData.postdata(
        username.text,
        password.text,
        email.text,
        phone.text,
      );

      print("================ Controller: $response");

      // ðŸ”¥ Ø¥ØµÙ„Ø§Ø­ Ø§Ù„Ø®Ø· Ø§Ù„Ø£Ø­Ù…Ø± Ø¹Ø¨Ø± Casting
      Map<String, dynamic> responseBody = response as Map<String, dynamic>;

      statusRequest = handlingData(responseBody);

      if (statusRequest == StatusRequest.success) {
        if (responseBody["status"] == "success") {
          Get.offNamed(
            AppRoute.verfiyCodeSignUp,
            arguments: {"email": responseBody["email"]},
          );
        } else {
          Get.defaultDialog(
            title: "warning".tr,
            middleText: "phone_number_or_email_already_exists".tr,
          );
          statusRequest = StatusRequest.failure;
        }
      }

      update();
    }
  }

  @override
  goToSignIn() {
    Get.offNamed(AppRoute.login);
  }

  @override
  void onInit() {
    username = TextEditingController();
    phone = TextEditingController();
    email = TextEditingController();
    password = TextEditingController();
    super.onInit();
  }

  @override
  void dispose() {
    username.dispose();
    email.dispose();
    phone.dispose();
    password.dispose();
    super.dispose();
  }
}
