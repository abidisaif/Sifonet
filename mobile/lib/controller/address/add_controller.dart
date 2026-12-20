import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sifonet/core/class/statusrequest.dart';
import 'package:sifonet/core/constant/routes.dart';

class AddAddressController extends GetxController {
  StatusRequest statusRequest = StatusRequest.none;
  Completer<GoogleMapController>? completercontroller;

  List<Marker> markers = [];
  double? lat;
  double? long;

  addMarkers(LatLng latLng) {
    markers.clear();
    markers.add(Marker(markerId: MarkerId("1"), position: latLng));

    lat = latLng.latitude;
    long = latLng.longitude;
    update();
  }

  goToPageAddDetailsAddress() {
    Get.toNamed(
      AppRoute.addressadddetails,
      arguments: {"lat": lat.toString(), "long": long.toString()},
    );
  }

  Position? postion;
  CameraPosition? kGooglePlex;

  void _applyPosition(Position position) {
    postion = position;
    kGooglePlex = CameraPosition(
      target: LatLng(position.latitude, position.longitude),
      zoom: 14.4746,
    );
    addMarkers(LatLng(position.latitude, position.longitude));
    statusRequest = StatusRequest.none;
    update();
  }

  Future<bool> getCurrentLocation() async {
    statusRequest = StatusRequest.loading;
    update();

    try {
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        statusRequest = StatusRequest.failure;
        update();
        return false;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        statusRequest = StatusRequest.failure;
        update();
        return false;
      }

      postion = await Geolocator.getCurrentPosition().timeout(
        const Duration(seconds: 12),
      );

      _applyPosition(postion!);
      return true;
    } catch (_) {
      statusRequest = StatusRequest.failure;
      update();
      return false;
    }
  }

  Future<void> initCurrentLocationSafely() async {
    if (kGooglePlex != null) return;

    try {
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // location service disabled; don't try to get position
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        // permission not granted; do not attempt to get position
        return;
      }

      final bool currentPositionLoaded = await getCurrentLocation();
      if (currentPositionLoaded) {
        return;
      }

      final Position? lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        _applyPosition(lastKnown);
      }
    } catch (e) {
      // permission denied or other error; fail silently
      statusRequest = StatusRequest.failure;
      update();
      return;
    }
  }

  @override
  void onInit() {
    completercontroller = Completer<GoogleMapController>();
    initCurrentLocationSafely();
    super.onInit();
  }
}
