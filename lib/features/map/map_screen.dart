import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../models/property.dart';
import '../../services/api_service.dart';
import '../../services/app_state.dart';
import '../../widgets/common.dart';
import '../properties/property_details_screen.dart';
import 'osm_tiles.dart';

/// Koordinatasi bor faol e'lonlar xaritada marker sifatida.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final mapController = MapController();
  List<Property> items = [];
  bool loading = true;
  String? error;
  Property? selected;
  LatLng? myLocation;
  bool locating = false;
  bool _mapReady = false;

  @override
  void initState() {
    super.initState();
    _load();
    PropertyEvents.instance.addListener(_load);
  }

  @override
  void dispose() {
    PropertyEvents.instance.removeListener(_load);
    mapController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = await ApiService.getMapProperties();
      if (!mounted) return;
      setState(() {
        items = result.where((p) => p.hasLocation).toList();
        if (selected != null && !items.any((p) => p.id == selected!.id)) selected = null;
      });
      _fitToMarkers();
    } on ApiException catch (e) {
      if (mounted) setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _fitToMarkers() {
    if (!_mapReady || items.isEmpty) return;
    final points = items.map((p) => LatLng(p.latitude!, p.longitude!)).toList();
    if (points.length == 1) {
      mapController.move(points.first, 14);
      return;
    }
    mapController.fitCamera(
      CameraFit.coordinates(coordinates: points, padding: const EdgeInsets.all(60), maxZoom: 15),
    );
  }

  Future<void> _locateMe() async {
    setState(() => locating = true);
    final result = await currentLocation();
    if (!mounted) return;
    setState(() {
      locating = false;
      myLocation = result.position ?? myLocation;
    });
    if (result.position != null) {
      mapController.move(result.position!, 14);
    } else if (result.error != null) {
      showMessage(context, result.error!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Xarita'),
        actions: [
          IconButton(tooltip: 'Yangilash', onPressed: loading ? null : _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton: FloatingActionButton.small(
        heroTag: 'my-location',
        tooltip: 'Mening joylashuvim',
        onPressed: locating ? null : _locateMe,
        child: locating
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.my_location),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: uzbekistanCenter,
              initialZoom: 5.5,
              onMapReady: () {
                _mapReady = true;
                _fitToMarkers();
              },
              onTap: (_, _) => setState(() => selected = null),
            ),
            children: [
              osmTileLayer(),
              MarkerLayer(
                markers: [
                  for (final p in items)
                    Marker(
                      point: LatLng(p.latitude!, p.longitude!),
                      width: 46,
                      height: 46,
                      alignment: Alignment.topCenter,
                      child: GestureDetector(
                        onTap: () => setState(() => selected = p),
                        child: Icon(
                          Icons.location_pin,
                          size: 46,
                          color: selected?.id == p.id ? AppColors.danger : AppColors.primary,
                        ),
                      ),
                    ),
                  if (myLocation != null)
                    Marker(
                      point: myLocation!,
                      width: 22,
                      height: 22,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.info,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                      ),
                    ),
                ],
              ),
              const OsmAttribution(),
            ],
          ),
          if (loading) const LinearProgressIndicator(minHeight: 3),
          if (error != null)
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Card(
                child: ListTile(
                  leading: const Icon(Icons.cloud_off_rounded, color: AppColors.danger),
                  title: Text(error!),
                  trailing: TextButton(onPressed: _load, child: const Text('Qayta')),
                ),
              ),
            ),
          if (!loading && error == null && items.isEmpty)
            const Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Card(
                child: ListTile(
                  leading: Icon(Icons.info_outline, color: AppColors.primary),
                  title: Text('Xaritada koʻrsatiladigan eʼlonlar hali yoʻq'),
                  subtitle: Text('Eʼlon joylashda xaritadan joylashuvni belgilang.'),
                ),
              ),
            ),
          if (selected != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: _SelectedCard(property: selected!),
            ),
        ],
      ),
    );
  }
}

class _SelectedCard extends StatelessWidget {
  final Property property;

  const _SelectedCard({required this.property});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openPropertyDetails(context, property),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              NetworkImageBox(
                url: property.imageUrl,
                width: 90,
                height: 76,
                iconSize: 26,
                borderRadius: BorderRadius.circular(12),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(property.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(Formatters.price(property.price, propertyType: property.propertyType),
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(property.locationLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
