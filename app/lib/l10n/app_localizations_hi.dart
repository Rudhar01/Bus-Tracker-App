// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'बसट्रैक';

  @override
  String get appSubtitle => 'बस खोजें या लाइव सवारी देखें';

  @override
  String get whereIsMyBus => 'मेरी बस कहाँ है?';

  @override
  String get searchHint => 'बस नंबर या रूट लिखें, जैसे 1207';

  @override
  String get liveStatus => 'लाइव';

  @override
  String get running => 'चल रही है';

  @override
  String get delayed => 'देरी से';

  @override
  String get notStarted => 'शुरू नहीं हुई';

  @override
  String get offline => 'ऑफ़लाइन';

  @override
  String get signIn => 'साइन इन';

  @override
  String get signUp => 'खाता बनाएं';

  @override
  String get phoneSignIn => 'फ़ोन ओटीपी';

  @override
  String get emailSignIn => 'ईमेल और पासवर्ड';

  @override
  String get signOut => 'साइन आउट';

  @override
  String get passengerRole => 'यात्री';

  @override
  String get driverRole => 'ड्राइवर';

  @override
  String get adminRole => 'एडमिन';
}
