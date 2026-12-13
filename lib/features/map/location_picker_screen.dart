import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/app_theme.dart';
import '../../widgets/common.dart';
import 'osm_tiles.dart';

/// E'lon joylashuvini xaritada belgilash. Natija: tanlangan [LatLng].
class LocationPickerScreen extends StatefulWidget {
  final LatLng? initial;

  const LocationPickerScreen({super.key, this.initial});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final mapController = MapController();
  late LatLng? picked = widget.initial;
  bool locating = false;

  @override
  void dispose() {
    mapController.dispose();
    super.dispose();
  }

  Future<void> _locateMe() async {
    setState(() => locating = true);
    final result = await currentLocation();
    if (!mounted) return;
    setState(() => locating = false);
    if (result.position != null) {
      setState(() => picked = result.position);
      mapController.move(result.position!, 16);
    } else if (result.error != null) {
      showMessage(context, result.error!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Joylashuvni belgilang')),
      body: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: widget.initial ?? uzbekistanCenter,
              initialZoom: widget.initial == null ? 5.5 : 15,
              onTap: (_, point) => setState(() => picked = point),
            ),
            children: [
              osmTileLayer(),
              if (picked != null)
                MarkerLayer(markers: [
                  Marker(
                    point: picked!,
                    width: 48,
                    height: 48,
                    alignment: Alignment.topCenter,
                    child: const Icon(Icons.location_pin, color: AppColors.danger, size: 48),
                  ),
                ]),
              const OsmAttribution(),
            ],
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  picked == null
                      ? 'Uy joylashgan nuqtani xaritada bosing.'
                      : 'Tanlandi: ${picked!.latitude.toStringAsFixed(5)}, ${picked!.longitude.toStringAsFixed(5)}',
                ),
              ),
            ),
          ),
          Positioned(
            right: 12,
            bottom: 90,
            child: FloatingActionButton.small(
              heroTag: 'picker-location',
              tooltip: 'Mening joylashuvim',
              onPressed: locating ? null : _locateMe,
              child: locating
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.my_location),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: SizedBox(
          height: 52,
          child: FilledButton.icon(
            onPressed: picked == null ? null : () => Navigator.pop(context, picked),
            icon: const Icon(Icons.check),
            label: const Text('Shu joyni tanlash'),
          ),
        ),
      ),
    );
  }
}
