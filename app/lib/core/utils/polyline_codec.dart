import 'dart:math' as math;

import 'package:bustrack/core/map/transit_map_view.dart';

/// Decode a Google/OSRM encoded polyline string into geographic coordinates.
List<GeoPoint> decodePolyline(String encoded) {
  if (encoded.isEmpty) return const [];
  final points = <GeoPoint>[];
  var index = 0;
  var lat = 0;
  var lng = 0;

  while (index < encoded.length) {
    var shift = 0;
    var result = 0;
    int byte;
    do {
      byte = encoded.codeUnitAt(index++) - 63;
      result |= (byte & 0x1f) << shift;
      shift += 5;
    } while (byte >= 0x20 && index < encoded.length);
    final dLat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
    lat += dLat;

    shift = 0;
    result = 0;
    do {
      if (index >= encoded.length) break;
      byte = encoded.codeUnitAt(index++) - 63;
      result |= (byte & 0x1f) << shift;
      shift += 5;
    } while (byte >= 0x20);
    final dLng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
    lng += dLng;

    points.add(GeoPoint(lat / 1e5, lng / 1e5));
  }
  return points;
}

/// Great-circle distance between two coordinates in meters.
double haversineMeters(double lat1, double lng1, double lat2, double lng2) {
  const earthRadius = 6371000.0;
  final phi1 = lat1 * math.pi / 180.0;
  final phi2 = lat2 * math.pi / 180.0;
  final dPhi = (lat2 - lat1) * math.pi / 180.0;
  final dLambda = (lng2 - lng1) * math.pi / 180.0;
  final a =
      math.sin(dPhi / 2) * math.sin(dPhi / 2) +
      math.cos(phi1) *
          math.cos(phi2) *
          math.sin(dLambda / 2) *
          math.sin(dLambda / 2);
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  return earthRadius * c;
}

/// Check whether [current] is within [radiusMeters] of [target].
bool isWithinGeofence(GeoPoint current, GeoPoint target, double radiusMeters) {
  return haversineMeters(current.lat, current.lng, target.lat, target.lng) <=
      radiusMeters;
}

String formatDistance(double meters, {bool useMiles = false}) {
  if (useMiles) {
    final miles = meters / 1609.344;
    if (miles < 0.2) {
      return '${(meters * 3.28084).round()} ft';
    }
    return '${miles.toStringAsFixed(1)} mi';
  }
  if (meters < 1000) {
    return '${meters.round()} m';
  }
  return '${(meters / 1000.0).toStringAsFixed(1)} km';
}
