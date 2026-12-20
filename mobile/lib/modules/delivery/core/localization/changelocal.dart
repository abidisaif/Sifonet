import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:sifonet/modules/delivery/core/constant/apptheme.dart';
import 'package:sifonet/modules/delivery/core/services/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';

class LocaleController extends GetxController with WidgetsBindingObserver {
  Locale? language;
  MyServices myServices = Get.find();
  ThemeData appTheme = themeEnglish;

  void _notifyFramework(Locale locale) {
    final phase = SchedulerBinding.instance.schedulerPhase;
    final isBuilding =
        phase == SchedulerPhase.persistentCallbacks ||
        phase == SchedulerPhase.midFrameMicrotasks;

    if (isBuilding) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.changeTheme(appTheme);
        Get.updateLocale(locale);
      });
      return;
    }

    Get.changeTheme(appTheme);
    Get.updateLocale(locale);
  }

  String _normalizeLanguage(String langcode) {
    if (langcode == "ar" || langcode == "en" || langcode == "fr") {
      return langcode;
    }
    return "fr";
  }

  void _applyLanguage(String langcode) {
    final String normalizedLang = _normalizeLanguage(langcode);
    language = Locale(normalizedLang);
    appTheme = normalizedLang == "ar" ? themeArabic : themeEnglish;
    _notifyFramework(language!);
  }

  void changeLang(String langcode) {
    _applyLanguage(langcode);
    myServices.sharedPreferences.setString(
      "lang",
      _normalizeLanguage(langcode),
    );
  }

  void followDeviceLanguage() {
    final String deviceLang = _normalizeLanguage(
      Get.deviceLocale?.languageCode ?? "fr",
    );
    _applyLanguage(deviceLang);
  }

  requestPerLocation() async {
    bool serviceEnabled;
    LocationPermission permission;
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Get.snackbar("warning".tr, "location_service_warning".tr);
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Get.snackbar("warning".tr, "location_permission_warning".tr);
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever, handle appropriately.
      await Geolocator.openAppSettings();
      return Get.snackbar(
        "warning".tr,
        "location_permission_denied_warning".tr,
      );
    }
  }

  @override
  void onInit() {
    WidgetsBinding.instance.addObserver(this);
    final String? sharedLang = myServices.sharedPreferences.getString("lang");
    _applyLanguage(sharedLang ?? (Get.deviceLocale?.languageCode ?? "fr"));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(requestPerLocation());
    });

    super.onInit();
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    final String code = locales != null && locales.isNotEmpty
        ? locales.first.languageCode
        : (Get.deviceLocale?.languageCode ?? "en");
    _applyLanguage(code);
    super.didChangeLocales(locales);
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }
}
