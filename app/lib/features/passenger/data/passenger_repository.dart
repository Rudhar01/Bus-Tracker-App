import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bustrack/features/shared/domain/transit_models.dart';

class PassengerRepository {
  PassengerRepository({required this.dio});

  final Dio dio;

  Future<Map<String, dynamic>> fetchEta({
    required String busId,
    required String stopId,
  }) async {
    final res = await dio.get<Map<String, dynamic>>(
      '/eta',
      queryParameters: {'busId': busId, 'stopId': stopId},
    );
    return res.data!;
  }

  Future<List<Map<String, dynamic>>> fetchNearbyStops({
    required double lat,
    required double lng,
    double radius = 3000,
  }) async {
    final res = await dio.get<List<dynamic>>(
      '/stops/nearby',
      queryParameters: {'lat': lat, 'lng': lng, 'radius': radius},
    );
    return (res.data ?? const [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<List<SubscriptionItem>> listSubscriptions() async {
    final res = await dio.get<List<dynamic>>('/subscriptions');
    return (res.data ?? const [])
        .map(
          (e) => SubscriptionItem.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
  }

  Future<SubscriptionItem> createSubscription({
    required String routeId,
    required String stopId,
    int minutesBefore = 5,
  }) async {
    final res = await dio.post<Map<String, dynamic>>(
      '/subscriptions',
      data: {
        'route_id': routeId,
        'stop_id': stopId,
        'minutes_before': minutesBefore,
      },
    );
    return SubscriptionItem.fromJson(res.data!);
  }

  Future<void> deleteSubscription(String id) async {
    await dio.delete<void>('/subscriptions/$id');
  }

  Future<void> submitFeedback({
    required String message,
    String category = 'general',
  }) async {
    await dio.post<Map<String, dynamic>>(
      '/feedback',
      data: {'message': message, 'category': category},
    );
  }

  Future<List<TripItem>> fetchTripHistory() async {
    final res = await dio.get<List<dynamic>>('/trips/history');
    return (res.data ?? const [])
        .map((e) => TripItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  // ---- Offline Cache & Recent Searches ----

  Future<void> saveRecentSearch(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList('recent_searches') ?? <String>[];
    final updated = [
      q,
      ...existing.where((item) => item != q),
    ].take(8).toList();
    await prefs.setStringList('recent_searches', updated);
  }

  Future<List<String>> loadRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('recent_searches') ?? const [];
  }

  Future<void> cacheLiveSnapshot(Map<String, LiveBusLocation> live) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = {
      for (final entry in live.entries) entry.key: entry.value.toJson(),
    };
    await prefs.setString('cached_live_buses', jsonEncode(encoded));
  }

  Future<Map<String, LiveBusLocation>> loadCachedLiveSnapshot() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('cached_live_buses');
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final entry in decoded.entries)
          entry.key: LiveBusLocation.fromJson(
            Map<String, dynamic>.from(entry.value as Map),
          ),
      };
    } catch (_) {
      return const {};
    }
  }
}
