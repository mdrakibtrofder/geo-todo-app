import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/geo_location.dart';
import '../providers/location_provider.dart';

class LocationPicker extends StatefulWidget {
  const LocationPicker({
    super.key,
    required this.initial,
    required this.onPicked,
  });

  final GeoLocation? initial;
  final ValueChanged<GeoLocation> onPicked;

  @override
  State<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  late LatLng _center;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _center = widget.initial != null
        ? LatLng(widget.initial!.latitude, widget.initial!.longitude)
        : const LatLng(37.7749, -122.4194);
  }

  void _onTap(TapPosition _, LatLng latLng) {
    setState(() => _center = latLng);
    widget.onPicked(GeoLocation(
      latitude: latLng.latitude,
      longitude: latLng.longitude,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 280,
          child: FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              center: _center,
              zoom: 14,
              onTap: _onTap,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.geo_todo',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _center,
                    width: 40,
                    height: 40,
                    builder: (ctx) => const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 40,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                widget.initial?.displayLabel ??
                    'Tap the map to drop a pin',
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton.filledTonal(
              icon: const Icon(Icons.my_location),
              tooltip: 'Use my current location',
              onPressed: () async {
                final provider = context.read<LocationProvider>();
                await provider.refreshCurrentLocation();
                final c = provider.current;
                if (c != null) {
                  setState(() => _center = LatLng(c.latitude, c.longitude));
                  _mapController.move(_center, 14);
                  widget.onPicked(c);
                }
              },
            ),
          ],
        ),
      ],
    );
  }
}
