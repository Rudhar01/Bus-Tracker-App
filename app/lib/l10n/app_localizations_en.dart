// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'BusTrack';

  @override
  String get appSubtitle => 'Find a bus or ride along';

  @override
  String get whereIsMyBus => 'Where is my bus?';

  @override
  String get searchHint => 'Bus number or route, e.g. 1207';

  @override
  String get liveStatus => 'Live';

  @override
  String get running => 'Running';

  @override
  String get delayed => 'Delayed';

  @override
  String get notStarted => 'Not Started';

  @override
  String get offline => 'Offline';

  @override
  String get signIn => 'Sign In';

  @override
  String get signUp => 'Create Account';

  @override
  String get phoneSignIn => 'Phone OTP';

  @override
  String get emailSignIn => 'Email & Password';

  @override
  String get signOut => 'Sign Out';

  @override
  String get passengerRole => 'Passenger';

  @override
  String get driverRole => 'Driver';

  @override
  String get adminRole => 'Admin';
}
