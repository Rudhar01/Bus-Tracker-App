import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:bustrack/core/map/transit_map_view.dart';
import 'package:bustrack/core/theme/app_theme.dart';
import 'package:bustrack/core/utils/marker_layout.dart';
import 'package:bustrack/core/widgets/bus_3d_marker.dart';

/// OpenStreetMap (`flutter_map`) implementation of [TransitMapView] featuring:
/// - Smooth position & heading interpolation
/// - Detailed 3D bus model markers
/// - Automatic collision separation for overlapping buses at the same stop
/// - Full pinch/scroll zoom + floating zoom & recenter controls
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
    this.showZoomControls = true,
  });

  final GeoPoint center;
  final double zoom;
  final List<MapBusMarker> buses;
  final List<MapStopMarker> stops;
  final List<MapRoutePolyline> polylines;
  final GeoPoint? userLocation;
  final void Function(GeoPoint point)? onMapTap;
  final MapController? mapController;
  final bool showZoomControls;

  @override
  State<FlutterMapAdapter> createState() => _FlutterMapAdapterState();
}

class _FlutterMapAdapterState extends State<FlutterMapAdapter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;
  late final MapController _internalController;
  Map<String, ({GeoPoint pos, double heading})> _prevPositions = {};
  double _currentZoom = 13.5;

  MapController get _controller => widget.mapController ?? _internalController;

  @override
  void initState() {
    super.initState();
    _currentZoom = widget.zoom;
    _internalController = MapController();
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
    _internalController.dispose();
    super.dispose();
  }

  void _zoomBy(double delta) {
    try {
      final cam = _controller.camera;
      final nextZoom = (cam.zoom + delta).clamp(3.0, 19.0);
      _controller.move(cam.center, nextZoom);
    } catch (_) {}
  }

  void _recenter() {
    try {
      _controller.move(
        LatLng(widget.center.lat, widget.center.lng),
        _currentZoom.clamp(13.0, 17.0),
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final separatedBuses = separateOverlappingBuses(
      widget.buses,
      zoom: _currentZoom,
    );

    return Stack(
      children: [
        FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter: LatLng(widget.center.lat, widget.center.lng),
            initialZoom: widget.zoom,
            minZoom: 3.0,
            maxZoom: 19.0,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all,
              scrollWheelVelocity: 0.008,
            ),
            onPositionChanged: (camera, _) {
              if ((camera.zoom - _currentZoom).abs() >= 0.35) {
                setState(() => _currentZoom = camera.zoom);
              }
            },
            onTap: widget.onMapTap == null
                ? null
                : (_, latLng) => widget.onMapTap!(
                    GeoPoint(latLng.latitude, latLng.longitude),
                  ),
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
                        points: p.points
                            .map((g) => LatLng(g.lat, g.lng))
                            .toList(),
                        color: p.color,
                        strokeWidth: p.strokeWidth,
                      ),
                    )
                    .toList(),
              ),
            // Draw tether lines when multiple buses share the same stop/terminal.
            if (separatedBuses.any((s) => s.wasSeparated))
              PolylineLayer(
                polylines: separatedBuses
                    .where((s) => s.wasSeparated)
                    .map(
                      (s) => Polyline(
                        points: [
                          LatLng(s.anchorPosition.lat, s.anchorPosition.lng),
                          LatLng(s.displayPosition.lat, s.displayPosition.lng),
                        ],
                        color: colorScheme.primary.withValues(alpha: 0.45),
                        strokeWidth: 2.0,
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
                        width: 156,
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
                                      : colorScheme.surface.withValues(
                                          alpha: 0.95,
                                        ),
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
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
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
                    width: 24,
                    height: 24,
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
            if (separatedBuses.isNotEmpty)
              AnimatedBuilder(
                animation: _animCtrl,
                builder: (context, _) {
                  final t = Curves.easeOutCubic.transform(_animCtrl.value);
                  return MarkerLayer(
                    markers: separatedBuses.map((sep) {
                      final bus = sep.marker;
                      final prev = _prevPositions[bus.busId];

                      // Only interpolate when not radially separated, or blend smoothly
                      // to the separated displayPosition so buses never collide mid-flight.
                      final targetLat = sep.displayPosition.lat;
                      final targetLng = sep.displayPosition.lng;
                      final lat = prev == null || sep.wasSeparated
                          ? targetLat
                          : prev.pos.lat + (targetLat - prev.pos.lat) * t;
                      final lng = prev == null || sep.wasSeparated
                          ? targetLng
                          : prev.pos.lng + (targetLng - prev.pos.lng) * t;
                      final heading = prev == null
                          ? bus.headingDegrees
                          : _lerpAngle(prev.heading, bus.headingDegrees, t);

                      final bodyColor = bus.isOffline
                          ? AppColors.offline
                          : (bus.isDelayed
                                ? AppColors.delayed
                                : AppColors.busAmber);
                      final badgeColor = bus.isOffline
                          ? AppColors.offline
                          : (bus.isDelayed
                                ? AppColors.delayed
                                : (bus.isSelected
                                      ? AppColors.primaryLight
                                      : AppColors.secondaryLight));

                      return Marker(
                        point: LatLng(lat, lng),
                        width: 96,
                        height: 80,
                        child: GestureDetector(
                          onTap: bus.onTap,
                          child: Bus3DMarkerWidget(
                            label: bus.label,
                            headingDegrees: heading,
                            bodyColor: bodyColor,
                            badgeColor: badgeColor,
                            isSelected: bus.isSelected,
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
          ],
        ),
        if (widget.showZoomControls)
          Positioned(
            right: 12,
            bottom: 12,
            child: Material(
              elevation: 3,
              borderRadius: BorderRadius.circular(14),
              color: colorScheme.surface.withValues(alpha: 0.94),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Zoom in',
                    onPressed: () => _zoomBy(1.0),
                    icon: const Icon(Icons.add_rounded, size: 20),
                    visualDensity: VisualDensity.compact,
                  ),
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: colorScheme.outlineVariant,
                  ),
                  IconButton(
                    tooltip: 'Zoom out',
                    onPressed: () => _zoomBy(-1.0),
                    icon: const Icon(Icons.remove_rounded, size: 20),
                    visualDensity: VisualDensity.compact,
                  ),
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: colorScheme.outlineVariant,
                  ),
                  IconButton(
                    tooltip: 'Recenter map',
                    onPressed: _recenter,
                    icon: const Icon(Icons.my_location_rounded, size: 18),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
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
