import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bustrack/core/map/transit_map_factory.dart';
import 'package:bustrack/core/map/transit_map_view.dart';
import 'package:bustrack/core/network/api_client.dart';
import 'package:bustrack/core/theme/app_theme.dart';
import 'package:bustrack/core/widgets/status_views.dart';
import 'package:bustrack/features/admin/presentation/admin_dashboard_screen.dart';
import 'package:bustrack/features/admin/presentation/admin_providers.dart';
import 'package:bustrack/features/passenger/presentation/passenger_providers.dart';
import 'package:bustrack/features/shared/domain/transit_models.dart';

class AdminAnalyticsAndReplayView extends ConsumerStatefulWidget {
  const AdminAnalyticsAndReplayView({super.key});

  @override
  ConsumerState<AdminAnalyticsAndReplayView> createState() =>
      _AdminAnalyticsAndReplayViewState();
}

class _AdminAnalyticsAndReplayViewState
    extends ConsumerState<AdminAnalyticsAndReplayView> {
  String? _selectedTripId;
  List<Map<String, dynamic>> _replayPoints = const [];
  int _cursor = 0;
  bool _loadingReplay = false;
  Timer? _playTimer;

  @override
  void dispose() {
    _playTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadReplay(String tripId) async {
    _playTimer?.cancel();
    setState(() {
      _selectedTripId = tripId;
      _loadingReplay = true;
      _cursor = 0;
    });
    try {
      final res = await ref
          .read(dioProvider)
          .get<List<dynamic>>('/trips/$tripId/replay');
      final pts = (res.data ?? const [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      if (mounted) {
        setState(() => _replayPoints = pts);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(extractApiError(e))));
      }
    } finally {
      if (mounted) setState(() => _loadingReplay = false);
    }
  }

  void _togglePlay() {
    if (_playTimer != null) {
      _playTimer?.cancel();
      setState(() => _playTimer = null);
      return;
    }
    if (_replayPoints.length < 2) return;
    _playTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!mounted) return;
      setState(() {
        _cursor = (_cursor + 1) % _replayPoints.length;
      });
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(appConfigProvider);
    final analyticsAsync = ref.watch(adminAnalyticsProvider);
    final trips = ref.watch(tripHistoryProvider).value ?? const <TripItem>[];
    final routes = ref.watch(routesStreamProvider).value ?? const <RouteItem>[];
    final routeMap = {for (final r in routes) r.id: r};

    final currentPt = _replayPoints.isNotEmpty
        ? _replayPoints[_cursor.clamp(0, _replayPoints.length - 1)]
        : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 108),
      children: [
        analyticsAsync.when(
          loading: () => const AppSkeletonBox(height: 220),
          error: (e, _) => AppErrorState(message: extractApiError(e)),
          data: (data) {
            final days = (data['trips_per_day'] as List<dynamic>? ?? const []);
            final routeDelays =
                (data['avg_delay_per_route'] as List<dynamic>? ?? const []);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Trips Per Day (Last 7 Days)',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 180,
                          child: BarChart(
                            BarChartData(
                              gridData: const FlGridData(show: false),
                              borderData: FlBorderData(show: false),
                              titlesData: FlTitlesData(
                                topTitles: const AxisTitles(),
                                rightTitles: const AxisTitles(),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (val, _) {
                                      final i = val.toInt();
                                      if (i < 0 || i >= days.length) {
                                        return const SizedBox.shrink();
                                      }
                                      final d = days[i]['date'].toString();
                                      return Text(
                                        d.length >= 10 ? d.substring(5) : d,
                                        style: const TextStyle(fontSize: 10),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              barGroups: List.generate(days.length, (i) {
                                final count =
                                    (days[i]['count'] as num?)?.toDouble() ?? 0;
                                return BarChartGroupData(
                                  x: i,
                                  barRods: [
                                    BarChartRodData(
                                      toY: count,
                                      width: 16,
                                      color: AppColors.primaryLight,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ],
                                );
                              }),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Average Delay Per Route (min)',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 10),
                        if (routeDelays.isEmpty)
                          const Text('No completed trips yet.')
                        else
                          ...routeDelays.map(
                            (rd) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(rd['route_name'].toString()),
                                  ),
                                  Text(
                                    '${rd['avg_delay_minutes']} min',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Trip History Replay',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _selectedTripId,
                  decoration: const InputDecoration(
                    labelText: 'Select Trip to Replay',
                  ),
                  items: trips
                      .map(
                        (t) => DropdownMenuItem(
                          value: t.id,
                          child: Text(
                            '${routeMap[t.routeId]?.name ?? t.routeId} · ${t.status} (${t.id.substring(0, t.id.length > 8 ? 8 : t.id.length)})',
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (id) {
                    if (id != null) _loadReplay(id);
                  },
                ),
                const SizedBox(height: 12),
                if (_loadingReplay)
                  const LinearProgressIndicator()
                else if (_replayPoints.isNotEmpty && currentPt != null) ...[
                  SizedBox(
                    height: 240,
                    child: TransitMapFactory.build(
                      provider: config.mapProvider,
                      center: GeoPoint(
                        (currentPt['lat'] as num).toDouble(),
                        (currentPt['lng'] as num).toDouble(),
                      ),
                      zoom: 14.0,
                      polylines: [
                        MapRoutePolyline(
                          routeId: _selectedTripId ?? 'replay',
                          points: _replayPoints
                              .map(
                                (p) => GeoPoint(
                                  (p['lat'] as num).toDouble(),
                                  (p['lng'] as num).toDouble(),
                                ),
                              )
                              .toList(),
                          color: AppColors.secondaryLight,
                        ),
                      ],
                      buses: [
                        MapBusMarker(
                          busId: 'replay',
                          label: 'Replay',
                          position: GeoPoint(
                            (currentPt['lat'] as num).toDouble(),
                            (currentPt['lng'] as num).toDouble(),
                          ),
                          headingDegrees:
                              (currentPt['heading'] as num?)?.toDouble() ?? 0.0,
                          isSelected: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton.filled(
                        onPressed: _togglePlay,
                        icon: Icon(
                          _playTimer == null
                              ? Icons.play_arrow_rounded
                              : Icons.pause_rounded,
                        ),
                      ),
                      Expanded(
                        child: Slider(
                          value: _cursor.toDouble(),
                          min: 0,
                          max: (_replayPoints.length - 1)
                              .clamp(1, 100000)
                              .toDouble(),
                          onChanged: (v) => setState(() => _cursor = v.round()),
                        ),
                      ),
                      Text('${_cursor + 1}/${_replayPoints.length}'),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
