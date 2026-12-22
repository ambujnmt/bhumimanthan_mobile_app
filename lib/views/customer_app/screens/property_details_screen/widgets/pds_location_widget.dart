import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../utils/app_imports.dart';
import '../property_details_screen_controller.dart';

/// Map of the property and the distance to nearby places. Each part shows only
/// when its data is there; with no location data at all nothing is shown.
class PdsLocationWidget extends StatefulWidget {
  const PdsLocationWidget({super.key, required this.con});
  final PropertyDetailsScreenController con;

  @override
  State<PdsLocationWidget> createState() => _PdsLocationWidgetState();
}

class _PdsLocationWidgetState extends State<PdsLocationWidget> {
  /// The map is added after the page has opened, with a loader until then, so
  /// that opening the page stays smooth.
  bool _showMap = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _showMap = true);
    });
  }

  /// Null when the API has no usable latitude and longitude.
  LatLng? get _position {
    final property = widget.con.data.value;
    final lat = double.tryParse(property?.latitude.trim() ?? '');
    final lng = double.tryParse(property?.longitude.trim() ?? '');
    if (lat == null || lng == null) return null;
    if (lat.abs() > 90 || lng.abs() > 180) return null;
    // 0, 0 is what an unset location often comes as.
    if (lat == 0 && lng == 0) return null;
    return LatLng(lat, lng);
  }

  List<(String, String)> get _distances {
    final property = widget.con.data.value;
    return [
      ('Rapid Metro', property?.rapidMetroDistance),
      ('School', property?.schoolDistance),
      ('Hospital', property?.hospitalDistance),
    ].where((e) => e.$2?.trim().isNotEmpty ?? false).map((e) {
      final value = e.$2!.trim();
      // The API sends "300 m" or "4 km"; a bare number is taken as km.
      return (e.$1, num.tryParse(value) == null ? value : '$value km');
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final position = _position;
    final distances = _distances;
    if (position == null && distances.isEmpty) return const SizedBox.shrink();

    return SectionWidget(
      title: position == null ? 'Nearby' : 'Location & Map',
      padding: EdgeInsets.zero,
      content: Column(
        children: [
          if (position != null) _map(position),
          if (position != null && distances.isNotEmpty) heightSpace15,
          if (distances.isNotEmpty)
            SizedBox(
              width: Get.width,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  spacing: 15,
                  children: [
                    for (final (title, value) in distances)
                      _customColumn(title, value),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Directions from where the user is to the property: Apple Maps on iOS,
  /// Google Maps elsewhere. The Google link opens the app when it is
  /// installed, and the website when it is not.
  Future<void> _openDirections(LatLng position) async {
    final destination = '${position.latitude},${position.longitude}';
    final google = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': destination,
    });
    final urls = [
      if (defaultTargetPlatform == TargetPlatform.iOS)
        Uri.https('maps.apple.com', '/', {'daddr': destination, 'dirflg': 'd'}),
      google,
    ];
    for (final url in urls) {
      try {
        if (await launchUrl(url, mode: LaunchMode.externalApplication)) return;
      } catch (e) {
        debugPrint('Error opening $url: $e');
      }
    }
    AppToast.error('Unable to open maps.');
  }

  Widget _map(LatLng position) {
    return AppContainer(
      height: 190,
      clip: Clip.hardEdge,
      padding: EdgeInsets.zero,
      borderColor: grey[300]!,
      child: Stack(
        children: [
          Positioned.fill(child: _mapView(position)),
          // Directions button, bottom right over the map.
          Positioned(
            right: 10,
            bottom: 10,
            child: AppContainer(
              padding: EdgeInsets.zero,
              child: IconButton(
                tooltip: 'Get Directions',
                onPressed: () => _openDirections(position),
                icon: Icon(
                  Icons.directions,
                  size: 26,
                  color: AppColors.secondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _mapView(LatLng position) {
    return !_showMap
        ? AppLoader.widget(size: 28)
        : IgnorePointer(
            child: GoogleMap(
              // A new map only when the place changes, not on every rebuild.
              key: ValueKey(position),
              initialCameraPosition: CameraPosition(target: position, zoom: 14),
              markers: {
                Marker(
                  markerId: const MarkerId('property'),
                  position: position,
                ),
              },
              // Android: a still picture of the map, made for maps inside
              // a scrolling page. Ignored on iOS.
              liteModeEnabled: true,
              mapToolbarEnabled: false,
              compassEnabled: false,
              rotateGesturesEnabled: false,
              scrollGesturesEnabled: false,
              tiltGesturesEnabled: false,
              zoomControlsEnabled: false,
              zoomGesturesEnabled: false,
              myLocationButtonEnabled: false,
            ),
          );
  }
}

Column _customColumn(String title, String val) {
  return Column(
    children: [
      CustomText.kText(val, size: 16, weight: FontWeight.bold),
      CustomText.kText(title, color: AppColors.subtitle),
    ],
  );
}
