import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('de')];

  /// No description provided for @appTitle.
  ///
  /// In de, this message translates to:
  /// **'Fellakte'**
  String get appTitle;

  /// No description provided for @myPets.
  ///
  /// In de, this message translates to:
  /// **'Meine Tiere'**
  String get myPets;

  /// No description provided for @addPet.
  ///
  /// In de, this message translates to:
  /// **'Tier hinzufügen'**
  String get addPet;

  /// No description provided for @editPet.
  ///
  /// In de, this message translates to:
  /// **'Tier bearbeiten'**
  String get editPet;

  /// No description provided for @noPets.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Tiere'**
  String get noPets;

  /// No description provided for @noPetsHint.
  ///
  /// In de, this message translates to:
  /// **'Leg dein erstes Tier an, um seine Fellakte zu führen.'**
  String get noPetsHint;

  /// No description provided for @loadingFailed.
  ///
  /// In de, this message translates to:
  /// **'Keine Verbindung zum Server'**
  String get loadingFailed;

  /// No description provided for @retry.
  ///
  /// In de, this message translates to:
  /// **'Erneut versuchen'**
  String get retry;

  /// No description provided for @name.
  ///
  /// In de, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @species.
  ///
  /// In de, this message translates to:
  /// **'Tierart'**
  String get species;

  /// No description provided for @breed.
  ///
  /// In de, this message translates to:
  /// **'Rasse'**
  String get breed;

  /// No description provided for @dateOfBirth.
  ///
  /// In de, this message translates to:
  /// **'Geburtsdatum'**
  String get dateOfBirth;

  /// No description provided for @chipNumber.
  ///
  /// In de, this message translates to:
  /// **'Chipnummer'**
  String get chipNumber;

  /// No description provided for @optional.
  ///
  /// In de, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @clear.
  ///
  /// In de, this message translates to:
  /// **'Entfernen'**
  String get clear;

  /// No description provided for @save.
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get delete;

  /// No description provided for @nameRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte gib einen Namen ein.'**
  String get nameRequired;

  /// No description provided for @speciesRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte wähl eine Tierart.'**
  String get speciesRequired;

  /// No description provided for @chipNumberInvalid.
  ///
  /// In de, this message translates to:
  /// **'Die Chipnummer hat 15 Ziffern.'**
  String get chipNumberInvalid;

  /// No description provided for @savingFailed.
  ///
  /// In de, this message translates to:
  /// **'Speichern hat nicht geklappt. Bitte versuch es noch einmal.'**
  String get savingFailed;

  /// No description provided for @deletingFailed.
  ///
  /// In de, this message translates to:
  /// **'Löschen hat nicht geklappt. Bitte versuch es noch einmal.'**
  String get deletingFailed;

  /// No description provided for @deleteTitle.
  ///
  /// In de, this message translates to:
  /// **'{name} löschen?'**
  String deleteTitle(String name);

  /// No description provided for @deletePetMessage.
  ///
  /// In de, this message translates to:
  /// **'Impfpass, Medikamentenplan und Termine werden auch gelöscht. Das lässt sich nicht rückgängig machen.'**
  String get deletePetMessage;

  /// No description provided for @ageYears.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, one{1 Jahr} other{{count} Jahre}}'**
  String ageYears(int count);

  /// No description provided for @ageMonths.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =0{unter 1 Monat} one{1 Monat} other{{count} Monate}}'**
  String ageMonths(int count);

  /// No description provided for @speciesDog.
  ///
  /// In de, this message translates to:
  /// **'Hund'**
  String get speciesDog;

  /// No description provided for @speciesCat.
  ///
  /// In de, this message translates to:
  /// **'Katze'**
  String get speciesCat;

  /// No description provided for @speciesBird.
  ///
  /// In de, this message translates to:
  /// **'Vogel'**
  String get speciesBird;

  /// No description provided for @speciesReptile.
  ///
  /// In de, this message translates to:
  /// **'Reptil'**
  String get speciesReptile;

  /// No description provided for @speciesHorse.
  ///
  /// In de, this message translates to:
  /// **'Pferd'**
  String get speciesHorse;

  /// No description provided for @speciesGoat.
  ///
  /// In de, this message translates to:
  /// **'Ziege'**
  String get speciesGoat;

  /// No description provided for @speciesSmallMammal.
  ///
  /// In de, this message translates to:
  /// **'Kleintier'**
  String get speciesSmallMammal;

  /// No description provided for @speciesFish.
  ///
  /// In de, this message translates to:
  /// **'Fisch'**
  String get speciesFish;

  /// No description provided for @speciesExotic.
  ///
  /// In de, this message translates to:
  /// **'Exot'**
  String get speciesExotic;

  /// No description provided for @speciesOther.
  ///
  /// In de, this message translates to:
  /// **'Anderes Tier'**
  String get speciesOther;

  /// No description provided for @deleteMessage.
  ///
  /// In de, this message translates to:
  /// **'Das lässt sich nicht rückgängig machen.'**
  String get deleteMessage;

  /// No description provided for @chipNumberLabel.
  ///
  /// In de, this message translates to:
  /// **'Chip {number}'**
  String chipNumberLabel(String number);

  /// No description provided for @vaccinationRecord.
  ///
  /// In de, this message translates to:
  /// **'Impfpass'**
  String get vaccinationRecord;

  /// No description provided for @noVaccinations.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Impfungen eingetragen.'**
  String get noVaccinations;

  /// No description provided for @addVaccination.
  ///
  /// In de, this message translates to:
  /// **'Impfung hinzufügen'**
  String get addVaccination;

  /// No description provided for @editVaccination.
  ///
  /// In de, this message translates to:
  /// **'Impfung bearbeiten'**
  String get editVaccination;

  /// No description provided for @vaccine.
  ///
  /// In de, this message translates to:
  /// **'Impfung gegen'**
  String get vaccine;

  /// No description provided for @vaccineRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte gib an, wogegen geimpft wurde.'**
  String get vaccineRequired;

  /// No description provided for @vaccinatedOn.
  ///
  /// In de, this message translates to:
  /// **'Geimpft am'**
  String get vaccinatedOn;

  /// No description provided for @validUntil.
  ///
  /// In de, this message translates to:
  /// **'Gültig bis'**
  String get validUntil;

  /// No description provided for @validUntilInvalid.
  ///
  /// In de, this message translates to:
  /// **'Muss nach dem Impfdatum liegen.'**
  String get validUntilInvalid;

  /// No description provided for @veterinarian.
  ///
  /// In de, this message translates to:
  /// **'Tierarztpraxis'**
  String get veterinarian;

  /// No description provided for @batchNumber.
  ///
  /// In de, this message translates to:
  /// **'Chargennummer'**
  String get batchNumber;

  /// No description provided for @vaccinatedOnLabel.
  ///
  /// In de, this message translates to:
  /// **'Geimpft am {date}'**
  String vaccinatedOnLabel(String date);

  /// No description provided for @validUntilLabel.
  ///
  /// In de, this message translates to:
  /// **'Gültig bis {date}'**
  String validUntilLabel(String date);

  /// No description provided for @expiresSoonOn.
  ///
  /// In de, this message translates to:
  /// **'Läuft am {date} ab'**
  String expiresSoonOn(String date);

  /// No description provided for @expiredOn.
  ///
  /// In de, this message translates to:
  /// **'Abgelaufen am {date}'**
  String expiredOn(String date);

  /// No description provided for @vaccinationReplaced.
  ///
  /// In de, this message translates to:
  /// **'Inzwischen aufgefrischt'**
  String get vaccinationReplaced;

  /// No description provided for @medicationPlan.
  ///
  /// In de, this message translates to:
  /// **'Medikamente'**
  String get medicationPlan;

  /// No description provided for @noMedications.
  ///
  /// In de, this message translates to:
  /// **'Keine Medikamente eingetragen.'**
  String get noMedications;

  /// No description provided for @addMedication.
  ///
  /// In de, this message translates to:
  /// **'Medikament hinzufügen'**
  String get addMedication;

  /// No description provided for @editMedication.
  ///
  /// In de, this message translates to:
  /// **'Medikament bearbeiten'**
  String get editMedication;

  /// No description provided for @medicationName.
  ///
  /// In de, this message translates to:
  /// **'Name des Medikaments'**
  String get medicationName;

  /// No description provided for @dosageForm.
  ///
  /// In de, this message translates to:
  /// **'Darreichungsform'**
  String get dosageForm;

  /// No description provided for @doseAmount.
  ///
  /// In de, this message translates to:
  /// **'Menge'**
  String get doseAmount;

  /// No description provided for @doseAmountHint.
  ///
  /// In de, this message translates to:
  /// **'z. B. 1/4 oder 0,5'**
  String get doseAmountHint;

  /// No description provided for @doseAmountInvalid.
  ///
  /// In de, this message translates to:
  /// **'Bitte gib eine Menge wie 1/4, 2 oder 0,5 ein.'**
  String get doseAmountInvalid;

  /// No description provided for @doseUnit.
  ///
  /// In de, this message translates to:
  /// **'Einheit'**
  String get doseUnit;

  /// No description provided for @interval.
  ///
  /// In de, this message translates to:
  /// **'Wie oft?'**
  String get interval;

  /// No description provided for @intervalLabel.
  ///
  /// In de, this message translates to:
  /// **'{days, plural, one{Täglich} other{Alle {days} Tage}}'**
  String intervalLabel(int days);

  /// No description provided for @customInterval.
  ///
  /// In de, this message translates to:
  /// **'Anderer Abstand'**
  String get customInterval;

  /// No description provided for @customIntervalDays.
  ///
  /// In de, this message translates to:
  /// **'Alle wie viele Tage?'**
  String get customIntervalDays;

  /// No description provided for @customIntervalInvalid.
  ///
  /// In de, this message translates to:
  /// **'Bitte gib eine Zahl von 1 bis {max} ein.'**
  String customIntervalInvalid(int max);

  /// No description provided for @times.
  ///
  /// In de, this message translates to:
  /// **'Uhrzeiten (optional)'**
  String get times;

  /// No description provided for @addTime.
  ///
  /// In de, this message translates to:
  /// **'Uhrzeit'**
  String get addTime;

  /// No description provided for @timesLabel.
  ///
  /// In de, this message translates to:
  /// **'{times} Uhr'**
  String timesLabel(String times);

  /// No description provided for @startsOn.
  ///
  /// In de, this message translates to:
  /// **'Beginn'**
  String get startsOn;

  /// No description provided for @endsOn.
  ///
  /// In de, this message translates to:
  /// **'Ende'**
  String get endsOn;

  /// No description provided for @endsOnInvalid.
  ///
  /// In de, this message translates to:
  /// **'Darf nicht vor dem Beginn liegen.'**
  String get endsOnInvalid;

  /// No description provided for @dueToday.
  ///
  /// In de, this message translates to:
  /// **'Heute dran'**
  String get dueToday;

  /// No description provided for @nextIntake.
  ///
  /// In de, this message translates to:
  /// **'Nächstes Mal: {date}'**
  String nextIntake(String date);

  /// No description provided for @medicationEnded.
  ///
  /// In de, this message translates to:
  /// **'Beendet'**
  String get medicationEnded;

  /// No description provided for @formTablet.
  ///
  /// In de, this message translates to:
  /// **'Tablette'**
  String get formTablet;

  /// No description provided for @formCapsule.
  ///
  /// In de, this message translates to:
  /// **'Kapsel'**
  String get formCapsule;

  /// No description provided for @formDrops.
  ///
  /// In de, this message translates to:
  /// **'Tropfen'**
  String get formDrops;

  /// No description provided for @formLiquid.
  ///
  /// In de, this message translates to:
  /// **'Flüssigkeit'**
  String get formLiquid;

  /// No description provided for @formPowder.
  ///
  /// In de, this message translates to:
  /// **'Pulver'**
  String get formPowder;

  /// No description provided for @formPaste.
  ///
  /// In de, this message translates to:
  /// **'Paste'**
  String get formPaste;

  /// No description provided for @formOintment.
  ///
  /// In de, this message translates to:
  /// **'Salbe'**
  String get formOintment;

  /// No description provided for @formSpray.
  ///
  /// In de, this message translates to:
  /// **'Spray'**
  String get formSpray;

  /// No description provided for @formSpotOn.
  ///
  /// In de, this message translates to:
  /// **'Spot-on'**
  String get formSpotOn;

  /// No description provided for @formInjection.
  ///
  /// In de, this message translates to:
  /// **'Injektion'**
  String get formInjection;

  /// No description provided for @formOther.
  ///
  /// In de, this message translates to:
  /// **'Sonstiges'**
  String get formOther;

  /// No description provided for @unitPiece.
  ///
  /// In de, this message translates to:
  /// **'Stück'**
  String get unitPiece;

  /// No description provided for @unitDrop.
  ///
  /// In de, this message translates to:
  /// **'Tropfen'**
  String get unitDrop;

  /// No description provided for @unitMilliliter.
  ///
  /// In de, this message translates to:
  /// **'ml'**
  String get unitMilliliter;

  /// No description provided for @unitMilligram.
  ///
  /// In de, this message translates to:
  /// **'mg'**
  String get unitMilligram;

  /// No description provided for @unitGram.
  ///
  /// In de, this message translates to:
  /// **'g'**
  String get unitGram;

  /// No description provided for @unitApplication.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, one{Anwendung} other{Anwendungen}}'**
  String unitApplication(int count);

  /// No description provided for @tablets.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, one{Tablette} other{Tabletten}}'**
  String tablets(int count);

  /// No description provided for @capsules.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, one{Kapsel} other{Kapseln}}'**
  String capsules(int count);

  /// No description provided for @pipettes.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, one{Pipette} other{Pipetten}}'**
  String pipettes(int count);

  /// No description provided for @pets.
  ///
  /// In de, this message translates to:
  /// **'Tiere'**
  String get pets;

  /// No description provided for @today.
  ///
  /// In de, this message translates to:
  /// **'Heute'**
  String get today;

  /// No description provided for @vaccinations.
  ///
  /// In de, this message translates to:
  /// **'Impfungen'**
  String get vaccinations;

  /// No description provided for @noDosesToday.
  ///
  /// In de, this message translates to:
  /// **'Heute stehen keine Medikamente an.'**
  String get noDosesToday;

  /// No description provided for @allDosesGiven.
  ///
  /// In de, this message translates to:
  /// **'Für heute ist alles gegeben.'**
  String get allDosesGiven;

  /// No description provided for @givenAt.
  ///
  /// In de, this message translates to:
  /// **'Gegeben um {time} Uhr'**
  String givenAt(String time);

  /// No description provided for @givenToday.
  ///
  /// In de, this message translates to:
  /// **'Heute schon gegeben'**
  String get givenToday;

  /// No description provided for @settings.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get settings;

  /// No description provided for @about.
  ///
  /// In de, this message translates to:
  /// **'Über Fellakte'**
  String get about;

  /// No description provided for @licenses.
  ///
  /// In de, this message translates to:
  /// **'Lizenzen'**
  String get licenses;

  /// No description provided for @weather.
  ///
  /// In de, this message translates to:
  /// **'Wetter'**
  String get weather;

  /// No description provided for @showWeather.
  ///
  /// In de, this message translates to:
  /// **'Wetter auf der Startseite'**
  String get showWeather;

  /// No description provided for @showWeatherHint.
  ///
  /// In de, this message translates to:
  /// **'Praktisch für die Gassirunde'**
  String get showWeatherHint;

  /// No description provided for @place.
  ///
  /// In de, this message translates to:
  /// **'Ort'**
  String get place;

  /// No description provided for @choosePlace.
  ///
  /// In de, this message translates to:
  /// **'Ort wählen'**
  String get choosePlace;

  /// No description provided for @placeName.
  ///
  /// In de, this message translates to:
  /// **'Ort oder Postleitzahl'**
  String get placeName;

  /// No description provided for @search.
  ///
  /// In de, this message translates to:
  /// **'Suchen'**
  String get search;

  /// No description provided for @noPlaces.
  ///
  /// In de, this message translates to:
  /// **'Keinen Ort mit diesem Namen gefunden.'**
  String get noPlaces;

  /// No description provided for @weatherPrivacy.
  ///
  /// In de, this message translates to:
  /// **'Der ungefähre Ort wird nur an Open-Meteo gesendet, solange das Wetter eingeschaltet ist.'**
  String get weatherPrivacy;

  /// No description provided for @weatherSource.
  ///
  /// In de, this message translates to:
  /// **'Wetterdaten: Open-Meteo.com (CC BY 4.0). Ortsnamen: GeoNames.org (CC BY 4.0).'**
  String get weatherSource;

  /// No description provided for @weatherLoading.
  ///
  /// In de, this message translates to:
  /// **'Wetter wird geladen …'**
  String get weatherLoading;

  /// No description provided for @weatherUnavailable.
  ///
  /// In de, this message translates to:
  /// **'Wetter gerade nicht verfügbar'**
  String get weatherUnavailable;

  /// No description provided for @staysDry.
  ///
  /// In de, this message translates to:
  /// **'Bleibt in den nächsten 24 Stunden trocken'**
  String get staysDry;

  /// No description provided for @weatherClear.
  ///
  /// In de, this message translates to:
  /// **'Klar'**
  String get weatherClear;

  /// No description provided for @weatherPartlyCloudy.
  ///
  /// In de, this message translates to:
  /// **'Leicht bewölkt'**
  String get weatherPartlyCloudy;

  /// No description provided for @weatherCloudy.
  ///
  /// In de, this message translates to:
  /// **'Bewölkt'**
  String get weatherCloudy;

  /// No description provided for @weatherFog.
  ///
  /// In de, this message translates to:
  /// **'Nebel'**
  String get weatherFog;

  /// No description provided for @weatherDrizzle.
  ///
  /// In de, this message translates to:
  /// **'Nieselregen'**
  String get weatherDrizzle;

  /// No description provided for @weatherRain.
  ///
  /// In de, this message translates to:
  /// **'Regen'**
  String get weatherRain;

  /// No description provided for @weatherFreezingRain.
  ///
  /// In de, this message translates to:
  /// **'Gefrierender Regen'**
  String get weatherFreezingRain;

  /// No description provided for @weatherSnow.
  ///
  /// In de, this message translates to:
  /// **'Schnee'**
  String get weatherSnow;

  /// No description provided for @weatherThunderstorm.
  ///
  /// In de, this message translates to:
  /// **'Gewitter'**
  String get weatherThunderstorm;

  /// No description provided for @precipitationUntil.
  ///
  /// In de, this message translates to:
  /// **'{kind} bis {end} Uhr'**
  String precipitationUntil(String kind, String end);

  /// No description provided for @precipitationToday.
  ///
  /// In de, this message translates to:
  /// **'{kind} {start}–{end} Uhr'**
  String precipitationToday(String kind, String start, String end);

  /// No description provided for @precipitationTomorrow.
  ///
  /// In de, this message translates to:
  /// **'{kind} morgen {start}–{end} Uhr'**
  String precipitationTomorrow(String kind, String start, String end);

  /// No description provided for @precipitationProbability.
  ///
  /// In de, this message translates to:
  /// **'{text} ({percent} %)'**
  String precipitationProbability(String text, int percent);

  /// No description provided for @changePhoto.
  ///
  /// In de, this message translates to:
  /// **'Foto ändern'**
  String get changePhoto;

  /// No description provided for @takePhoto.
  ///
  /// In de, this message translates to:
  /// **'Foto aufnehmen'**
  String get takePhoto;

  /// No description provided for @choosePhoto.
  ///
  /// In de, this message translates to:
  /// **'Aus der Mediathek wählen'**
  String get choosePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In de, this message translates to:
  /// **'Foto entfernen'**
  String get removePhoto;

  /// No description provided for @photoFailed.
  ///
  /// In de, this message translates to:
  /// **'Das hat mit dem Foto nicht geklappt. Bitte versuch es noch einmal.'**
  String get photoFailed;

  /// No description provided for @appointments.
  ///
  /// In de, this message translates to:
  /// **'Termine'**
  String get appointments;

  /// No description provided for @vetAppointments.
  ///
  /// In de, this message translates to:
  /// **'Arzttermine'**
  String get vetAppointments;

  /// No description provided for @addAppointment.
  ///
  /// In de, this message translates to:
  /// **'Termin hinzufügen'**
  String get addAppointment;

  /// No description provided for @editAppointment.
  ///
  /// In de, this message translates to:
  /// **'Termin bearbeiten'**
  String get editAppointment;

  /// No description provided for @noAppointments.
  ///
  /// In de, this message translates to:
  /// **'Keine Termine eingetragen.'**
  String get noAppointments;

  /// No description provided for @noUpcomingAppointments.
  ///
  /// In de, this message translates to:
  /// **'Keine Termine geplant.'**
  String get noUpcomingAppointments;

  /// No description provided for @noAppointmentsOnDay.
  ///
  /// In de, this message translates to:
  /// **'Keine Termine an diesem Tag.'**
  String get noAppointmentsOnDay;

  /// No description provided for @addPetFirst.
  ///
  /// In de, this message translates to:
  /// **'Leg zuerst ein Tier an, dann kannst du Termine eintragen.'**
  String get addPetFirst;

  /// No description provided for @upcoming.
  ///
  /// In de, this message translates to:
  /// **'Bevorstehend'**
  String get upcoming;

  /// No description provided for @past.
  ///
  /// In de, this message translates to:
  /// **'Vergangen'**
  String get past;

  /// No description provided for @hasAppointments.
  ///
  /// In de, this message translates to:
  /// **'mit Termin'**
  String get hasAppointments;

  /// No description provided for @previousMonth.
  ///
  /// In de, this message translates to:
  /// **'Voriger Monat'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In de, this message translates to:
  /// **'Nächster Monat'**
  String get nextMonth;

  /// No description provided for @pet.
  ///
  /// In de, this message translates to:
  /// **'Tier'**
  String get pet;

  /// No description provided for @petRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte wähl ein Tier.'**
  String get petRequired;

  /// No description provided for @reason.
  ///
  /// In de, this message translates to:
  /// **'Grund'**
  String get reason;

  /// No description provided for @reasonRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte gib an, worum es geht.'**
  String get reasonRequired;

  /// No description provided for @date.
  ///
  /// In de, this message translates to:
  /// **'Datum'**
  String get date;

  /// No description provided for @time.
  ///
  /// In de, this message translates to:
  /// **'Uhrzeit'**
  String get time;

  /// No description provided for @notes.
  ///
  /// In de, this message translates to:
  /// **'Notizen'**
  String get notes;

  /// No description provided for @photos.
  ///
  /// In de, this message translates to:
  /// **'Bilder'**
  String get photos;

  /// No description provided for @addPhoto.
  ///
  /// In de, this message translates to:
  /// **'Bild hinzufügen'**
  String get addPhoto;

  /// No description provided for @showPhoto.
  ///
  /// In de, this message translates to:
  /// **'Bild ansehen'**
  String get showPhoto;

  /// No description provided for @photoCount.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, one{1 Bild} other{{count} Bilder}}'**
  String photoCount(int count);

  /// No description provided for @deleteAppointmentMessage.
  ///
  /// In de, this message translates to:
  /// **'Notizen und Bilder werden auch gelöscht. Das lässt sich nicht rückgängig machen.'**
  String get deleteAppointmentMessage;

  /// No description provided for @weatherTheme.
  ///
  /// In de, this message translates to:
  /// **'Design'**
  String get weatherTheme;

  /// No description provided for @chooseTheme.
  ///
  /// In de, this message translates to:
  /// **'Design wählen'**
  String get chooseTheme;

  /// No description provided for @examplePlace.
  ///
  /// In de, this message translates to:
  /// **'Beispielstadt'**
  String get examplePlace;

  /// No description provided for @now.
  ///
  /// In de, this message translates to:
  /// **'Jetzt'**
  String get now;

  /// No description provided for @hourLabel.
  ///
  /// In de, this message translates to:
  /// **'{hour} Uhr'**
  String hourLabel(int hour);

  /// No description provided for @windSpeed.
  ///
  /// In de, this message translates to:
  /// **'{speed} km/h'**
  String windSpeed(int speed);

  /// No description provided for @windDirections.
  ///
  /// In de, this message translates to:
  /// **'N,NO,O,SO,S,SW,W,NW'**
  String get windDirections;

  /// No description provided for @feelsLike.
  ///
  /// In de, this message translates to:
  /// **'Gefühlt {temperature}°'**
  String feelsLike(int temperature);

  /// No description provided for @temperatureRange.
  ///
  /// In de, this message translates to:
  /// **'Höchstens {max}°, mindestens {min}°'**
  String temperatureRange(int max, int min);

  /// No description provided for @themeStandard.
  ///
  /// In de, this message translates to:
  /// **'Standard'**
  String get themeStandard;

  /// No description provided for @themeStandardHint.
  ///
  /// In de, this message translates to:
  /// **'Schlicht, wie der Rest der App'**
  String get themeStandardHint;

  /// No description provided for @themePanorama.
  ///
  /// In de, this message translates to:
  /// **'Panorama'**
  String get themePanorama;

  /// No description provided for @themePanoramaHint.
  ///
  /// In de, this message translates to:
  /// **'Stimmungsbild mit Regen, Wind und Sonne'**
  String get themePanoramaHint;

  /// No description provided for @themeTimeline.
  ///
  /// In de, this message translates to:
  /// **'Tagesverlauf'**
  String get themeTimeline;

  /// No description provided for @themeTimelineHint.
  ///
  /// In de, this message translates to:
  /// **'Temperatur und Wetter der nächsten Stunden'**
  String get themeTimelineHint;

  /// No description provided for @themeCompact.
  ///
  /// In de, this message translates to:
  /// **'Kompakt'**
  String get themeCompact;

  /// No description provided for @themeCompactHint.
  ///
  /// In de, this message translates to:
  /// **'Alle Werte und die nächsten Tage'**
  String get themeCompactHint;

  /// No description provided for @themeMinimal.
  ///
  /// In de, this message translates to:
  /// **'Minimal'**
  String get themeMinimal;

  /// No description provided for @themeMinimalHint.
  ///
  /// In de, this message translates to:
  /// **'Aufgeräumt und dezent'**
  String get themeMinimalHint;

  /// No description provided for @themeAnimated.
  ///
  /// In de, this message translates to:
  /// **'Animation'**
  String get themeAnimated;

  /// No description provided for @themeAnimatedHint.
  ///
  /// In de, this message translates to:
  /// **'Bewegtes Wetter als Illustration'**
  String get themeAnimatedHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
