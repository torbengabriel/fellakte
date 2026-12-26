import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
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

  /// No description provided for @deletePetTitle.
  ///
  /// In de, this message translates to:
  /// **'{name} löschen?'**
  String deletePetTitle(String name);

  /// No description provided for @deletePetMessage.
  ///
  /// In de, this message translates to:
  /// **'Impfpass und Medikamentenplan werden auch gelöscht. Das lässt sich nicht rückgängig machen.'**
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
