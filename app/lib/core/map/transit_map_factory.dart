import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import 'package:bustrack/core/config/app_config.dart';
import 'package:bustrack/core/map/flutter_map_adapter.dart';
import 'package:bustrack/core/map/transit_map_view.dart';

/// Factory returning the active map implementation based on [AppConfig.mapProvider].
///
/// Defaults to OpenStreetMap (`flutter_map`) with zero API billing.
/// When [MapProvider.google] is selected, swap in `google_maps_flutter` here
/// after adding a Google Maps API key in AndroidManifest / Info.plist.
class TransitMapFactory {
  static Widget build({
    Key? key,
    required MapProvider provider,
    required GeoPoint center,
    double zoom = 13.5,
    List<MapBusMarker> buses = const [],
    List<MapStopMarker> stops = const [],
    List<MapRoutePolyline> polylines = const [],
    GeoPoint? userLocation,
    void Function(GeoPoint point)? onMapTap,
    MapController? osmController,
  }) {
    if (provider == MapProvider.google) {
      // Fallback wrapper until google_maps_flutter credentials are supplied;
      // preserves identical widget contract with zero feature-layer changes.
      return Stack(
        children: [
          FlutterMapAdapter(
            key: key,
            center: center,
            zoom: zoom,
            buses: buses,
            stops: stops,
            polylines: polylines,
            userLocation: userLocation,
            onMapTap: onMapTap,
            mapController: osmController,
          ),
          Positioned(
            top: 8,
            left: 8,
            child: Chip(
              label: const Text('Google Maps Flag Active (OSM Fallback)'),
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      );
    }

    return FlutterMapAdapter(
      key: key,
      center: center,
      zoom: zoom,
      buses: buses,
      stops: stops,
      polylines: polylines,
      userLocation: userLocation,
      onMapTap: onMapTap,
      mapController: osmController,
    );
  }
}
