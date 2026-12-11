import 'dart:math' as math;

import 'package:bustrack/core/map/transit_map_view.dart';
import 'package:bustrack/core/utils/polyline_codec.dart';

/// Output marker position after collision-avoidance separation.
class SeparatedBusMarker {
  const SeparatedBusMarker({
    required this.marker,
    required this.displayPosition,
    required this.anchorPosition,
    required this.wasSeparated,
  });

  final MapBusMarker marker;
  final GeoPoint displayPosition;
  final GeoPoint anchorPosition;
  final bool wasSeparated;
}

/// Separates buses that share the same or very close coordinates (< [thresholdMeters])
/// into a clean radial fan-out so markers and pills never overlap visually.
List<SeparatedBusMarker> separateOverlappingBuses(
  List<MapBusMarker> buses, {
  double zoom = 14.0,
  double thresholdMeters = 45.0,
}) {
  if (buses.isEmpty) return const [];

  final visited = List<bool>.filled(buses.length, false);
  final result = List<SeparatedBusMarker?>.filled(buses.length, null);

  // Scale separation radius inversely with zoom so buses remain distinct at all zoom levels.
  final zoomFactor = math.pow(2.0, (14.5 - zoom).clamp(-2.5, 4.0)).toDouble();
  final offsetDeg = 0.00032 * zoomFactor;

  for (var i = 0; i < buses.length; i++) {
    if (visited[i]) continue;
    visited[i] = true;

    final groupIndices = <int>[i];
    for (var j = i + 1; j < buses.length; j++) {
      if (visited[j]) continue;
      final d = haversineMeters(
        buses[i].position.lat,
        buses[i].position.lng,
        buses[j].position.lat,
        buses[j].position.lng,
      );
      if (d <= thresholdMeters) {
        visited[j] = true;
        groupIndices.add(j);
      }
    }

    if (groupIndices.length == 1) {
      final b = buses[i];
      result[i] = SeparatedBusMarker(
        marker: b,
        displayPosition: b.position,
        anchorPosition: b.position,
        wasSeparated: false,
      );
      continue;
    }

    // Compute group centroid and arrange buses evenly around a ring.
    final avgLat =
        groupIndices.fold<double>(0, (s, idx) => s + buses[idx].position.lat) /
        groupIndices.length;
    final avgLng =
        groupIndices.fold<double>(0, (s, idx) => s + buses[idx].position.lng) /
        groupIndices.length;
    final anchor = GeoPoint(avgLat, avgLng);
    final cosLat = math.cos(avgLat * math.pi / 180.0).clamp(0.2, 1.0);
    final ringRadiusDeg = offsetDeg * (1.0 + (groupIndices.length - 2) * 0.18);

    // Sort deterministically by busId so positions don't jitter across updates.
    groupIndices.sort((a, b) => buses[a].busId.compareTo(buses[b].busId));

    for (var k = 0; k < groupIndices.length; k++) {
      final idx = groupIndices[k];
      final angle = (2 * math.pi * k) / groupIndices.length - math.pi / 2;
      final dLat = ringRadiusDeg * math.sin(angle);
      final dLng = (ringRadiusDeg * math.cos(angle)) / cosLat;

      result[idx] = SeparatedBusMarker(
        marker: buses[idx],
        displayPosition: GeoPoint(avgLat + dLat, avgLng + dLng),
        anchorPosition: anchor,
        wasSeparated: true,
      );
    }
  }

  return result.whereType<SeparatedBusMarker>().toList();
}
