// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Fellakte';

  @override
  String get myPets => 'Meine Tiere';

  @override
  String get addPet => 'Tier hinzufügen';

  @override
  String get editPet => 'Tier bearbeiten';

  @override
  String get noPets => 'Noch keine Tiere';

  @override
  String get noPetsHint =>
      'Leg dein erstes Tier an, um seine Fellakte zu führen.';

  @override
  String get loadingFailed => 'Keine Verbindung zum Server';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get name => 'Name';

  @override
  String get species => 'Tierart';

  @override
  String get breed => 'Rasse';

  @override
  String get dateOfBirth => 'Geburtsdatum';

  @override
  String get chipNumber => 'Chipnummer';

  @override
  String get optional => 'Optional';

  @override
  String get clear => 'Entfernen';

  @override
  String get save => 'Speichern';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get nameRequired => 'Bitte gib einen Namen ein.';

  @override
  String get speciesRequired => 'Bitte wähl eine Tierart.';

  @override
  String get chipNumberInvalid => 'Die Chipnummer hat 15 Ziffern.';

  @override
  String get savingFailed =>
      'Speichern hat nicht geklappt. Bitte versuch es noch einmal.';

  @override
  String get deletingFailed =>
      'Löschen hat nicht geklappt. Bitte versuch es noch einmal.';

  @override
  String deletePetTitle(String name) {
    return '$name löschen?';
  }

  @override
  String get deletePetMessage =>
      'Impfpass und Medikamentenplan werden auch gelöscht. Das lässt sich nicht rückgängig machen.';

  @override
  String ageYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Jahre',
      one: '1 Jahr',
    );
    return '$_temp0';
  }

  @override
  String ageMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Monate',
      one: '1 Monat',
      zero: 'unter 1 Monat',
    );
    return '$_temp0';
  }

  @override
  String get speciesDog => 'Hund';

  @override
  String get speciesCat => 'Katze';

  @override
  String get speciesBird => 'Vogel';

  @override
  String get speciesReptile => 'Reptil';

  @override
  String get speciesHorse => 'Pferd';

  @override
  String get speciesGoat => 'Ziege';

  @override
  String get speciesSmallMammal => 'Kleintier';

  @override
  String get speciesFish => 'Fisch';

  @override
  String get speciesExotic => 'Exot';

  @override
  String get speciesOther => 'Anderes Tier';
}
