import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/controller/home_controller.dart';
import 'package:sifonet/core/class/statusrequest.dart';
import 'package:sifonet/core/functions/handingdatacontroller.dart';
import 'package:sifonet/core/services/services.dart';
import 'package:sifonet/data/datasource/remote/profile_data.dart';

class ProfileController extends GetxController {
  final MyServices myServices = Get.find();
  final ProfileData profileData = ProfileData(Get.find());

  final GlobalKey<FormState> formState = GlobalKey<FormState>();

  StatusRequest statusRequest = StatusRequest.none;

  late TextEditingController username;
  late TextEditingController email;
  late TextEditingController phone;

  void loadProfile() {
    username = TextEditingController(
      text: myServices.sharedPreferences.getString('username') ?? '',
    );
    email = TextEditingController(
      text: myServices.sharedPreferences.getString('email') ?? '',
    );
    phone = TextEditingController(
      text: myServices.sharedPreferences.getString('phone') ?? '',
    );
  }

  Future<void> saveProfile() async {
    if (!(formState.currentState?.validate() ?? false)) {
      return;
    }

    final String newUsername = username.text.trim();
    final String newEmail = email.text.trim();
    final String newPhone = phone.text.trim();

    statusRequest = StatusRequest.loading;
    update();

    final String userId = myServices.sharedPreferences.getString('id') ?? '';
    final Map<String, dynamic> response = await profileData.updateProfile(
      userId,
      newUsername,
      newEmail,
      newPhone,
    );

    statusRequest = handlingData(response);

    if (statusRequest == StatusRequest.success &&
        response['status'] == 'success') {
      final Map<String, dynamic> data = Map<String, dynamic>.from(
        response['data'] ?? <String, dynamic>{},
      );
      final String savedUsername =
          data['users_name']?.toString() ?? newUsername;
      final String savedEmail = data['users_email']?.toString() ?? newEmail;
      final String savedPhone = data['users_phone']?.toString() ?? newPhone;

      myServices.sharedPreferences.setString('username', savedUsername);
      myServices.sharedPreferences.setString('email', savedEmail);
      myServices.sharedPreferences.setString('phone', savedPhone);
      myServices.sharedPreferences.setString('user_username', savedUsername);
      myServices.sharedPreferences.setString('user_email', savedEmail);
      myServices.sharedPreferences.setString('user_phone', savedPhone);

      if (Get.isRegistered<HomeControllerImp>()) {
        final homeController = Get.find<HomeControllerImp>();
        homeController.username = savedUsername;
        homeController.update();
      }

      Get.back();
      Get.snackbar('success'.tr, 'profile_updated_successfully'.tr);
    } else {
      statusRequest = StatusRequest.failure;
      update();
      Get.defaultDialog(
        title: 'warning'.tr,
        middleText: response['message'] != null
            ? response['message'].toString()
            : 'network_or_server_error'.tr,
      );
    }
  }

  @override
  void onInit() {
    loadProfile();
    super.onInit();
  }

  @override
  void onClose() {
    username.dispose();
    email.dispose();
    phone.dispose();
    super.onClose();
  }
}
