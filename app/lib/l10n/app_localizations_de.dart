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
  String deleteTitle(String name) {
    return '$name löschen?';
  }

  @override
  String get deletePetMessage =>
      'Impfpass, Medikamentenplan und Termine werden auch gelöscht. Das lässt sich nicht rückgängig machen.';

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

  @override
  String get deleteMessage => 'Das lässt sich nicht rückgängig machen.';

  @override
  String chipNumberLabel(String number) {
    return 'Chip $number';
  }

  @override
  String get vaccinationRecord => 'Impfpass';

  @override
  String get noVaccinations => 'Noch keine Impfungen eingetragen.';

  @override
  String get addVaccination => 'Impfung hinzufügen';

  @override
  String get editVaccination => 'Impfung bearbeiten';

  @override
  String get vaccine => 'Impfung gegen';

  @override
  String get vaccineRequired => 'Bitte gib an, wogegen geimpft wurde.';

  @override
  String get vaccinatedOn => 'Geimpft am';

  @override
  String get validUntil => 'Gültig bis';

  @override
  String get validUntilInvalid => 'Muss nach dem Impfdatum liegen.';

  @override
  String get veterinarian => 'Tierarztpraxis';

  @override
  String get batchNumber => 'Chargennummer';

  @override
  String vaccinatedOnLabel(String date) {
    return 'Geimpft am $date';
  }

  @override
  String validUntilLabel(String date) {
    return 'Gültig bis $date';
  }

  @override
  String expiresSoonOn(String date) {
    return 'Läuft am $date ab';
  }

  @override
  String expiredOn(String date) {
    return 'Abgelaufen am $date';
  }

  @override
  String get vaccinationReplaced => 'Inzwischen aufgefrischt';

  @override
  String get medicationPlan => 'Medikamente';

  @override
  String get noMedications => 'Keine Medikamente eingetragen.';

  @override
  String get addMedication => 'Medikament hinzufügen';

  @override
  String get editMedication => 'Medikament bearbeiten';

  @override
  String get medicationName => 'Name des Medikaments';

  @override
  String get dosageForm => 'Darreichungsform';

  @override
  String get doseAmount => 'Menge';

  @override
  String get doseAmountHint => 'z. B. 1/4 oder 0,5';

  @override
  String get doseAmountInvalid =>
      'Bitte gib eine Menge wie 1/4, 2 oder 0,5 ein.';

  @override
  String get doseUnit => 'Einheit';

  @override
  String get interval => 'Wie oft?';

  @override
  String intervalLabel(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Alle $days Tage',
      one: 'Täglich',
    );
    return '$_temp0';
  }

  @override
  String get customInterval => 'Anderer Abstand';

  @override
  String get customIntervalDays => 'Alle wie viele Tage?';

  @override
  String customIntervalInvalid(int max) {
    return 'Bitte gib eine Zahl von 1 bis $max ein.';
  }

  @override
  String get times => 'Uhrzeiten (optional)';

  @override
  String get addTime => 'Uhrzeit';

  @override
  String timesLabel(String times) {
    return '$times Uhr';
  }

  @override
  String get startsOn => 'Beginn';

  @override
  String get endsOn => 'Ende';

  @override
  String get endsOnInvalid => 'Darf nicht vor dem Beginn liegen.';

  @override
  String get dueToday => 'Heute dran';

  @override
  String nextIntake(String date) {
    return 'Nächstes Mal: $date';
  }

  @override
  String get medicationEnded => 'Beendet';

  @override
  String get formTablet => 'Tablette';

  @override
  String get formCapsule => 'Kapsel';

  @override
  String get formDrops => 'Tropfen';

  @override
  String get formLiquid => 'Flüssigkeit';

  @override
  String get formPowder => 'Pulver';

  @override
  String get formPaste => 'Paste';

  @override
  String get formOintment => 'Salbe';

  @override
  String get formSpray => 'Spray';

  @override
  String get formSpotOn => 'Spot-on';

  @override
  String get formInjection => 'Injektion';

  @override
  String get formOther => 'Sonstiges';

  @override
  String get unitPiece => 'Stück';

  @override
  String get unitDrop => 'Tropfen';

  @override
  String get unitMilliliter => 'ml';

  @override
  String get unitMilligram => 'mg';

  @override
  String get unitGram => 'g';

  @override
  String unitApplication(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Anwendungen',
      one: 'Anwendung',
    );
    return '$_temp0';
  }

  @override
  String tablets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tabletten',
      one: 'Tablette',
    );
    return '$_temp0';
  }

  @override
  String capsules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kapseln',
      one: 'Kapsel',
    );
    return '$_temp0';
  }

  @override
  String pipettes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pipetten',
      one: 'Pipette',
    );
    return '$_temp0';
  }

  @override
  String get pets => 'Tiere';

  @override
  String get today => 'Heute';

  @override
  String get vaccinations => 'Impfungen';

  @override
  String get noDosesToday => 'Heute stehen keine Medikamente an.';

  @override
  String get allDosesGiven => 'Für heute ist alles gegeben.';

  @override
  String givenAt(String time) {
    return 'Gegeben um $time Uhr';
  }

  @override
  String get givenToday => 'Heute schon gegeben';

  @override
  String get settings => 'Einstellungen';

  @override
  String get about => 'Über Fellakte';

  @override
  String get licenses => 'Lizenzen';

  @override
  String get weather => 'Wetter';

  @override
  String get showWeather => 'Wetter auf der Startseite';

  @override
  String get showWeatherHint => 'Praktisch für die Gassirunde';

  @override
  String get place => 'Ort';

  @override
  String get choosePlace => 'Ort wählen';

  @override
  String get placeName => 'Ort oder Postleitzahl';

  @override
  String get search => 'Suchen';

  @override
  String get noPlaces => 'Keinen Ort mit diesem Namen gefunden.';

  @override
  String get weatherPrivacy =>
      'Der ungefähre Ort wird nur an Open-Meteo gesendet, solange das Wetter eingeschaltet ist.';

  @override
  String get weatherSource =>
      'Wetterdaten: Open-Meteo.com (CC BY 4.0). Ortsnamen: GeoNames.org (CC BY 4.0).';

  @override
  String get weatherLoading => 'Wetter wird geladen …';

  @override
  String get weatherUnavailable => 'Wetter gerade nicht verfügbar';

  @override
  String get staysDry => 'Bleibt in den nächsten 24 Stunden trocken';

  @override
  String get weatherClear => 'Klar';

  @override
  String get weatherPartlyCloudy => 'Leicht bewölkt';

  @override
  String get weatherCloudy => 'Bewölkt';

  @override
  String get weatherFog => 'Nebel';

  @override
  String get weatherDrizzle => 'Nieselregen';

  @override
  String get weatherRain => 'Regen';

  @override
  String get weatherFreezingRain => 'Gefrierender Regen';

  @override
  String get weatherSnow => 'Schnee';

  @override
  String get weatherThunderstorm => 'Gewitter';

  @override
  String precipitationUntil(String kind, String end) {
    return '$kind bis $end Uhr';
  }

  @override
  String precipitationToday(String kind, String start, String end) {
    return '$kind $start–$end Uhr';
  }

  @override
  String precipitationTomorrow(String kind, String start, String end) {
    return '$kind morgen $start–$end Uhr';
  }

  @override
  String precipitationProbability(String text, int percent) {
    return '$text ($percent %)';
  }

  @override
  String get changePhoto => 'Foto ändern';

  @override
  String get takePhoto => 'Foto aufnehmen';

  @override
  String get choosePhoto => 'Aus der Mediathek wählen';

  @override
  String get removePhoto => 'Foto entfernen';

  @override
  String get photoFailed =>
      'Das hat mit dem Foto nicht geklappt. Bitte versuch es noch einmal.';

  @override
  String get appointments => 'Termine';

  @override
  String get vetAppointments => 'Arzttermine';

  @override
  String get addAppointment => 'Termin hinzufügen';

  @override
  String get editAppointment => 'Termin bearbeiten';

  @override
  String get noAppointments => 'Keine Termine eingetragen.';

  @override
  String get noUpcomingAppointments => 'Keine Termine geplant.';

  @override
  String get noAppointmentsOnDay => 'Keine Termine an diesem Tag.';

  @override
  String get addPetFirst =>
      'Leg zuerst ein Tier an, dann kannst du Termine eintragen.';

  @override
  String get upcoming => 'Bevorstehend';

  @override
  String get past => 'Vergangen';

  @override
  String get hasAppointments => 'mit Termin';

  @override
  String get previousMonth => 'Voriger Monat';

  @override
  String get nextMonth => 'Nächster Monat';

  @override
  String get pet => 'Tier';

  @override
  String get petRequired => 'Bitte wähl ein Tier.';

  @override
  String get reason => 'Grund';

  @override
  String get reasonRequired => 'Bitte gib an, worum es geht.';

  @override
  String get date => 'Datum';

  @override
  String get time => 'Uhrzeit';

  @override
  String get notes => 'Notizen';

  @override
  String get photos => 'Bilder';

  @override
  String get addPhoto => 'Bild hinzufügen';

  @override
  String get showPhoto => 'Bild ansehen';

  @override
  String photoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bilder',
      one: '1 Bild',
    );
    return '$_temp0';
  }

  @override
  String get deleteAppointmentMessage =>
      'Notizen und Bilder werden auch gelöscht. Das lässt sich nicht rückgängig machen.';

  @override
  String get weatherTheme => 'Design';

  @override
  String get chooseTheme => 'Design wählen';

  @override
  String get examplePlace => 'Beispielstadt';

  @override
  String get now => 'Jetzt';

  @override
  String hourLabel(int hour) {
    return '$hour Uhr';
  }

  @override
  String windSpeed(int speed) {
    return '$speed km/h';
  }

  @override
  String get windDirections => 'N,NO,O,SO,S,SW,W,NW';

  @override
  String feelsLike(int temperature) {
    return 'Gefühlt $temperature°';
  }

  @override
  String temperatureRange(int max, int min) {
    return 'Höchstens $max°, mindestens $min°';
  }

  @override
  String get themeStandard => 'Standard';

  @override
  String get themeStandardHint => 'Schlicht, wie der Rest der App';

  @override
  String get themePanorama => 'Panorama';

  @override
  String get themePanoramaHint => 'Stimmungsbild mit Regen, Wind und Sonne';

  @override
  String get themeTimeline => 'Tagesverlauf';

  @override
  String get themeTimelineHint => 'Temperatur und Wetter der nächsten Stunden';

  @override
  String get themeCompact => 'Kompakt';

  @override
  String get themeCompactHint => 'Alle Werte und die nächsten Tage';

  @override
  String get themeMinimal => 'Minimal';

  @override
  String get themeMinimalHint => 'Aufgeräumt und dezent';

  @override
  String get themeAnimated => 'Animation';

  @override
  String get themeAnimatedHint => 'Bewegtes Wetter als Illustration';
}
