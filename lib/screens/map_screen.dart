import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/activity.dart';
import '../models/activity_category.dart';
import '../providers/activity_provider.dart';
import 'activity_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _controller = MapController();
  LatLng? _center;
  bool _initialized = false;

  @override
  Widget build(BuildContext context) {
    final activities = context.watch<ActivityProvider>().activities;
    final withLoc = activities.where((a) => a.hasLocation).toList();

    if (_center == null && withLoc.isNotEmpty) {
      _center = LatLng(
        withLoc.first.location!.latitude,
        withLoc.first.location!.longitude,
      );
    }
    _center ??= const LatLng(37.7749, -122.4194);
    _initialized = true;

    return Scaffold(
      appBar: AppBar(title: const Text('Map')),
      body: _initialized
          ? FlutterMap(
              mapController: _controller,
              options: MapOptions(
                center: _center,
                zoom: 4,
                onTap: (_, __) {},
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.geo_todo',
                ),
                MarkerLayer(
                  markers: withLoc
                      .map(
                        (a) => Marker(
                          point: LatLng(
                            a.location!.latitude,
                            a.location!.longitude,
                          ),
                          width: 40,
                          height: 40,
                          child: GestureDetector(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ActivityDetailScreen(id: a.id),
                                ),
                              );
                            },
                            child: Tooltip(
                              message: a.title,
                              child: Icon(
                                a.category.icon,
                                color: a.category.color,
                                size: 36,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}
