import 'package:flutter/material.dart';

/// Platform-agnostic geographic coordinate.
class GeoPoint {
  const GeoPoint(this.lat, this.lng);

  final double lat;
  final double lng;
}

/// Bus marker data rendered by [TransitMapView].
class MapBusMarker {
  const MapBusMarker({
    required this.busId,
    required this.label,
    required this.position,
    this.headingDegrees = 0,
    this.isSelected = false,
    this.isDelayed = false,
    this.isOffline = false,
    this.onTap,
  });

  final String busId;
  final String label;
  final GeoPoint position;
  final double headingDegrees;
  final bool isSelected;
  final bool isDelayed;
  final bool isOffline;
  final VoidCallback? onTap;
}

/// Stop marker data rendered by [TransitMapView].
class MapStopMarker {
  const MapStopMarker({
    required this.stopId,
    required this.name,
    required this.position,
    this.subtitle,
    this.isNextStop = false,
    this.isPassed = false,
    this.onTap,
  });

  final String stopId;
  final String name;
  final GeoPoint position;
  final String? subtitle;
  final bool isNextStop;
  final bool isPassed;
  final VoidCallback? onTap;
}

/// Route polyline overlay rendered by [TransitMapView].
class MapRoutePolyline {
  const MapRoutePolyline({
    required this.routeId,
    required this.points,
    required this.color,
    this.strokeWidth = 5.0,
  });

  final String routeId;
  final List<GeoPoint> points;
  final Color color;
  final double strokeWidth;
}

/// Abstract map widget contract allowing OSM (`flutter_map`) and Google Maps
/// to be swapped via `AppConfig.mapProvider`.
abstract class TransitMapView extends StatelessWidget {
  const TransitMapView({
    super.key,
    required this.center,
    this.zoom = 13.5,
    this.buses = const [],
    this.stops = const [],
    this.polylines = const [],
    this.userLocation,
    this.onMapTap,
  });

  final GeoPoint center;
  final double zoom;
  final List<MapBusMarker> buses;
  final List<MapStopMarker> stops;
  final List<MapRoutePolyline> polylines;
  final GeoPoint? userLocation;
  final void Function(GeoPoint point)? onMapTap;
}
