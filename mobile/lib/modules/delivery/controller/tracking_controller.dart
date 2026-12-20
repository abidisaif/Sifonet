import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:convert';
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:sifonet/modules/delivery/core/constant/color.dart';
import 'package:sifonet/modules/delivery/core/class/statusrequest.dart';
import 'package:sifonet/modules/delivery/data/model/ordersmodel.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

class TrackingController extends GetxController {
  StreamSubscription<Position>? positionStream;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
  courierTrackingStream;
  GoogleMapController? gmc;
  List<Marker> markers = [];
  List<Polyline> polylines = [];
  StatusRequest statusRequest = StatusRequest.loading;
  OrdersModel? ordersModel;
  String travelMode = 'driving';
  String trackingMode = 'courier';
  double? routeDistanceMeters;
  double? routeDurationSeconds;
  double? currentSpeedMetersPerSecond;
  BitmapDescriptor courierMarkerIcon = BitmapDescriptor.defaultMarkerWithHue(
    BitmapDescriptor.hueAzure,
  );
  final Map<String, BitmapDescriptor> _courierMarkerIcons =
      <String, BitmapDescriptor>{};
  final BitmapDescriptor destinationMarkerIcon =
      BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);

  bool get isAdminTracking => trackingMode == 'admin';

  CameraPosition? cameraPosition;
  LatLng? currentPosition;

  Future<void> _ensureCourierMarkerIcon([String? mode]) async {
    final String currentMode = mode ?? travelMode;
    if (_courierMarkerIcons.containsKey(currentMode)) {
      courierMarkerIcon = _courierMarkerIcons[currentMode]!;
      return;
    }

    final BitmapDescriptor icon = await _buildCourierMarkerIcon(currentMode);
    _courierMarkerIcons[currentMode] = icon;
    courierMarkerIcon = icon;
  }

  Future<BitmapDescriptor> _buildCourierMarkerIcon(String mode) async {
    const double size = 144;
    final IconData markerIcon = _iconForMode(mode);
    final Color markerColor = _colorForMode(mode);
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final ui.Canvas canvas = ui.Canvas(recorder);
    final ui.Offset center = const ui.Offset(size / 2, size / 2);

    final ui.Paint shadowPaint = ui.Paint()
      ..color = const ui.Color(0x30000000)
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 14);
    canvas.drawCircle(ui.Offset(size / 2, size * 0.72), 24, shadowPaint);

    final ui.Path pinPath = ui.Path()
      ..moveTo(center.dx, size * 0.94)
      ..quadraticBezierTo(size * 0.20, size * 0.72, size * 0.20, size * 0.44)
      ..cubicTo(
        size * 0.20,
        size * 0.22,
        size * 0.36,
        size * 0.08,
        center.dx,
        size * 0.08,
      )
      ..cubicTo(
        size * 0.64,
        size * 0.08,
        size * 0.80,
        size * 0.22,
        size * 0.80,
        size * 0.44,
      )
      ..quadraticBezierTo(size * 0.80, size * 0.72, center.dx, size * 0.94)
      ..close();

    final ui.Paint fillPaint = ui.Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [ui.Color(0xFF00A3FF), ui.Color(0xFF1B5CFF)],
      ).createShader(ui.Rect.fromLTWH(0, 0, size, size));
    canvas.drawPath(pinPath, fillPaint);

    final ui.Paint borderPaint = ui.Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = const ui.Color(0xFFFFFFFF);
    canvas.drawPath(pinPath, borderPaint);

    final ui.Paint innerCirclePaint = ui.Paint()
      ..color = const ui.Color(0xFFFFFFFF);
    canvas.drawCircle(
      const ui.Offset(size / 2, size * 0.42),
      22,
      innerCirclePaint,
    );

    final ui.Paint dotPaint = ui.Paint()..color = const ui.Color(0xFF1B5CFF);
    canvas.drawCircle(const ui.Offset(size / 2, size * 0.42), 10, dotPaint);

    final TextPainter iconPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(markerIcon.codePoint),
        style: TextStyle(
          fontSize: 54,
          fontFamily: markerIcon.fontFamily,
          package: markerIcon.fontPackage,
          color: markerColor,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    iconPainter.paint(
      canvas,
      Offset((size - iconPainter.width) / 2, size * 0.24),
    );

    final ui.Image image = await recorder.endRecording().toImage(
      size.toInt(),
      size.toInt(),
    );
    final ByteData? byteData = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    final Uint8List bytes = byteData!.buffer.asUint8List();

    return BitmapDescriptor.fromBytes(bytes);
  }

  IconData _iconForMode(String mode) {
    switch (mode) {
      case 'walking':
        return Icons.directions_walk;
      case 'cycling':
        return Icons.directions_bike;
      case 'driving':
      default:
        return Icons.directions_car;
    }
  }

  Color _colorForMode(String mode) {
    switch (mode) {
      case 'walking':
        return const Color(0xFF0F7A4B);
      case 'cycling':
        return const Color(0xFFF59E0B);
      case 'driving':
      default:
        return const Color(0xFF1B5CFF);
    }
  }

  Future<void> recenterMap() async {
    final GoogleMapController? mapController = gmc;
    final LatLng? target = currentPosition ?? cameraPosition?.target;
    if (mapController == null || target == null) {
      return;
    }

    await mapController.animateCamera(
      CameraUpdate.newCameraPosition(CameraPosition(target: target, zoom: 16)),
    );
  }

  Future<void> setTravelMode(String mode) async {
    if (travelMode == mode) {
      return;
    }

    travelMode = mode;
    await _ensureCourierMarkerIcon(mode);

    if (currentPosition != null) {
      _updateCurrentMarker(
        currentPosition!.latitude,
        currentPosition!.longitude,
      );
    }

    update();

    if (currentPosition != null) {
      await _updateRouteLine(
        currentPosition!.latitude,
        currentPosition!.longitude,
      );
    }
  }

  Future<void> _updateRouteLine(double lat, double long) async {
    if (ordersModel?.addressLat == null || ordersModel?.addressLong == null) {
      return;
    }

    final LatLng currentPoint = LatLng(lat, long);
    final LatLng destinationPoint = LatLng(
      double.parse(ordersModel!.addressLat!),
      double.parse(ordersModel!.addressLong!),
    );

    final List<LatLng> routePoints = await _fetchRoutePoints(
      currentPoint,
      destinationPoint,
    );

    polylines.removeWhere((element) => element.polylineId.value == "route");
    polylines.add(
      Polyline(
        polylineId: const PolylineId("route"),
        points: routePoints.isEmpty
            ? [currentPoint, destinationPoint]
            : routePoints,
        color: AppColor.secondColor,
        width: 5,
      ),
    );

    update();
  }

  Future<List<LatLng>> _fetchRoutePoints(
    LatLng origin,
    LatLng destination,
  ) async {
    return _fetchOsrmRoutePoints(origin, destination);
  }

  Future<List<LatLng>> _fetchOsrmRoutePoints(
    LatLng origin,
    LatLng destination,
  ) async {
    try {
      final String osrmProfile = _osrmProfileForMode(travelMode);
      final Uri uri = Uri.https(
        'router.project-osrm.org',
        '/route/v1/$osrmProfile/${origin.longitude},${origin.latitude};${destination.longitude},${destination.latitude}',
        <String, String>{
          'overview': 'full',
          'geometries': 'geojson',
          'steps': 'false',
        },
      );

      final http.Response response = await http.get(uri);
      if (response.statusCode != 200) {
        return <LatLng>[];
      }

      final Map<String, dynamic> data =
          jsonDecode(response.body) as Map<String, dynamic>;
      final List<dynamic> routes =
          data['routes'] as List<dynamic>? ?? <dynamic>[];
      if (routes.isEmpty) {
        return <LatLng>[];
      }

      final Map<String, dynamic>? geometry =
          routes.first['geometry'] as Map<String, dynamic>?;
      final List<dynamic> coordinates =
          geometry?['coordinates'] as List<dynamic>? ?? <dynamic>[];
      if (coordinates.isEmpty) {
        return <LatLng>[];
      }

      routeDistanceMeters = (routes.first['distance'] as num?)?.toDouble();
      routeDurationSeconds = (routes.first['duration'] as num?)?.toDouble();

      return coordinates
          .whereType<List<dynamic>>()
          .where((point) => point.length >= 2)
          .map(
            (point) => LatLng(
              (point[1] as num).toDouble(),
              (point[0] as num).toDouble(),
            ),
          )
          .toList();
    } catch (_) {
      return <LatLng>[];
    }
  }

  String _osrmProfileForMode(String mode) {
    switch (mode) {
      case 'walking':
        return 'walking';
      case 'cycling':
        return 'cycling';
      case 'driving':
      default:
        return 'driving';
    }
  }

  String get routeDistanceText {
    if (routeDistanceMeters == null) {
      return '--';
    }

    final double meters = routeDistanceMeters!;
    if (meters < 1000) {
      return '${meters.toStringAsFixed(0)} m';
    }

    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  String get routeDurationText {
    final double? dynamicEtaSeconds = estimatedRemainingSeconds;
    if (dynamicEtaSeconds == null) {
      return '--';
    }

    final int totalMinutes = (dynamicEtaSeconds / 60).round();
    final int hours = totalMinutes ~/ 60;
    final int minutes = totalMinutes % 60;

    if (hours == 0) {
      return '$minutes min';
    }

    return '$hours h $minutes min';
  }

  String get speedText {
    final double? speedKmh = currentSpeedKmh;
    if (speedKmh == null) {
      return '--';
    }

    if (speedKmh < 10) {
      return '${speedKmh.toStringAsFixed(1)} km/h';
    }

    return '${speedKmh.toStringAsFixed(0)} km/h';
  }

  String get estimatedArrivalText {
    final double? etaSeconds = estimatedRemainingSeconds;
    if (etaSeconds == null) {
      return '--';
    }

    final int totalMinutes = (etaSeconds / 60).round();
    final int hours = totalMinutes ~/ 60;
    final int minutes = totalMinutes % 60;

    if (hours == 0) {
      return '$minutes min';
    }

    return '$hours h $minutes min';
  }

  double? get currentSpeedKmh {
    final double? speedMps = currentSpeedMetersPerSecond;
    if (speedMps == null || speedMps <= 0) {
      return null;
    }

    return speedMps * 3.6;
  }

  double? get estimatedRemainingSeconds {
    final double? distanceMeters = routeDistanceMeters;
    final double? speedMps = currentSpeedMetersPerSecond;

    if (distanceMeters == null || distanceMeters <= 0) {
      return routeDurationSeconds;
    }

    if (speedMps == null || speedMps < 0.5) {
      return routeDurationSeconds;
    }

    return distanceMeters / speedMps;
  }

  Future<void> getCurrentLocation() async {
    if (ordersModel == null ||
        ordersModel!.addressLat == null ||
        ordersModel!.addressLong == null) {
      statusRequest = StatusRequest.failure;
      update();
      return;
    }

    cameraPosition = CameraPosition(
      target: LatLng(
        double.parse(ordersModel!.addressLat!),
        double.parse(ordersModel!.addressLong!),
      ),
      zoom: 12.4746,
    );

    markers.add(
      Marker(
        markerId: const MarkerId("dest"),
        position: LatLng(
          double.parse(ordersModel!.addressLat!),
          double.parse(ordersModel!.addressLong!),
        ),
        icon: destinationMarkerIcon,
      ),
    );

    try {
      await _ensureCourierMarkerIcon(travelMode);

      // Ensure location services and permissions before requesting current position
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        statusRequest = StatusRequest.failure;
        update();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        statusRequest = StatusRequest.failure;
        update();
        return;
      }

      final Position initialPosition = await Geolocator.getCurrentPosition();
      currentPosition = LatLng(
        initialPosition.latitude,
        initialPosition.longitude,
      );
      currentSpeedMetersPerSecond = initialPosition.speed;

      _updateCurrentMarker(initialPosition.latitude, initialPosition.longitude);

      await _updateRouteLine(
        initialPosition.latitude,
        initialPosition.longitude,
      );
    } catch (_) {
      statusRequest = StatusRequest.failure;
      update();
      return;
    }

    positionStream = Geolocator.getPositionStream().listen((
      Position? position,
    ) async {
      if (position == null) {
        return;
      }

      currentPosition = LatLng(position.latitude, position.longitude);
      currentSpeedMetersPerSecond = position.speed;
      await _publishCourierLocation(position);
      await _publishCourierLocation(position);

      if (gmc != null) {
        gmc!.animateCamera(
          CameraUpdate.newLatLng(LatLng(position.latitude, position.longitude)),
        );
      }

      _updateCurrentMarker(position.latitude, position.longitude);

      await _updateRouteLine(position.latitude, position.longitude);
      update();
    });

    statusRequest = StatusRequest.success;
    update();
  }

  Future<void> _publishCourierLocation(Position position) async {
    final String? orderId = ordersModel?.ordersId;
    if (orderId == null || orderId.isEmpty) {
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('order_tracking')
          .doc(orderId)
          .set({
            'order_id': orderId,
            'courier_lat': position.latitude,
            'courier_lng': position.longitude,
            'courier_speed': position.speed,
            'travel_mode': travelMode,
            'updated_at': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
    } catch (_) {
      // Best effort only: tracking should still work locally even if sync fails.
    }
  }

  Future<void> _listenCourierLocation() async {
    final String? orderId = ordersModel?.ordersId;
    if (orderId == null || orderId.isEmpty) {
      return;
    }

    courierTrackingStream?.cancel();
    courierTrackingStream = FirebaseFirestore.instance
        .collection('order_tracking')
        .doc(orderId)
        .snapshots()
        .listen((snapshot) async {
          final Map<String, dynamic>? data = snapshot.data();
          if (data == null) {
            return;
          }

          final double? courierLat = (data['courier_lat'] as num?)?.toDouble();
          final double? courierLng = (data['courier_lng'] as num?)?.toDouble();
          if (courierLat == null || courierLng == null) {
            return;
          }

          currentPosition = LatLng(courierLat, courierLng);
          currentSpeedMetersPerSecond = (data['courier_speed'] as num?)
              ?.toDouble();

          final String? publishedMode = data['travel_mode']?.toString();
          if (publishedMode != null && publishedMode.isNotEmpty) {
            travelMode = publishedMode;
            await _ensureCourierMarkerIcon(publishedMode);
          }

          _updateCurrentMarker(courierLat, courierLng);
          await _updateRouteLine(courierLat, courierLng);

          if (gmc != null) {
            await gmc!.animateCamera(
              CameraUpdate.newLatLng(LatLng(courierLat, courierLng)),
            );
          }

          statusRequest = StatusRequest.success;
          update();
        });
  }

  void _updateCurrentMarker(double latitude, double longitude) {
    markers.removeWhere((element) => element.markerId.value == "current");
    markers.add(
      Marker(
        markerId: const MarkerId("current"),
        position: LatLng(latitude, longitude),
        icon: courierMarkerIcon,
        anchor: const ui.Offset(0.5, 0.5),
      ),
    );
  }

  @override
  void onInit() {
    final args = Get.arguments;
    final dynamic rawOrdersModel = args is Map ? args['ordersmodel'] : null;
    final dynamic rawTrackingMode = args is Map ? args['trackingMode'] : null;

    if (rawTrackingMode is String && rawTrackingMode.isNotEmpty) {
      trackingMode = rawTrackingMode;
    }

    if (rawOrdersModel is OrdersModel) {
      ordersModel = rawOrdersModel;
    } else if (rawOrdersModel != null) {
      try {
        final dynamic rawJson = rawOrdersModel.toJson();
        if (rawJson is Map) {
          ordersModel = OrdersModel.fromJson(
            Map<String, dynamic>.from(rawJson),
          );
        }
      } catch (_) {
        ordersModel = null;
      }
    }

    if (trackingMode == 'admin') {
      if (ordersModel == null ||
          ordersModel!.addressLat == null ||
          ordersModel!.addressLong == null) {
        statusRequest = StatusRequest.failure;
        update();
      } else {
        cameraPosition = CameraPosition(
          target: LatLng(
            double.parse(ordersModel!.addressLat!),
            double.parse(ordersModel!.addressLong!),
          ),
          zoom: 12.4746,
        );

        markers.add(
          Marker(
            markerId: const MarkerId("dest"),
            position: LatLng(
              double.parse(ordersModel!.addressLat!),
              double.parse(ordersModel!.addressLong!),
            ),
            icon: destinationMarkerIcon,
          ),
        );

        statusRequest = StatusRequest.success;
        update();
        _listenCourierLocation();
      }
    } else {
      getCurrentLocation();
    }
    super.onInit();
  }

  @override
  void onClose() {
    positionStream?.cancel();
    courierTrackingStream?.cancel();
    super.onClose();
  }
}
