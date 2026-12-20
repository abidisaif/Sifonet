import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:sifonet/modules/admin/core/constant/apptheme.dart';
import 'package:sifonet/modules/admin/core/services/services.dart';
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

  String _normalizeLanguageCode(String? code) {
    final value = code ?? 'fr';
    if (value == 'ar' || value == 'en' || value == 'fr') {
      return value;
    }
    return 'fr';
  }

  void _applyLanguage(String langcode, {bool persist = false}) {
    final locale = Locale(_normalizeLanguageCode(langcode));
    language = locale;
    appTheme = locale.languageCode == 'ar' ? themeArabic : themeEnglish;

    if (persist) {
      myServices.sharedPreferences.setString('lang', locale.languageCode);
    }

    _notifyFramework(locale);
  }

  void changeLang(String langcode) {
    _applyLanguage(langcode, persist: true);
  }

  void _syncWithDeviceLocale([List<Locale>? locales]) {
    final deviceCode = _normalizeLanguageCode(
      locales != null && locales.isNotEmpty
          ? locales.first.languageCode
          : Get.deviceLocale?.languageCode,
    );
    _applyLanguage(deviceCode);
  }

  requestPerLocation() async {
    bool serviceEnabled;
    LocationPermission permission;
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Get.snackbar("63".tr, "location_service_warning".tr);
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Get.snackbar("63".tr, "location_permission_warning".tr);
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever, handle appropriately.
      await Geolocator.openAppSettings();
      return Get.snackbar("63".tr, "location_permission_denied_warning".tr);
    }
  }

  @override
  void onInit() {
    WidgetsBinding.instance.addObserver(this);
    _syncWithDeviceLocale();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(requestPerLocation());
    });

    super.onInit();
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    _syncWithDeviceLocale(locales);
    super.didChangeLocales(locales);
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }
}
