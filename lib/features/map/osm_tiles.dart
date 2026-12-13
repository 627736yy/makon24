import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// OpenStreetMap plitkalari — API kaliti talab qilinmaydi.
/// OSM foydalanish qoidasiga ko'ra ilova identifikatori (User-Agent) yuboriladi.
TileLayer osmTileLayer() => TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      userAgentPackageName: 'uz.uytop.uytop',
      maxNativeZoom: 19,
    );

/// O'zbekiston markazi (koordinata bo'lmaganda boshlang'ich ko'rinish).
const LatLng uzbekistanCenter = LatLng(41.3, 64.6);

class OsmAttribution extends StatelessWidget {
  const OsmAttribution({super.key});

  @override
  Widget build(BuildContext context) {
    return SimpleAttributionLayer.singleLink(text: '© OpenStreetMap hissadorlari');
  }
}

/// Joriy joylashuvni olish. Ruxsat rad etilsa yoki xizmat o'chiq bo'lsa — xabar qaytaradi,
/// ilova ishlashda davom etadi.
Future<({LatLng? position, String? error})> currentLocation() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return (position: null, error: 'Qurilmada joylashuv xizmati oʻchirilgan.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      return (
        position: null,
        error: 'Joylashuvga ruxsat berilmadi. Xarita ishlashda davom etadi.',
      );
    }
    final p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return (position: LatLng(p.latitude, p.longitude), error: null);
  } catch (_) {
    return (position: null, error: 'Joylashuvni aniqlab boʻlmadi.');
  }
}
