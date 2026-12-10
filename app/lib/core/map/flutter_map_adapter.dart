import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:bustrack/core/map/transit_map_view.dart';
import 'package:bustrack/core/theme/app_theme.dart';

/// OpenStreetMap (`flutter_map`) implementation of [TransitMapView] with smooth
/// marker interpolation and heading-based rotation.
class FlutterMapAdapter extends StatefulWidget {
  const FlutterMapAdapter({
    super.key,
    required this.center,
    this.zoom = 13.5,
    this.buses = const [],
    this.stops = const [],
    this.polylines = const [],
    this.userLocation,
    this.onMapTap,
    this.mapController,
  });

  final GeoPoint center;
  final double zoom;
  final List<MapBusMarker> buses;
  final List<MapStopMarker> stops;
  final List<MapRoutePolyline> polylines;
  final GeoPoint? userLocation;
  final void Function(GeoPoint point)? onMapTap;
  final MapController? mapController;

  @override
  State<FlutterMapAdapter> createState() => _FlutterMapAdapterState();
}

class _FlutterMapAdapterState extends State<FlutterMapAdapter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;
  Map<String, ({GeoPoint pos, double heading})> _prevPositions = {};

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..value = 1.0;
    _prevPositions = {
      for (final b in widget.buses)
        b.busId: (pos: b.position, heading: b.headingDegrees),
    };
  }

  @override
  void didUpdateWidget(covariant FlutterMapAdapter oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldMap = {for (final b in oldWidget.buses) b.busId: b};
    var changed = false;
    final nextPrev = <String, ({GeoPoint pos, double heading})>{};
    for (final b in widget.buses) {
      final prev = oldMap[b.busId];
      if (prev != null &&
          (prev.position.lat != b.position.lat ||
              prev.position.lng != b.position.lng ||
              prev.headingDegrees != b.headingDegrees)) {
        nextPrev[b.busId] = (pos: prev.position, heading: prev.headingDegrees);
        changed = true;
      } else {
        nextPrev[b.busId] = (pos: b.position, heading: b.headingDegrees);
      }
    }
    _prevPositions = nextPrev;
    if (changed) {
      _animCtrl.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FlutterMap(
      mapController: widget.mapController,
      options: MapOptions(
        initialCenter: LatLng(widget.center.lat, widget.center.lng),
        initialZoom: widget.zoom,
        onTap: widget.onMapTap == null
            ? null
            : (_, latLng) =>
                  widget.onMapTap!(GeoPoint(latLng.latitude, latLng.longitude)),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.bustrack.bustrack',
          tileBuilder: isDark ? _darkModeTileFilter : null,
        ),
        if (widget.polylines.isNotEmpty)
          PolylineLayer(
            polylines: widget.polylines
                .map(
                  (p) => Polyline(
                    points: p.points.map((g) => LatLng(g.lat, g.lng)).toList(),
                    color: p.color,
                    strokeWidth: p.strokeWidth,
                  ),
                )
                .toList(),
          ),
        if (widget.stops.isNotEmpty)
          MarkerLayer(
            markers: widget.stops
                .map(
                  (stop) => Marker(
                    point: LatLng(stop.position.lat, stop.position.lng),
                    width: 150,
                    height: 62,
                    alignment: Alignment.topCenter,
                    child: GestureDetector(
                      onTap: stop.onTap,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: stop.isNextStop
                                  ? colorScheme.primary
                                  : colorScheme.surface.withValues(alpha: 0.94),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: stop.isNextStop
                                    ? colorScheme.primary
                                    : colorScheme.outlineVariant,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              stop.subtitle == null
                                  ? stop.name
                                  : '${stop.name} · ${stop.subtitle}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: stop.isNextStop
                                    ? colorScheme.onPrimary
                                    : colorScheme.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: stop.isNextStop
                                  ? AppColors.busAmber
                                  : (stop.isPassed
                                        ? AppColors.notStarted
                                        : colorScheme.secondary),
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        if (widget.userLocation != null)
          MarkerLayer(
            markers: [
              Marker(
                point: LatLng(
                  widget.userLocation!.lat,
                  widget.userLocation!.lng,
                ),
                width: 22,
                height: 22,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colorScheme.primary.withValues(alpha: 0.25),
                  ),
                  padding: const EdgeInsets.all(4),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colorScheme.primary,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ),
            ],
          ),
        if (widget.buses.isNotEmpty)
          AnimatedBuilder(
            animation: _animCtrl,
            builder: (context, _) {
              final t = Curves.easeOutCubic.transform(_animCtrl.value);
              return MarkerLayer(
                markers: widget.buses.map((bus) {
                  final prev = _prevPositions[bus.busId];
                  final lat = prev == null
                      ? bus.position.lat
                      : prev.pos.lat + (bus.position.lat - prev.pos.lat) * t;
                  final lng = prev == null
                      ? bus.position.lng
                      : prev.pos.lng + (bus.position.lng - prev.pos.lng) * t;
                  final heading = prev == null
                      ? bus.headingDegrees
                      : _lerpAngle(prev.heading, bus.headingDegrees, t);

                  return Marker(
                    point: LatLng(lat, lng),
                    width: 90,
                    height: 72,
                    child: GestureDetector(
                      onTap: bus.onTap,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: bus.isOffline
                                  ? AppColors.offline
                                  : (bus.isDelayed
                                        ? AppColors.delayed
                                        : colorScheme.secondary),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              bus.label,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: bus.isSelected
                                  ? AppColors.busAmber.withValues(alpha: 0.28)
                                  : Colors.transparent,
                            ),
                            alignment: Alignment.center,
                            child: Transform.rotate(
                              angle: heading * math.pi / 180.0,
                              child: Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: bus.isOffline
                                      ? AppColors.offline
                                      : AppColors.busAmber,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 5,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.navigation_rounded,
                                  size: 14,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
      ],
    );
  }

  double _lerpAngle(double a, double b, double t) {
    final diff = ((b - a + 540.0) % 360.0) - 180.0;
    return (a + diff * t + 360.0) % 360.0;
  }

  Widget _darkModeTileFilter(
    BuildContext context,
    Widget tileWidget,
    TileImage tile,
  ) {
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        -0.82, 0, 0, 0, 235, //
        0, -0.82, 0, 0, 235,
        0, 0, -0.78, 0, 245,
        0, 0, 0, 1, 0,
      ]),
      child: tileWidget,
    );
  }
}
