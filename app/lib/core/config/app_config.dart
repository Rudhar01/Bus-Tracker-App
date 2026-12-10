import 'package:flutter/foundation.dart';

/// Environment flavor selectable via `--dart-define=FLAVOR=dev|prod`.
enum AppFlavor { dev, prod }

/// Map provider flag selectable via `--dart-define=MAP_PROVIDER=osm|google`.
enum MapProvider { osm, google }

/// Centralized runtime configuration for BusTrack.
class AppConfig {
  const AppConfig({
    required this.flavor,
    required this.mapProvider,
    required this.apiBaseUrl,
    required this.defaultTenantId,
  });

  final AppFlavor flavor;
  final MapProvider mapProvider;
  final String apiBaseUrl;
  final String defaultTenantId;

  static const String _flavorRaw = String.fromEnvironment(
    'FLAVOR',
    defaultValue: 'dev',
  );
  static const String _mapProviderRaw = String.fromEnvironment(
    'MAP_PROVIDER',
    defaultValue: 'osm',
  );
  static const String _apiUrlOverride = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );
  static const String _tenantOverride = String.fromEnvironment(
    'TENANT_ID',
    defaultValue: 'default',
  );

  static AppConfig fromEnvironment() {
    final flavor = _flavorRaw == 'prod' ? AppFlavor.prod : AppFlavor.dev;
    final mapProvider = _mapProviderRaw == 'google'
        ? MapProvider.google
        : MapProvider.osm;

    final String apiBaseUrl;
    if (_apiUrlOverride.isNotEmpty) {
      apiBaseUrl = _apiUrlOverride;
    } else if (flavor == AppFlavor.prod) {
      apiBaseUrl = 'https://api.bustrack.app/api/v1';
    } else if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      // Android emulator host loopback
      apiBaseUrl = 'http://10.0.2.2:8000/api/v1';
    } else {
      apiBaseUrl = 'http://localhost:8000/api/v1';
    }

    return AppConfig(
      flavor: flavor,
      mapProvider: mapProvider,
      apiBaseUrl: apiBaseUrl,
      defaultTenantId: _tenantOverride,
    );
  }

  String get wsBaseUrl {
    final base = apiBaseUrl.replaceFirst('/api/v1', '');
    if (base.startsWith('https://')) {
      return base.replaceFirst('https://', 'wss://');
    }
    return base.replaceFirst('http://', 'ws://');
  }
}
