import 'package:bhumi_manthan/views/customer_app/models/ip_details_model.dart';
import 'package:bhumi_manthan/utils/app_imports.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../views/customer_app/screens/bottom_tab_screens/home_screen/home_screen_controller.dart';
import 'location_helper.dart';

class LocationController {
  static final _api = ApiServices();

  static final currentLocation = Rxn<SavedLocation>(_LocationStorage.get());

  static void getSavedLocation() =>
      currentLocation.value = _LocationStorage.get();

  static Future<void> setLocation(SavedLocation location) async {
    await _LocationStorage.set(location);
    currentLocation.value = _LocationStorage.get();
    debugPrint('location set to: ${currentLocation.value?.toJson()}');
  }

  static Future<bool> _getCityFromIp() async {
    final res = await _api.get('/location/detect');
    if (!res.success) return false;

    final ipd = JsonParser.tryParse(
      res.data['data'],
      (json) => IpDetailsModel.fromJson(json),
    );
    // final ipd = IpDetailsModel.fromJson(res.data);

    if (ipd == null ||
        [ipd.latitude, ipd.longitude, ipd.city].any((r) => r == null)) {
      return false;
    }

    await setLocation(
      SavedLocation(
        lat: ipd.latitude.toString(),
        lng: ipd.longitude.toString(),
        city: ipd.city!,
      ),
    );

    return true;
  }

  static Future<void> init() async {
    final granted = await LocationHelper.isLocationGranted();

    if (granted) {
      _getGpsLocation();
      return;
    }

    final old = currentLocation;
    await _getCityFromIp();
    if (old.value?.city == currentLocation.value?.city) return;

    findController<HomeScreenController>()?.refreshData();
  }

  static Future<void> _getGpsLocation() async {
    final l = await LocationHelper.getCurrentLocation();
    if (l == null) return;

    final city = await LocationHelper.getCityFromLatLng(
      LatLng(l.latitude, l.longitude),
    );

    final old = currentLocation;

    await setLocation(
      SavedLocation(
        lat: l.latitude.toString(),
        lng: l.longitude.toString(),
        city: city,
      ),
    );

    if (old.value?.city == currentLocation.value?.city) return;

    findController<HomeScreenController>()?.refreshData();
  }
}

class _LocationStorage {
  static final _storageKey = 'location_storage';

  static Future<void> set(SavedLocation location) async {
    await SharedPrefs.setString(_storageKey, jsonEncode(location.toJson()));
  }

  static SavedLocation? get() {
    try {
      final str = SharedPrefs.getString(_storageKey);
      if (str == null) return null;

      return JsonParser.tryParse(
        jsonDecode(str),
        (json) => SavedLocation.fromJson(json),
      );
    } catch (e) {
      return null;
    }
  }
}

class SavedLocation {
  final String lat;
  final String lng;
  final String city;

  const SavedLocation({
    required this.lat,
    required this.lng,
    required this.city,
  });

  factory SavedLocation.fromJson(Map<String, dynamic> json) {
    return SavedLocation(
      lat: json['lat'],
      lng: json['lng'],
      city: json['city'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'lat': lat, 'lng': lng, 'city': city};
  }
}
