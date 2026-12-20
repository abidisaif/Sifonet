import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:sifonet/core/constant/apptheme.dart';
import 'package:sifonet/core/services/services.dart';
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

  String _normalizeLanguage(String? code) {
    final value = code ?? "fr";
    if (value == "ar" || value == "en" || value == "fr") {
      return value;
    }
    return "fr";
  }

  void _applyLanguage(String code, {bool persist = false}) {
    final normalized = _normalizeLanguage(code);
    language = Locale(normalized);
    appTheme = normalized == "ar" ? themeArabic : themeEnglish;

    if (persist) {
      myServices.sharedPreferences.setString("lang", normalized);
    }

    _notifyFramework(language!);
  }

  void changeLang(String langcode) {
    _applyLanguage(langcode, persist: true);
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
    String? sharedPrefLang = myServices.sharedPreferences.getString("lang");

    if (sharedPrefLang != null) {
      _applyLanguage(sharedPrefLang);
    } else {
      _applyLanguage(Get.deviceLocale?.languageCode ?? "fr");
    }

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
