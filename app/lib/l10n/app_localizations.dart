import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('de'),
  ];

  /// No description provided for @wasP0.
  ///
  /// In en, this message translates to:
  /// **'  was {p0}'**
  String wasP0(String p0);

  /// No description provided for @andP0FromEverydayMovement.
  ///
  /// In en, this message translates to:
  /// **' and {p0} from everyday movement. '**
  String andP0FromEverydayMovement(String p0);

  /// No description provided for @andP0P1.
  ///
  /// In en, this message translates to:
  /// **' and {p0} {p1}'**
  String andP0P1(String p0, String p1);

  /// No description provided for @atP0.
  ///
  /// In en, this message translates to:
  /// **' at {p0} %'**
  String atP0(String p0);

  /// No description provided for @ofP0.
  ///
  /// In en, this message translates to:
  /// **' of {p0}'**
  String ofP0(String p0);

  /// No description provided for @onP0.
  ///
  /// In en, this message translates to:
  /// **' on {p0}'**
  String onP0(String p0);

  /// No description provided for @p0Bpm.
  ///
  /// In en, this message translates to:
  /// **' {p0} bpm'**
  String p0Bpm(String p0);

  /// No description provided for @syncedP0.
  ///
  /// In en, this message translates to:
  /// **' · synced {p0}'**
  String syncedP0(String p0);

  /// No description provided for @p0.
  ///
  /// In en, this message translates to:
  /// **' · {p0} %'**
  String p0(String p0);

  /// No description provided for @nonDipperAndANightAboveThe.
  ///
  /// In en, this message translates to:
  /// **'\"non-dipper\", and a night above the day is a \"reverse dipper\".'**
  String get nonDipperAndANightAboveThe;

  /// No description provided for @sandWasClosedIsAlwaysOnWhile.
  ///
  /// In en, this message translates to:
  /// **'\"TANS was closed\" is always on while a strap is paired, because without it the strap stops syncing silently.'**
  String get sandWasClosedIsAlwaysOnWhile;

  /// No description provided for @morton201822GPerKg.
  ///
  /// In en, this message translates to:
  /// **'(Morton 2018), 2.2 g per kg while losing fat (Helms 2014). Fat: a quarter of calories, at least '**
  String get morton201822GPerKg;

  /// No description provided for @gotCaught.
  ///
  /// In en, this message translates to:
  /// **'+ Got caught'**
  String get gotCaught;

  /// No description provided for @iGotOne.
  ///
  /// In en, this message translates to:
  /// **'+ I got one'**
  String get iGotOne;

  /// No description provided for @newMove.
  ///
  /// In en, this message translates to:
  /// **'+ New move'**
  String get newMove;

  /// No description provided for @p02.
  ///
  /// In en, this message translates to:
  /// **'+ {p0}'**
  String p02(String p0);

  /// No description provided for @n1Round.
  ///
  /// In en, this message translates to:
  /// **'+1 round'**
  String get n1Round;

  /// No description provided for @n30S.
  ///
  /// In en, this message translates to:
  /// **'+30 s'**
  String get n30S;

  /// No description provided for @p0HTo1H.
  ///
  /// In en, this message translates to:
  /// **'+{p0} / h, to +1 h'**
  String p0HTo1H(String p0);

  /// No description provided for @p0OnLastTime.
  ///
  /// In en, this message translates to:
  /// **'+{p0} on last time'**
  String p0OnLastTime(String p0);

  /// No description provided for @p0OverTarget.
  ///
  /// In en, this message translates to:
  /// **'+{p0} over target'**
  String p0OverTarget(String p0);

  /// No description provided for @p0P1.
  ///
  /// In en, this message translates to:
  /// **'+{p0} × {p1}'**
  String p0P1(String p0, String p1);

  /// No description provided for @lessP0YouNapped.
  ///
  /// In en, this message translates to:
  /// **', less {p0} you napped'**
  String lessP0YouNapped(String p0);

  /// No description provided for @notDownloadedYet.
  ///
  /// In en, this message translates to:
  /// **', not downloaded yet'**
  String get notDownloadedYet;

  /// No description provided for @notMeasured.
  ///
  /// In en, this message translates to:
  /// **', not measured'**
  String get notMeasured;

  /// No description provided for @nothingRecorded.
  ///
  /// In en, this message translates to:
  /// **', nothing recorded'**
  String get nothingRecorded;

  /// No description provided for @partlyMeasured.
  ///
  /// In en, this message translates to:
  /// **', partly measured'**
  String get partlyMeasured;

  /// No description provided for @p0BelowYourDaytimeAverage.
  ///
  /// In en, this message translates to:
  /// **', {p0} % below your daytime average'**
  String p0BelowYourDaytimeAverage(String p0);

  /// No description provided for @p0Bridged.
  ///
  /// In en, this message translates to:
  /// **', {p0} bridged'**
  String p0Bridged(String p0);

  /// No description provided for @kmAtP0Bpm.
  ///
  /// In en, this message translates to:
  /// **'/km at {p0} bpm'**
  String kmAtP0Bpm(String p0);

  /// No description provided for @n0Rest.
  ///
  /// In en, this message translates to:
  /// **'0, rest'**
  String get n0Rest;

  /// No description provided for @n06GPerKgCarbsThe.
  ///
  /// In en, this message translates to:
  /// **'0.6 g per kg. Carbs: the rest.'**
  String get n06GPerKgCarbsThe;

  /// No description provided for @n0824Monday.
  ///
  /// In en, this message translates to:
  /// **'08:24 Monday'**
  String get n0824Monday;

  /// No description provided for @n1Day.
  ///
  /// In en, this message translates to:
  /// **'1 day'**
  String get n1Day;

  /// No description provided for @n1ExerciseTapToStart.
  ///
  /// In en, this message translates to:
  /// **'1 exercise. Tap to start.'**
  String get n1ExerciseTapToStart;

  /// No description provided for @n1Km.
  ///
  /// In en, this message translates to:
  /// **'1 km'**
  String get n1Km;

  /// No description provided for @n1Point.
  ///
  /// In en, this message translates to:
  /// **'1 point'**
  String get n1Point;

  /// No description provided for @n1Pt.
  ///
  /// In en, this message translates to:
  /// **'1 pt'**
  String get n1Pt;

  /// No description provided for @n1Rep.
  ///
  /// In en, this message translates to:
  /// **'1 rep'**
  String get n1Rep;

  /// No description provided for @n1ThingToCheck.
  ///
  /// In en, this message translates to:
  /// **'1 thing to check'**
  String get n1ThingToCheck;

  /// No description provided for @n1Year.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get n1Year;

  /// No description provided for @n1VeryVeryEasy.
  ///
  /// In en, this message translates to:
  /// **'1, very, very easy'**
  String get n1VeryVeryEasy;

  /// No description provided for @n1RepMax.
  ///
  /// In en, this message translates to:
  /// **'1-rep max'**
  String get n1RepMax;

  /// No description provided for @n1PutTheStrapInPairingMode.
  ///
  /// In en, this message translates to:
  /// **'1. Put the strap in pairing mode.\n'**
  String get n1PutTheStrapInPairingMode;

  /// No description provided for @n10Km.
  ///
  /// In en, this message translates to:
  /// **'10 km'**
  String get n10Km;

  /// No description provided for @n10Maximal.
  ///
  /// In en, this message translates to:
  /// **'10, maximal'**
  String get n10Maximal;

  /// No description provided for @n12.
  ///
  /// In en, this message translates to:
  /// **'12 %'**
  String get n12;

  /// No description provided for @n12About3HLeft.
  ///
  /// In en, this message translates to:
  /// **'12 % · about 3 h left'**
  String get n12About3HLeft;

  /// No description provided for @n12Weeks.
  ///
  /// In en, this message translates to:
  /// **'12 weeks'**
  String get n12Weeks;

  /// No description provided for @n165256.
  ///
  /// In en, this message translates to:
  /// **'16.5–25.6 %'**
  String get n165256;

  /// No description provided for @n175Vs204Naive.
  ///
  /// In en, this message translates to:
  /// **'17.5 vs 20.4 naive'**
  String get n175Vs204Naive;

  /// No description provided for @n2H10M.
  ///
  /// In en, this message translates to:
  /// **'2 h 10 m'**
  String get n2H10M;

  /// No description provided for @n2Easy.
  ///
  /// In en, this message translates to:
  /// **'2, easy'**
  String get n2Easy;

  /// No description provided for @n2ComeBackHereTapTheStrap.
  ///
  /// In en, this message translates to:
  /// **'2. Come back here, tap the strap, and accept the Bluetooth Pairing Request.\n\n'**
  String get n2ComeBackHereTapTheStrap;

  /// No description provided for @n234330.
  ///
  /// In en, this message translates to:
  /// **'23.4–33.0 %'**
  String get n234330;

  /// No description provided for @n3Moderate.
  ///
  /// In en, this message translates to:
  /// **'3, moderate'**
  String get n3Moderate;

  /// No description provided for @n30Days.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get n30Days;

  /// No description provided for @n30MinBeforeYourBedtime.
  ///
  /// In en, this message translates to:
  /// **'30 min before your bedtime'**
  String get n30MinBeforeYourBedtime;

  /// No description provided for @n30NightsThroughTheDayItFalls.
  ///
  /// In en, this message translates to:
  /// **'30 nights. Through the day it falls with sleep pressure (two-process model) and with Load, the cost '**
  String get n30NightsThroughTheDayItFalls;

  /// No description provided for @n3002000MsOrMoreThanMax.
  ///
  /// In en, this message translates to:
  /// **'300–2000 ms or more than max(200 ms, 20 %) from the local median); the night is the median of '**
  String get n3002000MsOrMoreThanMax;

  /// No description provided for @n34178Cm764Kg.
  ///
  /// In en, this message translates to:
  /// **'34 · 178 cm · 76.4 kg'**
  String get n34178Cm764Kg;

  /// No description provided for @n4Weeks.
  ///
  /// In en, this message translates to:
  /// **'4 weeks'**
  String get n4Weeks;

  /// No description provided for @n4SomewhatHard.
  ///
  /// In en, this message translates to:
  /// **'4, somewhat hard'**
  String get n4SomewhatHard;

  /// No description provided for @n41.
  ///
  /// In en, this message translates to:
  /// **'41 %'**
  String get n41;

  /// No description provided for @n432562.
  ///
  /// In en, this message translates to:
  /// **'43.2–56.2 %'**
  String get n432562;

  /// No description provided for @n5Km.
  ///
  /// In en, this message translates to:
  /// **'5 km'**
  String get n5Km;

  /// No description provided for @n5Of7Nights.
  ///
  /// In en, this message translates to:
  /// **'5 of 7 nights'**
  String get n5Of7Nights;

  /// No description provided for @n5MinuteRMSSDWindowsRestingHRLowest.
  ///
  /// In en, this message translates to:
  /// **'5-minute RMSSD windows. Resting HR: lowest 30-minute average. Breathing: from the rhythm breathing '**
  String get n5MinuteRMSSDWindowsRestingHRLowest;

  /// No description provided for @n5MinuteSubWindowsThatMustAgree.
  ///
  /// In en, this message translates to:
  /// **'5-minute sub-windows that must agree.'**
  String get n5MinuteSubWindowsThatMustAgree;

  /// No description provided for @n50Range.
  ///
  /// In en, this message translates to:
  /// **'50 % range'**
  String get n50Range;

  /// No description provided for @n6ExercisesAbout22Pts.
  ///
  /// In en, this message translates to:
  /// **'6 exercises · about 22 pts'**
  String get n6ExercisesAbout22Pts;

  /// No description provided for @n6Months.
  ///
  /// In en, this message translates to:
  /// **'6 months'**
  String get n6Months;

  /// No description provided for @n60MinBeforeAPlannedSessionWith.
  ///
  /// In en, this message translates to:
  /// **'60 min before a planned session with a time'**
  String get n60MinBeforeAPlannedSessionWith;

  /// No description provided for @n64.
  ///
  /// In en, this message translates to:
  /// **'64 %'**
  String get n64;

  /// No description provided for @n7H50MOfSleep.
  ///
  /// In en, this message translates to:
  /// **'7 h 50 m of sleep'**
  String get n7H50MOfSleep;

  /// No description provided for @n7NightRollingMean.
  ///
  /// In en, this message translates to:
  /// **'7-night rolling mean'**
  String get n7NightRollingMean;

  /// No description provided for @n753DayPairs.
  ///
  /// In en, this message translates to:
  /// **'753 day pairs'**
  String get n753DayPairs;

  /// No description provided for @n764KgTue.
  ///
  /// In en, this message translates to:
  /// **'76.4 kg · Tue'**
  String get n764KgTue;

  /// No description provided for @n80Range.
  ///
  /// In en, this message translates to:
  /// **'80 % range'**
  String get n80Range;

  /// No description provided for @n9VeryVeryHard.
  ///
  /// In en, this message translates to:
  /// **'9, very, very hard'**
  String get n9VeryVeryHard;

  /// No description provided for @p03.
  ///
  /// In en, this message translates to:
  /// **': {p0}'**
  String p03(String p0);

  /// No description provided for @msg.
  ///
  /// In en, this message translates to:
  /// **'?'**
  String get msg;

  /// No description provided for @motionFrameWithP0SamplesPerAxis.
  ///
  /// In en, this message translates to:
  /// **'[motion] frame with {p0} samples per axis'**
  String motionFrameWithP0SamplesPerAxis(String p0);

  /// No description provided for @aBedtimeWithin30MinOfP0.
  ///
  /// In en, this message translates to:
  /// **'A bedtime within 30 min of {p0} is the biggest gain.'**
  String aBedtimeWithin30MinOfP0(String p0);

  /// No description provided for @aDayMifflinStJeor.
  ///
  /// In en, this message translates to:
  /// **'a day, Mifflin–St Jeor'**
  String get aDayMifflinStJeor;

  /// No description provided for @aFairNight.
  ///
  /// In en, this message translates to:
  /// **'A fair night.'**
  String get aFairNight;

  /// No description provided for @aFewMoreSessionsAndTheTrend.
  ///
  /// In en, this message translates to:
  /// **'A few more sessions and the trend shows.'**
  String get aFewMoreSessionsAndTheTrend;

  /// No description provided for @aFixedCommitment.
  ///
  /// In en, this message translates to:
  /// **'A fixed commitment'**
  String get aFixedCommitment;

  /// No description provided for @aFullNightAndYourBodyIs.
  ///
  /// In en, this message translates to:
  /// **'A full night, and your body is at its normal.'**
  String get aFullNightAndYourBodyIs;

  /// No description provided for @aFullNight.
  ///
  /// In en, this message translates to:
  /// **'A full night.'**
  String get aFullNight;

  /// No description provided for @aHardDay.
  ///
  /// In en, this message translates to:
  /// **'a hard day'**
  String get aHardDay;

  /// No description provided for @aHardDaySleepALittleLonger.
  ///
  /// In en, this message translates to:
  /// **'A hard day: sleep a little longer.'**
  String get aHardDaySleepALittleLonger;

  /// No description provided for @aHeavyWeekPlannedP0HardDays.
  ///
  /// In en, this message translates to:
  /// **'A heavy week planned: {p0} hard days, where you usually do {p1}.'**
  String aHeavyWeekPlannedP0HardDays(String p0, String p1);

  /// No description provided for @aLighterDaySuits.
  ///
  /// In en, this message translates to:
  /// **'A lighter day suits'**
  String get aLighterDaySuits;

  /// No description provided for @aLittleAboveYourNormalOfP0.
  ///
  /// In en, this message translates to:
  /// **'A little above your normal of {p0}: within ordinary night-to-night change.'**
  String aLittleAboveYourNormalOfP0(String p0);

  /// No description provided for @aLittleBelowYourNormalOfP0.
  ///
  /// In en, this message translates to:
  /// **'A little below your normal of {p0}: within ordinary night-to-night change.'**
  String aLittleBelowYourNormalOfP0(String p0);

  /// No description provided for @aLittleHigh.
  ///
  /// In en, this message translates to:
  /// **'A little high'**
  String get aLittleHigh;

  /// No description provided for @aLittleLow.
  ///
  /// In en, this message translates to:
  /// **'A little low'**
  String get aLittleLow;

  /// No description provided for @aLittleShort.
  ///
  /// In en, this message translates to:
  /// **'A little short.'**
  String get aLittleShort;

  /// No description provided for @aNightUnder3HAsleepGives.
  ///
  /// In en, this message translates to:
  /// **'A night under 3 h asleep gives no refill: there is too little sleep to compare with your normal.'**
  String get aNightUnder3HAsleepGives;

  /// No description provided for @aNoteOnLastNight.
  ///
  /// In en, this message translates to:
  /// **'A note on last night'**
  String get aNoteOnLastNight;

  /// No description provided for @aNoteOnToday.
  ///
  /// In en, this message translates to:
  /// **'A note on today'**
  String get aNoteOnToday;

  /// No description provided for @aPlaceWithoutAName.
  ///
  /// In en, this message translates to:
  /// **'A place without a name'**
  String get aPlaceWithoutAName;

  /// No description provided for @aProgramIsAGoalWithIts.
  ///
  /// In en, this message translates to:
  /// **'A program is a goal with its sessions on a schedule: a strength block, a mobility routine, your BJJ '**
  String get aProgramIsAGoalWithIts;

  /// No description provided for @aQuietWeekSoFar.
  ///
  /// In en, this message translates to:
  /// **'A quiet week so far.'**
  String get aQuietWeekSoFar;

  /// No description provided for @aRecordIfYouGetIt.
  ///
  /// In en, this message translates to:
  /// **'a record if you get it'**
  String get aRecordIfYouGetIt;

  /// No description provided for @aSANDProgramFileEGMade.
  ///
  /// In en, this message translates to:
  /// **'A TANS program file, e.g. made from your spreadsheet'**
  String get aSANDProgramFileEGMade;

  /// No description provided for @aSeventhOfThisWeekSDebt.
  ///
  /// In en, this message translates to:
  /// **'A seventh of this week\'s debt'**
  String get aSeventhOfThisWeekSDebt;

  /// No description provided for @aShortNight.
  ///
  /// In en, this message translates to:
  /// **'A short night.'**
  String get aShortNight;

  /// No description provided for @aSteadyStretchAcrossYourSports.
  ///
  /// In en, this message translates to:
  /// **'A steady stretch across your sports.'**
  String get aSteadyStretchAcrossYourSports;

  /// No description provided for @aSteadyStretchUnderTheBar.
  ///
  /// In en, this message translates to:
  /// **'A steady stretch under the bar.'**
  String get aSteadyStretchUnderTheBar;

  /// No description provided for @aStrapOnlyPairsWithANew.
  ///
  /// In en, this message translates to:
  /// **'A strap only pairs with a new phone while it is in pairing mode.\n\n'**
  String get aStrapOnlyPairsWithANew;

  /// No description provided for @aStrapTalksToOneAppAt.
  ///
  /// In en, this message translates to:
  /// **'A strap talks to one app at a time, so close the WHOOP app if it is open.'**
  String get aStrapTalksToOneAppAt;

  /// No description provided for @aTenseDay.
  ///
  /// In en, this message translates to:
  /// **'a tense day'**
  String get aTenseDay;

  /// No description provided for @aToastOffersAtMostTwoActions.
  ///
  /// In en, this message translates to:
  /// **'A toast offers at most two actions'**
  String get aToastOffersAtMostTwoActions;

  /// No description provided for @aUsualMorning.
  ///
  /// In en, this message translates to:
  /// **'A usual morning'**
  String get aUsualMorning;

  /// No description provided for @aP0.
  ///
  /// In en, this message translates to:
  /// **'a {p0}'**
  String aP0(String p0);

  /// No description provided for @aP0Record.
  ///
  /// In en, this message translates to:
  /// **'A {p0} record'**
  String aP0Record(String p0);

  /// No description provided for @aP0P1.
  ///
  /// In en, this message translates to:
  /// **'a {p0} {p1}'**
  String aP0P1(String p0, String p1);

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @about03BatteryAnHour.
  ///
  /// In en, this message translates to:
  /// **'About 0.3 % battery an hour.'**
  String get about03BatteryAnHour;

  /// No description provided for @about2D6HLeft.
  ///
  /// In en, this message translates to:
  /// **'About 2 d 6 h left'**
  String get about2D6HLeft;

  /// No description provided for @aboutYou.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get aboutYou;

  /// No description provided for @aboutYourUsual.
  ///
  /// In en, this message translates to:
  /// **'About your usual'**
  String get aboutYourUsual;

  /// No description provided for @aboutP0.
  ///
  /// In en, this message translates to:
  /// **'about {p0}'**
  String aboutP0(String p0);

  /// No description provided for @aboutP02.
  ///
  /// In en, this message translates to:
  /// **'About {p0}'**
  String aboutP02(String p0);

  /// No description provided for @aboutP0ByBed.
  ///
  /// In en, this message translates to:
  /// **'about {p0} by bed'**
  String aboutP0ByBed(String p0);

  /// No description provided for @aboutP0Left.
  ///
  /// In en, this message translates to:
  /// **'About {p0} left'**
  String aboutP0Left(String p0);

  /// No description provided for @aboutP0LeftPutTheBatteryPack.
  ///
  /// In en, this message translates to:
  /// **'About {p0} left. Put the battery pack on.'**
  String aboutP0LeftPutTheBatteryPack(String p0);

  /// No description provided for @aboutP0OfBatteryLeftNotEnough.
  ///
  /// In en, this message translates to:
  /// **'About {p0} of battery left, not enough for tonight. Put the battery pack on now.'**
  String aboutP0OfBatteryLeftNotEnough(String p0);

  /// No description provided for @aboveTheUsualRange.
  ///
  /// In en, this message translates to:
  /// **'above the usual range'**
  String get aboveTheUsualRange;

  /// No description provided for @aboveYourNormal.
  ///
  /// In en, this message translates to:
  /// **'above your normal'**
  String get aboveYourNormal;

  /// No description provided for @aboveYourNormalOfP0LastNight.
  ///
  /// In en, this message translates to:
  /// **'Above your normal of {p0} last night.'**
  String aboveYourNormalOfP0LastNight(String p0);

  /// No description provided for @academy.
  ///
  /// In en, this message translates to:
  /// **'Academy'**
  String get academy;

  /// No description provided for @acrossP0Nights.
  ///
  /// In en, this message translates to:
  /// **'Across {p0} nights'**
  String acrossP0Nights(String p0);

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @activeMinutes.
  ///
  /// In en, this message translates to:
  /// **'Active minutes'**
  String get activeMinutes;

  /// No description provided for @activeP0.
  ///
  /// In en, this message translates to:
  /// **'Active {p0}'**
  String activeP0(String p0);

  /// No description provided for @activities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get activities;

  /// No description provided for @activitiesStillToConfirmInTheEvening.
  ///
  /// In en, this message translates to:
  /// **'Activities still to confirm in the evening'**
  String get activitiesStillToConfirmInTheEvening;

  /// No description provided for @activitiesAndHeartRateIsUnder30.
  ///
  /// In en, this message translates to:
  /// **'activities, and heart rate is under 30 % of reserve, because movement makes wrist heart-rate variability '**
  String get activitiesAndHeartRateIsUnder30;

  /// No description provided for @activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

  /// No description provided for @activityDetected.
  ///
  /// In en, this message translates to:
  /// **'Activity detected'**
  String get activityDetected;

  /// No description provided for @activityEachAnswerIsComparedWithWhat.
  ///
  /// In en, this message translates to:
  /// **'Activity: each answer is compared with what TANS had guessed at the time. Forecast: each day\'s '**
  String get activityEachAnswerIsComparedWithWhat;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @add30Seconds.
  ///
  /// In en, this message translates to:
  /// **'Add 30 seconds'**
  String get add30Seconds;

  /// No description provided for @addASession.
  ///
  /// In en, this message translates to:
  /// **'Add a session'**
  String get addASession;

  /// No description provided for @addAWeek.
  ///
  /// In en, this message translates to:
  /// **'Add a week'**
  String get addAWeek;

  /// No description provided for @addAnExercise.
  ///
  /// In en, this message translates to:
  /// **'Add an exercise'**
  String get addAnExercise;

  /// No description provided for @addAnItem.
  ///
  /// In en, this message translates to:
  /// **'Add an item'**
  String get addAnItem;

  /// No description provided for @addExercises.
  ///
  /// In en, this message translates to:
  /// **'Add exercises'**
  String get addExercises;

  /// No description provided for @addItInYourBody.
  ///
  /// In en, this message translates to:
  /// **'Add it in your body'**
  String get addItInYourBody;

  /// No description provided for @addRounds.
  ///
  /// In en, this message translates to:
  /// **'Add rounds'**
  String get addRounds;

  /// No description provided for @addSets.
  ///
  /// In en, this message translates to:
  /// **'Add sets'**
  String get addSets;

  /// No description provided for @addYourBody.
  ///
  /// In en, this message translates to:
  /// **'Add your body'**
  String get addYourBody;

  /// No description provided for @addP0.
  ///
  /// In en, this message translates to:
  /// **'Add {p0}'**
  String addP0(String p0);

  /// No description provided for @addP0P1EachSide.
  ///
  /// In en, this message translates to:
  /// **'Add {p0} {p1} each side'**
  String addP0P1EachSide(String p0, String p1);

  /// No description provided for @addOnPlate.
  ///
  /// In en, this message translates to:
  /// **'Add-on plate'**
  String get addOnPlate;

  /// No description provided for @addbutton.
  ///
  /// In en, this message translates to:
  /// **'AddButton'**
  String get addbutton;

  /// No description provided for @addedP0.
  ///
  /// In en, this message translates to:
  /// **'Added {p0}'**
  String addedP0(String p0);

  /// No description provided for @addedP0P1P2P3.
  ///
  /// In en, this message translates to:
  /// **'Added {p0} · {p1}–{p2}{p3}'**
  String addedP0P1P2P3(String p0, String p1, String p2, String p3);

  /// No description provided for @adds.
  ///
  /// In en, this message translates to:
  /// **'Adds'**
  String get adds;

  /// No description provided for @addsToLoadOnly.
  ///
  /// In en, this message translates to:
  /// **'Adds to Load only'**
  String get addsToLoadOnly;

  /// No description provided for @addtile.
  ///
  /// In en, this message translates to:
  /// **'AddTile'**
  String get addtile;

  /// No description provided for @afternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get afternoon;

  /// No description provided for @againstNeed.
  ///
  /// In en, this message translates to:
  /// **'Against need'**
  String get againstNeed;

  /// No description provided for @againstYourNormal.
  ///
  /// In en, this message translates to:
  /// **'Against your normal'**
  String get againstYourNormal;

  /// No description provided for @againstP0.
  ///
  /// In en, this message translates to:
  /// **'Against: {p0}'**
  String againstP0(String p0);

  /// No description provided for @alcohol.
  ///
  /// In en, this message translates to:
  /// **'Alcohol'**
  String get alcohol;

  /// No description provided for @alcoholOrALateCoffee.
  ///
  /// In en, this message translates to:
  /// **'Alcohol or a late coffee?'**
  String get alcoholOrALateCoffee;

  /// No description provided for @alcoholLateCoffee.
  ///
  /// In en, this message translates to:
  /// **'Alcohol, late coffee'**
  String get alcoholLateCoffee;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @allClean.
  ///
  /// In en, this message translates to:
  /// **'all clean'**
  String get allClean;

  /// No description provided for @allDay.
  ///
  /// In en, this message translates to:
  /// **'all day'**
  String get allDay;

  /// No description provided for @allOut.
  ///
  /// In en, this message translates to:
  /// **'All out'**
  String get allOut;

  /// No description provided for @allSetsDoneSwipeOnOrLog.
  ///
  /// In en, this message translates to:
  /// **'All sets done · swipe on, or log an extra'**
  String get allSetsDoneSwipeOnOrLog;

  /// No description provided for @allSubs.
  ///
  /// In en, this message translates to:
  /// **'All subs…'**
  String get allSubs;

  /// No description provided for @allP0FromP1.
  ///
  /// In en, this message translates to:
  /// **'All {p0} from {p1}'**
  String allP0FromP1(String p0, String p1);

  /// No description provided for @allP0Runs.
  ///
  /// In en, this message translates to:
  /// **'All {p0} runs'**
  String allP0Runs(String p0);

  /// No description provided for @allowAlwaysSoVisitsAreNotedIn.
  ///
  /// In en, this message translates to:
  /// **'Allow \"Always\" so visits are noted in the background.'**
  String get allowAlwaysSoVisitsAreNotedIn;

  /// No description provided for @allowAlways.
  ///
  /// In en, this message translates to:
  /// **'Allow Always'**
  String get allowAlways;

  /// No description provided for @alreadyLoggedToday.
  ///
  /// In en, this message translates to:
  /// **'already logged today'**
  String get alreadyLoggedToday;

  /// No description provided for @anEarlyNightPutsItBack.
  ///
  /// In en, this message translates to:
  /// **'An early night puts it back.'**
  String get anEarlyNightPutsItBack;

  /// No description provided for @anEasierDaySuitsLighterTrainingAn.
  ///
  /// In en, this message translates to:
  /// **'An easier day suits: lighter training, an earlier night.'**
  String get anEasierDaySuitsLighterTrainingAn;

  /// No description provided for @anEstimateTheWHOOP40Has.
  ///
  /// In en, this message translates to:
  /// **'An estimate. The WHOOP 4.0 has no beat timestamps, which limits precision'**
  String get anEstimateTheWHOOP40Has;

  /// No description provided for @anEstimateImprovesAsFreeNightsAccumulate.
  ///
  /// In en, this message translates to:
  /// **'An estimate; improves as free nights accumulate'**
  String get anEstimateImprovesAsFreeNightsAccumulate;

  /// No description provided for @ankle.
  ///
  /// In en, this message translates to:
  /// **'Ankle'**
  String get ankle;

  /// No description provided for @answers.
  ///
  /// In en, this message translates to:
  /// **'Answers'**
  String get answers;

  /// No description provided for @any.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get any;

  /// No description provided for @anyActivityBeforeItTimeWithoutData.
  ///
  /// In en, this message translates to:
  /// **'any activity before it. Time without data counts as nothing, so Load is what was measured, not the whole day.'**
  String get anyActivityBeforeItTimeWithoutData;

  /// No description provided for @anyDayOrNight.
  ///
  /// In en, this message translates to:
  /// **'Any day or night'**
  String get anyDayOrNight;

  /// No description provided for @anySport.
  ///
  /// In en, this message translates to:
  /// **'Any sport'**
  String get anySport;

  /// No description provided for @anyTime.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get anyTime;

  /// No description provided for @anythingElse.
  ///
  /// In en, this message translates to:
  /// **'Anything else'**
  String get anythingElse;

  /// No description provided for @anythingMoreTodayDigsIntoTomorrowS.
  ///
  /// In en, this message translates to:
  /// **'Anything more today digs into tomorrow\'s Reserve.'**
  String get anythingMoreTodayDigsIntoTomorrowS;

  /// No description provided for @anythingThatMightShowTonight.
  ///
  /// In en, this message translates to:
  /// **'Anything that might show tonight?'**
  String get anythingThatMightShowTonight;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @apr.
  ///
  /// In en, this message translates to:
  /// **'Apr'**
  String get apr;

  /// No description provided for @april.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get april;

  /// No description provided for @arealineOvernight.
  ///
  /// In en, this message translates to:
  /// **'AreaLine, overnight'**
  String get arealineOvernight;

  /// No description provided for @armbar.
  ///
  /// In en, this message translates to:
  /// **'Armbar'**
  String get armbar;

  /// No description provided for @arms.
  ///
  /// In en, this message translates to:
  /// **'Arms'**
  String get arms;

  /// No description provided for @asMeasuredByTheOtherAppNot.
  ///
  /// In en, this message translates to:
  /// **'As measured by the other app; not checked against TANS'**
  String get asMeasuredByTheOtherAppNot;

  /// No description provided for @asSoonAsYouCan.
  ///
  /// In en, this message translates to:
  /// **'as soon as you can'**
  String get asSoonAsYouCan;

  /// No description provided for @asleep.
  ///
  /// In en, this message translates to:
  /// **'Asleep'**
  String get asleep;

  /// No description provided for @asleepP0P1ThanUsualAtP2.
  ///
  /// In en, this message translates to:
  /// **'Asleep {p0} {p1} than usual, at {p2}.'**
  String asleepP0P1ThanUsualAtP2(String p0, String p1, String p2);

  /// No description provided for @asleepReserveFillsBackUp.
  ///
  /// In en, this message translates to:
  /// **'Asleep. Reserve fills back up.'**
  String get asleepReserveFillsBackUp;

  /// No description provided for @at3OnYourWristNotCharging.
  ///
  /// In en, this message translates to:
  /// **'At 3 %, on your wrist, not charging.'**
  String get at3OnYourWristNotCharging;

  /// No description provided for @at64OnYourWristNotCharging.
  ///
  /// In en, this message translates to:
  /// **'At 64 %, on your wrist, not charging.'**
  String get at64OnYourWristNotCharging;

  /// No description provided for @atLeastThisMuchPartOfToday.
  ///
  /// In en, this message translates to:
  /// **'At least this much: part of today has no data'**
  String get atLeastThisMuchPartOfToday;

  /// No description provided for @atTheRecentRate.
  ///
  /// In en, this message translates to:
  /// **'at the recent rate'**
  String get atTheRecentRate;

  /// No description provided for @atTheSameHeartRateYouNow.
  ///
  /// In en, this message translates to:
  /// **'At the same heart rate you now run {p0} s/km faster. Your easy base is growing.'**
  String atTheSameHeartRateYouNow(String p0);

  /// No description provided for @atThisPaceYouReachP0By.
  ///
  /// In en, this message translates to:
  /// **'at this pace you reach {p0} by {p1}. '**
  String atThisPaceYouReachP0By(String p0, String p1);

  /// No description provided for @atP02.
  ///
  /// In en, this message translates to:
  /// **'at {p0}'**
  String atP02(String p0);

  /// No description provided for @atP03.
  ///
  /// In en, this message translates to:
  /// **'At {p0} %'**
  String atP03(String p0);

  /// No description provided for @atP0IfTheRestStaysEasy.
  ///
  /// In en, this message translates to:
  /// **'at {p0}, if the rest stays easy'**
  String atP0IfTheRestStaysEasy(String p0);

  /// No description provided for @ateStressAgainstYourOwnNotesOnce.
  ///
  /// In en, this message translates to:
  /// **'ate. Stress: against your own notes once the journal exists.'**
  String get ateStressAgainstYourOwnNotesOnce;

  /// No description provided for @aug.
  ///
  /// In en, this message translates to:
  /// **'Aug'**
  String get aug;

  /// No description provided for @august.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get august;

  /// No description provided for @average.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get average;

  /// No description provided for @averageMiss.
  ///
  /// In en, this message translates to:
  /// **'Average miss'**
  String get averageMiss;

  /// No description provided for @averageOf4MeasuredDays.
  ///
  /// In en, this message translates to:
  /// **'Average of 4 measured days'**
  String get averageOf4MeasuredDays;

  /// No description provided for @averagePace.
  ///
  /// In en, this message translates to:
  /// **'Average pace'**
  String get averagePace;

  /// No description provided for @averageSpeed.
  ///
  /// In en, this message translates to:
  /// **'Average speed'**
  String get averageSpeed;

  /// No description provided for @averageP0BpmOrLowerOnThe.
  ///
  /// In en, this message translates to:
  /// **'Average {p0} bpm or lower on the same rounds'**
  String averageP0BpmOrLowerOnThe(String p0);

  /// No description provided for @avgBpmBeatP0.
  ///
  /// In en, this message translates to:
  /// **'avg bpm · beat {p0}'**
  String avgBpmBeatP0(String p0);

  /// No description provided for @awake.
  ///
  /// In en, this message translates to:
  /// **'Awake'**
  String get awake;

  /// No description provided for @awakeInsideIt.
  ///
  /// In en, this message translates to:
  /// **'Awake inside it'**
  String get awakeInsideIt;

  /// No description provided for @awakeValueADipOf10Or.
  ///
  /// In en, this message translates to:
  /// **'awake value. A dip of 10 % or more is the usual healthy pattern (\"dipper\"); under 10 % is a '**
  String get awakeValueADipOf10Or;

  /// No description provided for @awakenings2Min.
  ///
  /// In en, this message translates to:
  /// **'Awakenings ≥ 2 min'**
  String get awakenings2Min;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @backOnRoute.
  ///
  /// In en, this message translates to:
  /// **'Back on route.'**
  String get backOnRoute;

  /// No description provided for @backTake.
  ///
  /// In en, this message translates to:
  /// **'Back take'**
  String get backTake;

  /// No description provided for @backToUpperA24Min.
  ///
  /// In en, this message translates to:
  /// **'Back to Upper A · 24 min'**
  String get backToUpperA24Min;

  /// No description provided for @backToP0P1.
  ///
  /// In en, this message translates to:
  /// **'Back to {p0} · {p1}'**
  String backToP0P1(String p0, String p1);

  /// No description provided for @backTestErrorMAE.
  ///
  /// In en, this message translates to:
  /// **'Back-test error (MAE)'**
  String get backTestErrorMAE;

  /// No description provided for @backcard.
  ///
  /// In en, this message translates to:
  /// **'BackCard'**
  String get backcard;

  /// No description provided for @baevskyChernikova2017FirstbeatStillnessRuleDocs.
  ///
  /// In en, this message translates to:
  /// **'Baevsky & Chernikova 2017; Firstbeat stillness rule; docs/metrics/50-stress.md'**
  String get baevskyChernikova2017FirstbeatStillnessRuleDocs;

  /// No description provided for @band.
  ///
  /// In en, this message translates to:
  /// **'Band'**
  String get band;

  /// No description provided for @banister1991DocsMetrics30SleepLoad.
  ///
  /// In en, this message translates to:
  /// **'Banister 1991. docs/metrics/30-sleep-load-reserve.md'**
  String get banister1991DocsMetrics30SleepLoad;

  /// No description provided for @banister1991Foster2001ACSM11thEd.
  ///
  /// In en, this message translates to:
  /// **'Banister 1991; Foster 2001; ACSM 11th ed.; docs/metrics/30, 41'**
  String get banister1991Foster2001ACSM11thEd;

  /// No description provided for @barP0P1.
  ///
  /// In en, this message translates to:
  /// **'Bar {p0} {p1}'**
  String barP0P1(String p0, String p1);

  /// No description provided for @barTheLast4WeeksTickThe.
  ///
  /// In en, this message translates to:
  /// **'Bar: the last 4 weeks. Tick: the 8 weeks before.'**
  String get barTheLast4WeeksTickThe;

  /// No description provided for @basedOn.
  ///
  /// In en, this message translates to:
  /// **'Based on'**
  String get basedOn;

  /// No description provided for @baselineNights.
  ///
  /// In en, this message translates to:
  /// **'Baseline nights'**
  String get baselineNights;

  /// No description provided for @battery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get battery;

  /// No description provided for @batteryLow.
  ///
  /// In en, this message translates to:
  /// **'Battery low'**
  String get batteryLow;

  /// No description provided for @batteryPack.
  ///
  /// In en, this message translates to:
  /// **'Battery pack'**
  String get batteryPack;

  /// No description provided for @batteryring.
  ///
  /// In en, this message translates to:
  /// **'BatteryRing'**
  String get batteryring;

  /// No description provided for @beatToBeat.
  ///
  /// In en, this message translates to:
  /// **'Beat to beat'**
  String get beatToBeat;

  /// No description provided for @beatP0.
  ///
  /// In en, this message translates to:
  /// **'beat {p0}'**
  String beatP0(String p0);

  /// No description provided for @beatsKept.
  ///
  /// In en, this message translates to:
  /// **'Beats kept'**
  String get beatsKept;

  /// No description provided for @bedtime.
  ///
  /// In en, this message translates to:
  /// **'Bedtime'**
  String get bedtime;

  /// No description provided for @bedtimeIsTheLooseEndItVaries.
  ///
  /// In en, this message translates to:
  /// **'Bedtime is the loose end: it varies by ± {p0} min, waking by ± {p1} min.'**
  String bedtimeIsTheLooseEndItVaries(String p0, String p1);

  /// No description provided for @bedtimeMovesAboutP0Min.
  ///
  /// In en, this message translates to:
  /// **'bedtime moves about {p0} min'**
  String bedtimeMovesAboutP0Min(String p0);

  /// No description provided for @bedtimeSpreadSD.
  ///
  /// In en, this message translates to:
  /// **'Bedtime spread (SD)'**
  String get bedtimeSpreadSD;

  /// No description provided for @beforeYouUsuallyWake.
  ///
  /// In en, this message translates to:
  /// **'before you usually wake'**
  String get beforeYouUsuallyWake;

  /// No description provided for @beingAwake.
  ///
  /// In en, this message translates to:
  /// **'Being awake'**
  String get beingAwake;

  /// No description provided for @beingAwakeHasUsedP0SoFar.
  ///
  /// In en, this message translates to:
  /// **'Being awake has used {p0} so far and activity {p1}; '**
  String beingAwakeHasUsedP0SoFar(String p0, String p1);

  /// No description provided for @beingFixed.
  ///
  /// In en, this message translates to:
  /// **'being fixed'**
  String get beingFixed;

  /// No description provided for @belowTheUsualRange.
  ///
  /// In en, this message translates to:
  /// **'below the usual range'**
  String get belowTheUsualRange;

  /// No description provided for @belowYourNormal.
  ///
  /// In en, this message translates to:
  /// **'below your normal'**
  String get belowYourNormal;

  /// No description provided for @belowYourNormalOfP0LastNight.
  ///
  /// In en, this message translates to:
  /// **'Below your normal of {p0} last night.'**
  String belowYourNormalOfP0LastNight(String p0);

  /// No description provided for @beltAndJournal.
  ///
  /// In en, this message translates to:
  /// **'Belt and journal'**
  String get beltAndJournal;

  /// No description provided for @benDovEtAl2007ArchIntern.
  ///
  /// In en, this message translates to:
  /// **'Ben-Dov et al. 2007, Arch Intern Med 167:2116 (blunted night heart-rate dip); docs/metrics/21-sleep-details.md'**
  String get benDovEtAl2007ArchIntern;

  /// No description provided for @best15Km.
  ///
  /// In en, this message translates to:
  /// **'Best 1.5 km'**
  String get best15Km;

  /// No description provided for @best5Km.
  ///
  /// In en, this message translates to:
  /// **'Best 5 km'**
  String get best5Km;

  /// No description provided for @bestAt135And8.
  ///
  /// In en, this message translates to:
  /// **'Best at 1, 3, 5 and 8 reps'**
  String get bestAt135And8;

  /// No description provided for @bestEfforts.
  ///
  /// In en, this message translates to:
  /// **'Best efforts'**
  String get bestEfforts;

  /// No description provided for @bestEstimatedOneRepMaxFromP0.
  ///
  /// In en, this message translates to:
  /// **'Best estimated one-rep max from {p0} working sets.'**
  String bestEstimatedOneRepMaxFromP0(String p0);

  /// No description provided for @betterThanLastTime.
  ///
  /// In en, this message translates to:
  /// **'Better than last time'**
  String get betterThanLastTime;

  /// No description provided for @birthYear.
  ///
  /// In en, this message translates to:
  /// **'Birth year'**
  String get birthYear;

  /// No description provided for @bjjDeadlineFiredP0MsLate.
  ///
  /// In en, this message translates to:
  /// **'BJJ deadline fired {p0} ms late'**
  String bjjDeadlineFiredP0MsLate(String p0);

  /// No description provided for @black.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get black;

  /// No description provided for @blue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get blue;

  /// No description provided for @body.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get body;

  /// No description provided for @bodyOnly.
  ///
  /// In en, this message translates to:
  /// **'body only'**
  String get bodyOnly;

  /// No description provided for @boutsSpreadsAreStandardDeviationsOfBedtime.
  ///
  /// In en, this message translates to:
  /// **'bouts; spreads are standard deviations of bedtime and wake time.'**
  String get boutsSpreadsAreStandardDeviationsOfBedtime;

  /// No description provided for @bpmAvg.
  ///
  /// In en, this message translates to:
  /// **'bpm avg'**
  String get bpmAvg;

  /// No description provided for @bpmFor5Min.
  ///
  /// In en, this message translates to:
  /// **'bpm for 5 min'**
  String get bpmFor5Min;

  /// No description provided for @bpmIn1Min.
  ///
  /// In en, this message translates to:
  /// **'bpm in 1 min'**
  String get bpmIn1Min;

  /// No description provided for @bpmNow.
  ///
  /// In en, this message translates to:
  /// **'bpm now'**
  String get bpmNow;

  /// No description provided for @bpmNowP0.
  ///
  /// In en, this message translates to:
  /// **'bpm now, {p0}'**
  String bpmNowP0(String p0);

  /// No description provided for @breathing.
  ///
  /// In en, this message translates to:
  /// **'Breathing'**
  String get breathing;

  /// No description provided for @breathing1MinOrMoreAboveUsual.
  ///
  /// In en, this message translates to:
  /// **'Breathing 1 /min or more above usual for 2 nights: worth watching for illness.'**
  String get breathing1MinOrMoreAboveUsual;

  /// No description provided for @breathingModulatesTheIntervalBetweenHeartbeatsRe.
  ///
  /// In en, this message translates to:
  /// **'Breathing modulates the interval between heartbeats (respiratory sinus arrhythmia). The '**
  String get breathingModulatesTheIntervalBetweenHeartbeatsRe;

  /// No description provided for @breathingRate.
  ///
  /// In en, this message translates to:
  /// **'Breathing rate'**
  String get breathingRate;

  /// No description provided for @breathingRateIsThePeakOfThat.
  ///
  /// In en, this message translates to:
  /// **'breathing rate is the peak of that rhythm in a Lomb–Scargle spectrum of the beat series, from '**
  String get breathingRateIsThePeakOfThat;

  /// No description provided for @bringYourHistory.
  ///
  /// In en, this message translates to:
  /// **'Bring your history'**
  String get bringYourHistory;

  /// No description provided for @bringYourPhoneNearItIfSAND.
  ///
  /// In en, this message translates to:
  /// **'Bring your phone near it. If TANS was closed, it reconnects now that it is open.'**
  String get bringYourPhoneNearItIfSAND;

  /// No description provided for @brown.
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get brown;

  /// No description provided for @bulletstrip.
  ///
  /// In en, this message translates to:
  /// **'BulletStrip'**
  String get bulletstrip;

  /// No description provided for @burned.
  ///
  /// In en, this message translates to:
  /// **'Burned'**
  String get burned;

  /// No description provided for @burnedSoFar.
  ///
  /// In en, this message translates to:
  /// **'Burned so far'**
  String get burnedSoFar;

  /// No description provided for @byBedtime.
  ///
  /// In en, this message translates to:
  /// **'By bedtime'**
  String get byBedtime;

  /// No description provided for @bySport.
  ///
  /// In en, this message translates to:
  /// **'By sport'**
  String get bySport;

  /// No description provided for @cadence.
  ///
  /// In en, this message translates to:
  /// **'Cadence'**
  String get cadence;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @calm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get calm;

  /// No description provided for @calmOrStressed.
  ///
  /// In en, this message translates to:
  /// **'calm or stressed.'**
  String get calmOrStressed;

  /// No description provided for @calmerThanP0OfYourLastP1.
  ///
  /// In en, this message translates to:
  /// **'Calmer than {p0} of your last {p1} days.'**
  String calmerThanP0OfYourLastP1(String p0, String p1);

  /// No description provided for @caloriesAppearOnceAllFourAreFilled.
  ///
  /// In en, this message translates to:
  /// **'Calories appear once all four are filled in.'**
  String get caloriesAppearOnceAllFourAreFilled;

  /// No description provided for @caloriesCheckedOnceFoodAndWeightAre.
  ///
  /// In en, this message translates to:
  /// **'Calories: checked once food and weight are logged for 2–3 weeks, from the change in weight against what you '**
  String get caloriesCheckedOnceFoodAndWeightAre;

  /// No description provided for @caloriesWhatYouBurnTodayMeasuredSo.
  ///
  /// In en, this message translates to:
  /// **'Calories: what you burn today, measured so far plus resting burn to midnight. Lose fat takes 0.5 % of '**
  String get caloriesWhatYouBurnTodayMeasuredSo;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @carbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get carbs;

  /// No description provided for @caughtIn.
  ///
  /// In en, this message translates to:
  /// **'Caught in'**
  String get caughtIn;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @changeGoal.
  ///
  /// In en, this message translates to:
  /// **'Change goal'**
  String get changeGoal;

  /// No description provided for @changeIt.
  ///
  /// In en, this message translates to:
  /// **'Change it'**
  String get changeIt;

  /// No description provided for @changeWhatItWas.
  ///
  /// In en, this message translates to:
  /// **'Change what it was'**
  String get changeWhatItWas;

  /// No description provided for @chargeBeforeBed.
  ///
  /// In en, this message translates to:
  /// **'Charge before bed'**
  String get chargeBeforeBed;

  /// No description provided for @chargeItBeforeBed.
  ///
  /// In en, this message translates to:
  /// **'Charge it before bed.'**
  String get chargeItBeforeBed;

  /// No description provided for @chargeYourStrapBeforeBed.
  ///
  /// In en, this message translates to:
  /// **'Charge your strap before bed'**
  String get chargeYourStrapBeforeBed;

  /// No description provided for @charging.
  ///
  /// In en, this message translates to:
  /// **'Charging'**
  String get charging;

  /// No description provided for @charging64.
  ///
  /// In en, this message translates to:
  /// **'Charging · 64 %'**
  String get charging64;

  /// No description provided for @chargingP0.
  ///
  /// In en, this message translates to:
  /// **'Charging · {p0} %'**
  String chargingP0(String p0);

  /// No description provided for @charltonEtAl2016Lomb1976Docs.
  ///
  /// In en, this message translates to:
  /// **'Charlton et al. 2016; Lomb 1976; docs/metrics/21-sleep-details.md'**
  String get charltonEtAl2016Lomb1976Docs;

  /// No description provided for @checkedFromTheSecondDayWithA.
  ///
  /// In en, this message translates to:
  /// **'Checked from the second day with a forecast and a following morning.'**
  String get checkedFromTheSecondDayWithA;

  /// No description provided for @chest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get chest;

  /// No description provided for @chooseAGPXFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a GPX file'**
  String get chooseAGPXFile;

  /// No description provided for @chooseASANDProgramFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a TANS program file'**
  String get chooseASANDProgramFile;

  /// No description provided for @classesOrMatchesYouAttendPlannedAround.
  ///
  /// In en, this message translates to:
  /// **'Classes or matches you attend: planned around, counted in Load'**
  String get classesOrMatchesYouAttendPlannedAround;

  /// No description provided for @classesYouLogHereBuildYourMat.
  ///
  /// In en, this message translates to:
  /// **'Classes you log here build your mat hours, rounds, tags and hardest sessions.'**
  String get classesYouLogHereBuildYourMat;

  /// No description provided for @classesSeveralCanRunAtOnceAnd.
  ///
  /// In en, this message translates to:
  /// **'classes. Several can run at once, and they share one week.'**
  String get classesSeveralCanRunAtOnceAnd;

  /// No description provided for @cleanHRVWindows.
  ///
  /// In en, this message translates to:
  /// **'Clean HRV windows'**
  String get cleanHRVWindows;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @climb.
  ///
  /// In en, this message translates to:
  /// **'Climb'**
  String get climb;

  /// No description provided for @clock5S.
  ///
  /// In en, this message translates to:
  /// **'Clock +5 s'**
  String get clock5S;

  /// No description provided for @clock5S2.
  ///
  /// In en, this message translates to:
  /// **'Clock −5 s'**
  String get clock5S2;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @closeBy.
  ///
  /// In en, this message translates to:
  /// **'Close by'**
  String get closeBy;

  /// No description provided for @closeTheWHOOPAppTooSinceIt.
  ///
  /// In en, this message translates to:
  /// **'Close the WHOOP app too, since it may still hold the strap.'**
  String get closeTheWHOOPAppTooSinceIt;

  /// No description provided for @closeToYourNormal.
  ///
  /// In en, this message translates to:
  /// **'close to your normal'**
  String get closeToYourNormal;

  /// No description provided for @coachingTipShownWhileYouDoIt.
  ///
  /// In en, this message translates to:
  /// **'Coaching tip, shown while you do it (optional)'**
  String get coachingTipShownWhileYouDoIt;

  /// No description provided for @compare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compare;

  /// No description provided for @compareTheReferenceIsTheMedianHeart.
  ///
  /// In en, this message translates to:
  /// **'compare. The reference is the median heart rate of your easy minutes over 12 weeks, rounded to 5 bpm. A run counts only '**
  String get compareTheReferenceIsTheMedianHeart;

  /// No description provided for @comparedWithTheLast14Days.
  ///
  /// In en, this message translates to:
  /// **'Compared with the last 14 days'**
  String get comparedWithTheLast14Days;

  /// No description provided for @comparedWithYourNormal.
  ///
  /// In en, this message translates to:
  /// **'Compared with your normal'**
  String get comparedWithYourNormal;

  /// No description provided for @completeCaloriesAreNowCalculated.
  ///
  /// In en, this message translates to:
  /// **'Complete. Calories are now calculated.'**
  String get completeCaloriesAreNowCalculated;

  /// No description provided for @composite.
  ///
  /// In en, this message translates to:
  /// **'Composite'**
  String get composite;

  /// No description provided for @composite06ZLnRMSSD0.
  ///
  /// In en, this message translates to:
  /// **'Composite = 0.6 × z(ln RMSSD) − 0.3 × z(resting HR) − 0.1 × max(0, z(breathing)), each against '**
  String get composite06ZLnRMSSD0;

  /// No description provided for @confidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence'**
  String get confidence;

  /// No description provided for @confidencePerNightInTheTable.
  ///
  /// In en, this message translates to:
  /// **'Confidence per night in the table'**
  String get confidencePerNightInTheTable;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @confirmAP0MinActivityP1.
  ///
  /// In en, this message translates to:
  /// **'Confirm a {p0} min activity · {p1}'**
  String confirmAP0MinActivityP1(String p0, String p1);

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @connectFromThePhoneApp.
  ///
  /// In en, this message translates to:
  /// **'Connect from the phone app.'**
  String get connectFromThePhoneApp;

  /// No description provided for @connectNow.
  ///
  /// In en, this message translates to:
  /// **'Connect now'**
  String get connectNow;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @consistencyEveryNumber.
  ///
  /// In en, this message translates to:
  /// **'Consistency: every number'**
  String get consistencyEveryNumber;

  /// No description provided for @core.
  ///
  /// In en, this message translates to:
  /// **'Core'**
  String get core;

  /// No description provided for @costNotMeasured.
  ///
  /// In en, this message translates to:
  /// **'cost not measured'**
  String get costNotMeasured;

  /// No description provided for @costP0Reserve.
  ///
  /// In en, this message translates to:
  /// **'cost {p0} Reserve'**
  String costP0Reserve(String p0);

  /// No description provided for @couldnTExportTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export. Try again.'**
  String get couldnTExportTryAgain;

  /// No description provided for @couldnTReadThatFile.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read that file.'**
  String get couldnTReadThatFile;

  /// No description provided for @couldnTReadThoseFilesPickThe.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read those files. Pick the WHOOP CSVs or NOOP\'s export zip.'**
  String get couldnTReadThoseFilesPickThe;

  /// No description provided for @couldnTRestoreThatExport.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore that export.'**
  String get couldnTRestoreThatExport;

  /// No description provided for @couldnTRestoreYourCurrentDataIs.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore. Your current data is unchanged.'**
  String get couldnTRestoreYourCurrentDataIs;

  /// No description provided for @counts.
  ///
  /// In en, this message translates to:
  /// **'Counts'**
  String get counts;

  /// No description provided for @countsAsTraining.
  ///
  /// In en, this message translates to:
  /// **'Counts as training'**
  String get countsAsTraining;

  /// No description provided for @coverage.
  ///
  /// In en, this message translates to:
  /// **'Coverage'**
  String get coverage;

  /// No description provided for @cutShort.
  ///
  /// In en, this message translates to:
  /// **'cut short'**
  String get cutShort;

  /// No description provided for @cutShortSharesAreOfTheP0.
  ///
  /// In en, this message translates to:
  /// **'Cut short: shares are of the {p0} measured'**
  String cutShortSharesAreOfTheP0(String p0);

  /// No description provided for @cvOfLnRMSSDP0Nights.
  ///
  /// In en, this message translates to:
  /// **'CV of ln RMSSD, {p0} nights'**
  String cvOfLnRMSSDP0Nights(String p0);

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @dashP0.
  ///
  /// In en, this message translates to:
  /// **'dash {p0}'**
  String dashP0(String p0);

  /// No description provided for @dashboardCards.
  ///
  /// In en, this message translates to:
  /// **'Dashboard cards'**
  String get dashboardCards;

  /// No description provided for @data.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get data;

  /// No description provided for @daycolumnsAWeek.
  ///
  /// In en, this message translates to:
  /// **'DayColumns, a week'**
  String get daycolumnsAWeek;

  /// No description provided for @daymark.
  ///
  /// In en, this message translates to:
  /// **'DayMark'**
  String get daymark;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;

  /// No description provided for @daysFromSANDSFirstNightOn.
  ///
  /// In en, this message translates to:
  /// **'Days from TANS\'s first night on are left out, so a day never has two apps\' values. Each card is '**
  String get daysFromSANDSFirstNightOn;

  /// No description provided for @dayswitcherAndTheCalendar.
  ///
  /// In en, this message translates to:
  /// **'DaySwitcher and the calendar'**
  String get dayswitcherAndTheCalendar;

  /// No description provided for @debtNetOfTheLast7Nights.
  ///
  /// In en, this message translates to:
  /// **'Debt, net of the last 7 nights'**
  String get debtNetOfTheLast7Nights;

  /// No description provided for @dec.
  ///
  /// In en, this message translates to:
  /// **'Dec'**
  String get dec;

  /// No description provided for @december.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get december;

  /// No description provided for @decoupling.
  ///
  /// In en, this message translates to:
  /// **'Decoupling'**
  String get decoupling;

  /// No description provided for @deep.
  ///
  /// In en, this message translates to:
  /// **'Deep'**
  String get deep;

  /// No description provided for @deepSleepCameLateItUsuallyLeads.
  ///
  /// In en, this message translates to:
  /// **'Deep sleep came late; it usually leads the night.'**
  String get deepSleepCameLateItUsuallyLeads;

  /// No description provided for @defaultNeed.
  ///
  /// In en, this message translates to:
  /// **'Default need'**
  String get defaultNeed;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteProgram.
  ///
  /// In en, this message translates to:
  /// **'Delete program'**
  String get deleteProgram;

  /// No description provided for @deleteSession.
  ///
  /// In en, this message translates to:
  /// **'Delete session'**
  String get deleteSession;

  /// No description provided for @deloadEvery0Never.
  ///
  /// In en, this message translates to:
  /// **'Deload every (0 = never)'**
  String get deloadEvery0Never;

  /// No description provided for @deviationsOnTheLogScale.
  ///
  /// In en, this message translates to:
  /// **'deviations on the log scale.'**
  String get deviationsOnTheLogScale;

  /// No description provided for @device.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get device;

  /// No description provided for @dip.
  ///
  /// In en, this message translates to:
  /// **'Dip'**
  String get dip;

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @diskIsFull.
  ///
  /// In en, this message translates to:
  /// **'disk is full'**
  String get diskIsFull;

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// No description provided for @distributionSeilerFoundInEnduranceAthletes.
  ///
  /// In en, this message translates to:
  /// **'distribution Seiler found in endurance athletes.'**
  String get distributionSeilerFoundInEnduranceAthletes;

  /// No description provided for @doItLaterOrSkipIt.
  ///
  /// In en, this message translates to:
  /// **'Do it later, or skip it?'**
  String get doItLaterOrSkipIt;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @doneAboutP0.
  ///
  /// In en, this message translates to:
  /// **'done about {p0}'**
  String doneAboutP0(String p0);

  /// No description provided for @doneEarlier.
  ///
  /// In en, this message translates to:
  /// **'Done earlier'**
  String get doneEarlier;

  /// No description provided for @doneForTheWeek.
  ///
  /// In en, this message translates to:
  /// **'Done for the week'**
  String get doneForTheWeek;

  /// No description provided for @dotsEachSetLogged.
  ///
  /// In en, this message translates to:
  /// **'dots: each set logged'**
  String get dotsEachSetLogged;

  /// No description provided for @down01Kg.
  ///
  /// In en, this message translates to:
  /// **'Down 0.1 kg'**
  String get down01Kg;

  /// No description provided for @downP0FromYourBest.
  ///
  /// In en, this message translates to:
  /// **'Down {p0} from your best.'**
  String downP0FromYourBest(String p0);

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @downloadFromYourStrapStalled.
  ///
  /// In en, this message translates to:
  /// **'Download from your strap stalled'**
  String get downloadFromYourStrapStalled;

  /// No description provided for @downloadNow.
  ///
  /// In en, this message translates to:
  /// **'Download now'**
  String get downloadNow;

  /// No description provided for @downloadStalled.
  ///
  /// In en, this message translates to:
  /// **'Download stalled'**
  String get downloadStalled;

  /// No description provided for @downloadP0P1P2S.
  ///
  /// In en, this message translates to:
  /// **'download {p0} – {p1}, {p2} s'**
  String downloadP0P1P2S(String p0, String p1, String p2);

  /// No description provided for @downloadedP0.
  ///
  /// In en, this message translates to:
  /// **'Downloaded {p0} %'**
  String downloadedP0(String p0);

  /// No description provided for @downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get downloading;

  /// No description provided for @downloadingFromYourStrap.
  ///
  /// In en, this message translates to:
  /// **'Downloading from your strap'**
  String get downloadingFromYourStrap;

  /// No description provided for @downloadingWhatItStoredPullDownTo.
  ///
  /// In en, this message translates to:
  /// **'Downloading what it stored. Pull down to check on it.'**
  String get downloadingWhatItStoredPullDownTo;

  /// No description provided for @downloading6Of14H.
  ///
  /// In en, this message translates to:
  /// **'Downloading · 6 of 14 h'**
  String get downloading6Of14H;

  /// No description provided for @downloadingP0S.
  ///
  /// In en, this message translates to:
  /// **'Downloading… {p0} s'**
  String downloadingP0S(String p0);

  /// No description provided for @drawn.
  ///
  /// In en, this message translates to:
  /// **'Drawn'**
  String get drawn;

  /// No description provided for @drilling.
  ///
  /// In en, this message translates to:
  /// **'Drilling'**
  String get drilling;

  /// No description provided for @dropAfterARound.
  ///
  /// In en, this message translates to:
  /// **'Drop after a round'**
  String get dropAfterARound;

  /// No description provided for @dropInTheMinuteAfter.
  ///
  /// In en, this message translates to:
  /// **'Drop in the minute after'**
  String get dropInTheMinuteAfter;

  /// No description provided for @dropP0BpmInTheMinuteAfter.
  ///
  /// In en, this message translates to:
  /// **'Drop {p0} bpm in the minute after'**
  String dropP0BpmInTheMinuteAfter(String p0);

  /// No description provided for @dumbbellP0P1.
  ///
  /// In en, this message translates to:
  /// **'Dumbbell {p0} {p1}'**
  String dumbbellP0P1(String p0, String p1);

  /// No description provided for @dumbbells.
  ///
  /// In en, this message translates to:
  /// **'Dumbbells'**
  String get dumbbells;

  /// No description provided for @dumbbellsGoUpBy.
  ///
  /// In en, this message translates to:
  /// **'Dumbbells go up by'**
  String get dumbbellsGoUpBy;

  /// No description provided for @duplicateProgram.
  ///
  /// In en, this message translates to:
  /// **'Duplicate program'**
  String get duplicateProgram;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @eZCurlBar.
  ///
  /// In en, this message translates to:
  /// **'e-z curl bar'**
  String get eZCurlBar;

  /// No description provided for @eGCultIndiranagar.
  ///
  /// In en, this message translates to:
  /// **'e.g. Cult Indiranagar'**
  String get eGCultIndiranagar;

  /// No description provided for @eGDrillingSparringRounds5Km.
  ///
  /// In en, this message translates to:
  /// **'e.g. Drilling, Sparring rounds, 5 km easy, Hip mobility flow'**
  String get eGDrillingSparringRounds5Km;

  /// No description provided for @eGLowerStrengthExplosiveGiClass.
  ///
  /// In en, this message translates to:
  /// **'e.g. Lower strength, Explosive, Gi class'**
  String get eGLowerStrengthExplosiveGiClass;

  /// No description provided for @eGMoreExplosiveStrongerSquat.
  ///
  /// In en, this message translates to:
  /// **'e.g. more explosive, stronger squat'**
  String get eGMoreExplosiveStrongerSquat;

  /// No description provided for @eGStrengthBlockShoulderMobility.
  ///
  /// In en, this message translates to:
  /// **'e.g. Strength block, Shoulder mobility'**
  String get eGStrengthBlockShoulderMobility;

  /// No description provided for @e1rmP0P1.
  ///
  /// In en, this message translates to:
  /// **'e1RM {p0} {p1}'**
  String e1rmP0P1(String p0, String p1);

  /// No description provided for @each5MinuteWindowOfWakingTime.
  ///
  /// In en, this message translates to:
  /// **'Each 5-minute window of waking time is scored only when the wrist is still for 80 % of it, outside '**
  String get each5MinuteWindowOfWakingTime;

  /// No description provided for @eachPlateOnTheStack.
  ///
  /// In en, this message translates to:
  /// **'Each plate on the stack'**
  String get eachPlateOnTheStack;

  /// No description provided for @eachRound.
  ///
  /// In en, this message translates to:
  /// **'Each round'**
  String get eachRound;

  /// No description provided for @earlierNightsTwoWarmNightsInA.
  ///
  /// In en, this message translates to:
  /// **'earlier nights); two warm nights in a row beyond your normal are flagged as a possible sign of illness.'**
  String get earlierNightsTwoWarmNightsInA;

  /// No description provided for @earlierStrapHistoryNotOnYoursYet.
  ///
  /// In en, this message translates to:
  /// **'earlier strap history, not on yours yet; half of those mornings landed inside it.'**
  String get earlierStrapHistoryNotOnYoursYet;

  /// No description provided for @easy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get easy;

  /// No description provided for @easyPace.
  ///
  /// In en, this message translates to:
  /// **'Easy pace'**
  String get easyPace;

  /// No description provided for @eatAboutP0P1.
  ///
  /// In en, this message translates to:
  /// **'Eat about {p0} {p1}. '**
  String eatAboutP0P1(String p0, String p1);

  /// No description provided for @eatP0Today.
  ///
  /// In en, this message translates to:
  /// **'eat {p0} today'**
  String eatP0Today(String p0);

  /// No description provided for @eatingGoal.
  ///
  /// In en, this message translates to:
  /// **'Eating goal'**
  String get eatingGoal;

  /// No description provided for @eatingOnP0P1.
  ///
  /// In en, this message translates to:
  /// **'Eating on {p0} {p1}'**
  String eatingOnP0P1(String p0, String p1);

  /// No description provided for @eatingToday.
  ///
  /// In en, this message translates to:
  /// **'Eating today'**
  String get eatingToday;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editOnTheMap.
  ///
  /// In en, this message translates to:
  /// **'Edit on the map'**
  String get editOnTheMap;

  /// No description provided for @eff.
  ///
  /// In en, this message translates to:
  /// **'Eff.'**
  String get eff;

  /// No description provided for @efficiency.
  ///
  /// In en, this message translates to:
  /// **'Efficiency'**
  String get efficiency;

  /// No description provided for @effortP0.
  ///
  /// In en, this message translates to:
  /// **'Effort {p0}'**
  String effortP0(String p0);

  /// No description provided for @effortMinutes.
  ///
  /// In en, this message translates to:
  /// **'effort × minutes'**
  String get effortMinutes;

  /// No description provided for @elbow.
  ///
  /// In en, this message translates to:
  /// **'Elbow'**
  String get elbow;

  /// No description provided for @emptyBar.
  ///
  /// In en, this message translates to:
  /// **'Empty bar'**
  String get emptyBar;

  /// No description provided for @endRoundEarly.
  ///
  /// In en, this message translates to:
  /// **'End round early'**
  String get endRoundEarly;

  /// No description provided for @endRounds.
  ///
  /// In en, this message translates to:
  /// **'End rounds'**
  String get endRounds;

  /// No description provided for @energyOut.
  ///
  /// In en, this message translates to:
  /// **'Energy out'**
  String get energyOut;

  /// No description provided for @enterAHeightFrom100To230.
  ///
  /// In en, this message translates to:
  /// **'Enter a height from 100 to 230 cm'**
  String get enterAHeightFrom100To230;

  /// No description provided for @enterAWeightFrom30To250.
  ///
  /// In en, this message translates to:
  /// **'Enter a weight from 30 to 250 kg'**
  String get enterAWeightFrom30To250;

  /// No description provided for @enterAYearFrom1920ToP0.
  ///
  /// In en, this message translates to:
  /// **'Enter a year from 1920 to {p0}'**
  String enterAYearFrom1920ToP0(String p0);

  /// No description provided for @epley1985DocsMetrics806.
  ///
  /// In en, this message translates to:
  /// **'Epley 1985; docs/metrics/80 §6'**
  String get epley1985DocsMetrics806;

  /// No description provided for @equipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get equipment;

  /// No description provided for @escape.
  ///
  /// In en, this message translates to:
  /// **'Escape'**
  String get escape;

  /// No description provided for @escapes.
  ///
  /// In en, this message translates to:
  /// **'Escapes'**
  String get escapes;

  /// No description provided for @estMaxP0P1.
  ///
  /// In en, this message translates to:
  /// **'Est. max {p0} {p1}'**
  String estMaxP0P1(String p0, String p1);

  /// No description provided for @estimate.
  ///
  /// In en, this message translates to:
  /// **'Estimate'**
  String get estimate;

  /// No description provided for @estimateFromYourEarlierApp.
  ///
  /// In en, this message translates to:
  /// **'Estimate from your earlier app'**
  String get estimateFromYourEarlierApp;

  /// No description provided for @estimateAgainstYourOwnRange.
  ///
  /// In en, this message translates to:
  /// **'Estimate, against your own range'**
  String get estimateAgainstYourOwnRange;

  /// No description provided for @estimateTheScaleAndTheForecastWere.
  ///
  /// In en, this message translates to:
  /// **'Estimate. The scale and the forecast were fitted on one person\'s strap history (826 nights); '**
  String get estimateTheScaleAndTheForecastWere;

  /// No description provided for @estimated1RepMax.
  ///
  /// In en, this message translates to:
  /// **'estimated 1-rep max'**
  String get estimated1RepMax;

  /// No description provided for @estimated1RepMaxIsTheEpley.
  ///
  /// In en, this message translates to:
  /// **'Estimated 1-rep max is the Epley formula on each session\'s best set of up to 10 reps: '**
  String get estimated1RepMaxIsTheEpley;

  /// No description provided for @estimatedOneRepMax.
  ///
  /// In en, this message translates to:
  /// **'Estimated one-rep max'**
  String get estimatedOneRepMax;

  /// No description provided for @even.
  ///
  /// In en, this message translates to:
  /// **'Even'**
  String get even;

  /// No description provided for @evening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get evening;

  /// No description provided for @eveningCheck.
  ///
  /// In en, this message translates to:
  /// **'Evening check'**
  String get eveningCheck;

  /// No description provided for @every.
  ///
  /// In en, this message translates to:
  /// **'Every'**
  String get every;

  /// No description provided for @everySessions.
  ///
  /// In en, this message translates to:
  /// **'Every (sessions)'**
  String get everySessions;

  /// No description provided for @everyActivity.
  ///
  /// In en, this message translates to:
  /// **'Every activity'**
  String get everyActivity;

  /// No description provided for @everyEstimateHereIsCheckedAgainstWhat.
  ///
  /// In en, this message translates to:
  /// **'Every estimate here is checked against what actually happened: your answers about activities, the next '**
  String get everyEstimateHereIsCheckedAgainstWhat;

  /// No description provided for @everyExercise.
  ///
  /// In en, this message translates to:
  /// **'Every exercise'**
  String get everyExercise;

  /// No description provided for @everyExerciseP0.
  ///
  /// In en, this message translates to:
  /// **'Every exercise, {p0}'**
  String everyExerciseP0(String p0);

  /// No description provided for @everyHRVWindow.
  ///
  /// In en, this message translates to:
  /// **'Every HRV window'**
  String get everyHRVWindow;

  /// No description provided for @everyMinuteAndHowItSMeasured.
  ///
  /// In en, this message translates to:
  /// **'Every minute and how it\'s measured'**
  String get everyMinuteAndHowItSMeasured;

  /// No description provided for @everyMorning.
  ///
  /// In en, this message translates to:
  /// **'Every morning'**
  String get everyMorning;

  /// No description provided for @everyMorningAndHowItSWorked.
  ///
  /// In en, this message translates to:
  /// **'Every morning and how it\'s worked out'**
  String get everyMorningAndHowItSWorked;

  /// No description provided for @everyNDays.
  ///
  /// In en, this message translates to:
  /// **'Every N days'**
  String get everyNDays;

  /// No description provided for @everyNight.
  ///
  /// In en, this message translates to:
  /// **'Every night'**
  String get everyNight;

  /// No description provided for @everyNightAndHowItSMeasured.
  ///
  /// In en, this message translates to:
  /// **'Every night and how it\'s measured'**
  String get everyNightAndHowItSMeasured;

  /// No description provided for @everyNightAndHowItSWorked.
  ///
  /// In en, this message translates to:
  /// **'Every night and how it\'s worked out'**
  String get everyNightAndHowItSWorked;

  /// No description provided for @everySecondFor90DaysThenHeart.
  ///
  /// In en, this message translates to:
  /// **'Every second for 90 days, then heart rate and beat gaps'**
  String get everySecondFor90DaysThenHeart;

  /// No description provided for @everyWakeUp.
  ///
  /// In en, this message translates to:
  /// **'Every wake-up'**
  String get everyWakeUp;

  /// No description provided for @everydayOther.
  ///
  /// In en, this message translates to:
  /// **'Everyday + other'**
  String get everydayOther;

  /// No description provided for @everydayMovement.
  ///
  /// In en, this message translates to:
  /// **'Everyday movement'**
  String get everydayMovement;

  /// No description provided for @exercise.
  ///
  /// In en, this message translates to:
  /// **'Exercise?'**
  String get exercise;

  /// No description provided for @exercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get exercises;

  /// No description provided for @expected.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get expected;

  /// No description provided for @expectedP0.
  ///
  /// In en, this message translates to:
  /// **'expected {p0}'**
  String expectedP0(String p0);

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @exportLabel.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportLabel;

  /// No description provided for @exportEverything.
  ///
  /// In en, this message translates to:
  /// **'Export everything'**
  String get exportEverything;

  /// No description provided for @exportGPX.
  ///
  /// In en, this message translates to:
  /// **'Export GPX'**
  String get exportGPX;

  /// No description provided for @exports.
  ///
  /// In en, this message translates to:
  /// **'Exports'**
  String get exports;

  /// No description provided for @extraSet.
  ///
  /// In en, this message translates to:
  /// **'Extra set'**
  String get extraSet;

  /// No description provided for @extraSleepTonight.
  ///
  /// In en, this message translates to:
  /// **'Extra sleep tonight'**
  String get extraSleepTonight;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @failedExportYourDataAndSendIt.
  ///
  /// In en, this message translates to:
  /// **'Failed. Export your data and send it to the developer.'**
  String get failedExportYourDataAndSendIt;

  /// No description provided for @farBringItCloser.
  ///
  /// In en, this message translates to:
  /// **'Far, bring it closer'**
  String get farBringItCloser;

  /// No description provided for @fasterIsHigher.
  ///
  /// In en, this message translates to:
  /// **'Faster is higher'**
  String get fasterIsHigher;

  /// No description provided for @fat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get fat;

  /// No description provided for @feb.
  ///
  /// In en, this message translates to:
  /// **'Feb'**
  String get feb;

  /// No description provided for @february.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get february;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @findingP0P1.
  ///
  /// In en, this message translates to:
  /// **'Finding({p0}, {p1})'**
  String findingP0P1(String p0, String p1);

  /// No description provided for @fingers.
  ///
  /// In en, this message translates to:
  /// **'Fingers'**
  String get fingers;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @finishClass.
  ///
  /// In en, this message translates to:
  /// **'Finish class'**
  String get finishClass;

  /// No description provided for @finishedBJJSessionsInThisPeriodShow.
  ///
  /// In en, this message translates to:
  /// **'Finished BJJ sessions in this period show their weeks here.'**
  String get finishedBJJSessionsInThisPeriodShow;

  /// No description provided for @firmware.
  ///
  /// In en, this message translates to:
  /// **'Firmware'**
  String get firmware;

  /// No description provided for @firstClassesWeReLearningYourNumbers.
  ///
  /// In en, this message translates to:
  /// **'First classes: we’re learning your numbers'**
  String get firstClassesWeReLearningYourNumbers;

  /// No description provided for @firstHalf.
  ///
  /// In en, this message translates to:
  /// **'first half'**
  String get firstHalf;

  /// No description provided for @firstThird.
  ///
  /// In en, this message translates to:
  /// **'first third'**
  String get firstThird;

  /// No description provided for @firstTime.
  ///
  /// In en, this message translates to:
  /// **'First time'**
  String get firstTime;

  /// No description provided for @fittedOn.
  ///
  /// In en, this message translates to:
  /// **'Fitted on'**
  String get fittedOn;

  /// No description provided for @fittedOn753DaysOfYourHistory.
  ///
  /// In en, this message translates to:
  /// **'fitted on 753 days of your history. Activities: 10+ minutes above 30 % of reserve or moving by the '**
  String get fittedOn753DaysOfYourHistory;

  /// No description provided for @five.
  ///
  /// In en, this message translates to:
  /// **'Five'**
  String get five;

  /// No description provided for @fixingSetP0.
  ///
  /// In en, this message translates to:
  /// **'Fixing set {p0}'**
  String fixingSetP0(String p0);

  /// No description provided for @flatByAbout.
  ///
  /// In en, this message translates to:
  /// **'Flat by about'**
  String get flatByAbout;

  /// No description provided for @followARoute.
  ///
  /// In en, this message translates to:
  /// **'Follow a route'**
  String get followARoute;

  /// No description provided for @followItAgainOnAnotherDay.
  ///
  /// In en, this message translates to:
  /// **'Follow it again on another day'**
  String get followItAgainOnAnotherDay;

  /// No description provided for @football.
  ///
  /// In en, this message translates to:
  /// **'Football'**
  String get football;

  /// No description provided for @padel.
  ///
  /// In en, this message translates to:
  /// **'Padel'**
  String get padel;

  /// No description provided for @forLabel.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get forLabel;

  /// No description provided for @forEachRunOf15MinutesOr.
  ///
  /// In en, this message translates to:
  /// **'For each run of 15 minutes or more, the minutes after the first five are paired as heart rate and pace, and a line '**
  String get forEachRunOf15MinutesOr;

  /// No description provided for @forFixingBluetoothProblemsAtMost8.
  ///
  /// In en, this message translates to:
  /// **'For fixing Bluetooth problems; at most 8 MB'**
  String get forFixingBluetoothProblemsAtMost8;

  /// No description provided for @forRemindersAndRecognition.
  ///
  /// In en, this message translates to:
  /// **'For reminders and recognition'**
  String get forRemindersAndRecognition;

  /// No description provided for @forScaleAnEasyDayCosts1.
  ///
  /// In en, this message translates to:
  /// **'For scale: an easy day costs 1–3, a hard training day 10–25.'**
  String get forScaleAnEasyDayCosts1;

  /// No description provided for @forYourUsualP0.
  ///
  /// In en, this message translates to:
  /// **'for your usual {p0}'**
  String forYourUsualP0(String p0);

  /// No description provided for @forP0.
  ///
  /// In en, this message translates to:
  /// **'For: {p0}'**
  String forP0(String p0);

  /// No description provided for @forecastStatistics.
  ///
  /// In en, this message translates to:
  /// **'Forecast statistics'**
  String get forecastStatistics;

  /// No description provided for @forgetThisStrap.
  ///
  /// In en, this message translates to:
  /// **'Forget this strap'**
  String get forgetThisStrap;

  /// No description provided for @four.
  ///
  /// In en, this message translates to:
  /// **'Four'**
  String get four;

  /// No description provided for @frames.
  ///
  /// In en, this message translates to:
  /// **'Frames'**
  String get frames;

  /// No description provided for @fri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get fri;

  /// No description provided for @friday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get friday;

  /// No description provided for @frielEfficiencyFactorSeiler2010IntJ.
  ///
  /// In en, this message translates to:
  /// **'Friel (efficiency factor); Seiler 2010, Int J Sports Physiol Perform 5:276'**
  String get frielEfficiencyFactorSeiler2010IntJ;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @fromGPSApproximate.
  ///
  /// In en, this message translates to:
  /// **'from GPS, approximate'**
  String get fromGPSApproximate;

  /// No description provided for @fromStravaKomootOrAnyApp.
  ///
  /// In en, this message translates to:
  /// **'From Strava, Komoot or any app'**
  String get fromStravaKomootOrAnyApp;

  /// No description provided for @fromTheStrap.
  ///
  /// In en, this message translates to:
  /// **'from the strap'**
  String get fromTheStrap;

  /// No description provided for @fromWHOOPOrNOOPStartsReserveOn.
  ///
  /// In en, this message translates to:
  /// **'From WHOOP or NOOP: starts Reserve on your first morning.'**
  String get fromWHOOPOrNOOPStartsReserveOn;

  /// No description provided for @fromYourBedtimeToYourUsualWake.
  ///
  /// In en, this message translates to:
  /// **'From your bedtime to your usual wake.'**
  String get fromYourBedtimeToYourUsualWake;

  /// No description provided for @fromYourEarlierApp.
  ///
  /// In en, this message translates to:
  /// **'From your earlier app'**
  String get fromYourEarlierApp;

  /// No description provided for @fromYourRoundsP0.
  ///
  /// In en, this message translates to:
  /// **'From your rounds: {p0}'**
  String fromYourRoundsP0(String p0);

  /// No description provided for @fullByAbout0940.
  ///
  /// In en, this message translates to:
  /// **'Full by about 09:40'**
  String get fullByAbout0940;

  /// No description provided for @fullPackOn.
  ///
  /// In en, this message translates to:
  /// **'Full, pack on'**
  String get fullPackOn;

  /// No description provided for @gapParts.
  ///
  /// In en, this message translates to:
  /// **'Gap parts'**
  String get gapParts;

  /// No description provided for @gapbandAndGapSlot.
  ///
  /// In en, this message translates to:
  /// **'GapBand and GapSlot'**
  String get gapbandAndGapSlot;

  /// No description provided for @gaps.
  ///
  /// In en, this message translates to:
  /// **'Gaps'**
  String get gaps;

  /// No description provided for @gapsFailedTriedAgainAfterTheNext.
  ///
  /// In en, this message translates to:
  /// **'gaps: failed, tried again after the next download: {p0}'**
  String gapsFailedTriedAgainAfterTheNext(String p0);

  /// No description provided for @gapsMovingOrTraining.
  ///
  /// In en, this message translates to:
  /// **'gaps: moving or training'**
  String get gapsMovingOrTraining;

  /// No description provided for @gapsP0.
  ///
  /// In en, this message translates to:
  /// **'gaps: {p0}'**
  String gapsP0(String p0);

  /// No description provided for @goal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goal;

  /// No description provided for @goingAboutYourDay.
  ///
  /// In en, this message translates to:
  /// **'Going about your day.'**
  String get goingAboutYourDay;

  /// No description provided for @goodToAbout10Reps.
  ///
  /// In en, this message translates to:
  /// **'Good to about 10 reps'**
  String get goodToAbout10Reps;

  /// No description provided for @gotSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Got submitted'**
  String get gotSubmitted;

  /// No description provided for @gpsReadyP0M.
  ///
  /// In en, this message translates to:
  /// **'GPS ready, ±{p0} m'**
  String gpsReadyP0M(String p0);

  /// No description provided for @gpsStoppedP0.
  ///
  /// In en, this message translates to:
  /// **'GPS stopped: {p0}'**
  String gpsStoppedP0(String p0);

  /// No description provided for @gpsWeakP0MItImprovesOutdoors.
  ///
  /// In en, this message translates to:
  /// **'GPS weak (±{p0} m). It improves outdoors.'**
  String gpsWeakP0MItImprovesOutdoors(String p0);

  /// No description provided for @greyALighterWeek.
  ///
  /// In en, this message translates to:
  /// **'grey: a lighter week'**
  String get greyALighterWeek;

  /// No description provided for @growsWithYourData.
  ///
  /// In en, this message translates to:
  /// **'Grows with your data'**
  String get growsWithYourData;

  /// No description provided for @guard.
  ///
  /// In en, this message translates to:
  /// **'Guard'**
  String get guard;

  /// No description provided for @guessedRight.
  ///
  /// In en, this message translates to:
  /// **'Guessed right'**
  String get guessedRight;

  /// No description provided for @guillotine.
  ///
  /// In en, this message translates to:
  /// **'Guillotine'**
  String get guillotine;

  /// No description provided for @gym.
  ///
  /// In en, this message translates to:
  /// **'Gym'**
  String get gym;

  /// No description provided for @gymAcademyAnd2More.
  ///
  /// In en, this message translates to:
  /// **'Gym, academy and 2 more'**
  String get gymAcademyAnd2More;

  /// No description provided for @hOnTheMat.
  ///
  /// In en, this message translates to:
  /// **'h on the mat'**
  String get hOnTheMat;

  /// No description provided for @hP0M.
  ///
  /// In en, this message translates to:
  /// **'h {p0} m'**
  String hP0M(String p0);

  /// No description provided for @halfGuard.
  ///
  /// In en, this message translates to:
  /// **'Half guard'**
  String get halfGuard;

  /// No description provided for @handledAbove.
  ///
  /// In en, this message translates to:
  /// **'handled above'**
  String get handledAbove;

  /// No description provided for @hard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get hard;

  /// No description provided for @hardSetsPerWeek.
  ///
  /// In en, this message translates to:
  /// **'Hard sets per week'**
  String get hardSetsPerWeek;

  /// No description provided for @hardSetsYouLogThisWeekCount.
  ///
  /// In en, this message translates to:
  /// **'Hard sets you log this week count here.'**
  String get hardSetsYouLogThisWeekCount;

  /// No description provided for @heartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get heartRate;

  /// No description provided for @heartRate2.
  ///
  /// In en, this message translates to:
  /// **'heart rate'**
  String get heartRate2;

  /// No description provided for @heartRateAndLoadForTheDay.
  ///
  /// In en, this message translates to:
  /// **'Heart rate and Load for the day'**
  String get heartRateAndLoadForTheDay;

  /// No description provided for @heartRateDriftedUp.
  ///
  /// In en, this message translates to:
  /// **'heart rate drifted up'**
  String get heartRateDriftedUp;

  /// No description provided for @heartRateForTheseDaysIsStill.
  ///
  /// In en, this message translates to:
  /// **'Heart rate for these days is still here; their full detail is gone.'**
  String get heartRateForTheseDaysIsStill;

  /// No description provided for @heartRateInRounds.
  ///
  /// In en, this message translates to:
  /// **'Heart rate in rounds'**
  String get heartRateInRounds;

  /// No description provided for @heartRateNow.
  ///
  /// In en, this message translates to:
  /// **'Heart rate now'**
  String get heartRateNow;

  /// No description provided for @heartRateOvernight.
  ///
  /// In en, this message translates to:
  /// **'Heart rate overnight'**
  String get heartRateOvernight;

  /// No description provided for @heartRateRaisedAboveYourDaytimeResting.
  ///
  /// In en, this message translates to:
  /// **'Heart rate raised above your daytime resting'**
  String get heartRateRaisedAboveYourDaytimeResting;

  /// No description provided for @heartRateThroughTheDay.
  ///
  /// In en, this message translates to:
  /// **'Heart rate through the day'**
  String get heartRateThroughTheDay;

  /// No description provided for @heartRateThroughTheP0.
  ///
  /// In en, this message translates to:
  /// **'Heart rate through the {p0}'**
  String heartRateThroughTheP0(String p0);

  /// No description provided for @heartRateP0.
  ///
  /// In en, this message translates to:
  /// **'Heart rate {p0}.'**
  String heartRateP0(String p0);

  /// No description provided for @heartRateCost.
  ///
  /// In en, this message translates to:
  /// **'heart-rate cost'**
  String get heartRateCost;

  /// No description provided for @heartRateImpulseBanisterEachSecondWeighted.
  ///
  /// In en, this message translates to:
  /// **'Heart-rate impulse (Banister): each second weighted by how far heart rate is into your reserve, '**
  String get heartRateImpulseBanisterEachSecondWeighted;

  /// No description provided for @heartRateReserve.
  ///
  /// In en, this message translates to:
  /// **'heart-rate reserve.'**
  String get heartRateReserve;

  /// No description provided for @heartRateZones.
  ///
  /// In en, this message translates to:
  /// **'Heart-rate zones'**
  String get heartRateZones;

  /// No description provided for @heaviest.
  ///
  /// In en, this message translates to:
  /// **'Heaviest'**
  String get heaviest;

  /// No description provided for @heaviestForEachRepCount.
  ///
  /// In en, this message translates to:
  /// **'Heaviest for each rep count'**
  String get heaviestForEachRepCount;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// No description provided for @heightWeightBirthYearAndSexSet.
  ///
  /// In en, this message translates to:
  /// **'Height, weight, birth year and sex set your resting burn.'**
  String get heightWeightBirthYearAndSexSet;

  /// No description provided for @heroP0.
  ///
  /// In en, this message translates to:
  /// **'hero {p0}'**
  String heroP0(String p0);

  /// No description provided for @hideLabel.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hideLabel;

  /// No description provided for @high.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get high;

  /// No description provided for @highestHeld.
  ///
  /// In en, this message translates to:
  /// **'Highest held'**
  String get highestHeld;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @holdingSteadyAroundP0.
  ///
  /// In en, this message translates to:
  /// **'Holding steady around {p0}.'**
  String holdingSteadyAroundP0(String p0);

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @hourByHour.
  ///
  /// In en, this message translates to:
  /// **'Hour by hour'**
  String get hourByHour;

  /// No description provided for @howAccurateSANDIs.
  ///
  /// In en, this message translates to:
  /// **'How accurate TANS is'**
  String get howAccurateSANDIs;

  /// No description provided for @howFarYourAverageHeartRateAsleep.
  ///
  /// In en, this message translates to:
  /// **'How far your average heart rate asleep sits below your average awake, as a percentage of the '**
  String get howFarYourAverageHeartRateAsleep;

  /// No description provided for @howHard.
  ///
  /// In en, this message translates to:
  /// **'How hard'**
  String get howHard;

  /// No description provided for @howHardWasIt.
  ///
  /// In en, this message translates to:
  /// **'How hard was it?'**
  String get howHardWasIt;

  /// No description provided for @howHardWasTheClass.
  ///
  /// In en, this message translates to:
  /// **'How hard was the class?'**
  String get howHardWasTheClass;

  /// No description provided for @howHardWasTheWholeSession.
  ///
  /// In en, this message translates to:
  /// **'How hard was the whole session?'**
  String get howHardWasTheWholeSession;

  /// No description provided for @howItSCalculated.
  ///
  /// In en, this message translates to:
  /// **'How it\'s calculated'**
  String get howItSCalculated;

  /// No description provided for @howManySeconds.
  ///
  /// In en, this message translates to:
  /// **'How many seconds?'**
  String get howManySeconds;

  /// No description provided for @howSure.
  ///
  /// In en, this message translates to:
  /// **'How sure'**
  String get howSure;

  /// No description provided for @howTheProgramWorksRestTimesRPE.
  ///
  /// In en, this message translates to:
  /// **'How the program works: rest times, RPE, what to do on a bad day'**
  String get howTheProgramWorksRestTimesRPE;

  /// No description provided for @howTheScoreIsBuilt.
  ///
  /// In en, this message translates to:
  /// **'How the score is built'**
  String get howTheScoreIsBuilt;

  /// No description provided for @howToDoIt.
  ///
  /// In en, this message translates to:
  /// **'How to do it'**
  String get howToDoIt;

  /// No description provided for @howTodayWent.
  ///
  /// In en, this message translates to:
  /// **'How today went'**
  String get howTodayWent;

  /// No description provided for @hrv.
  ///
  /// In en, this message translates to:
  /// **'HRV'**
  String get hrv;

  /// No description provided for @hrvHeldSteadyThroughTheNight.
  ///
  /// In en, this message translates to:
  /// **'HRV held steady through the night.'**
  String get hrvHeldSteadyThroughTheNight;

  /// No description provided for @hrvRoseThroughTheNightAsYour.
  ///
  /// In en, this message translates to:
  /// **'HRV rose through the night, as your body moved into recovery.'**
  String get hrvRoseThroughTheNightAsYour;

  /// No description provided for @hrvStayedLowInTheFirstHalf.
  ///
  /// In en, this message translates to:
  /// **'HRV stayed low in the first half of the night; it usually peaks in deep sleep, early on.'**
  String get hrvStayedLowInTheFirstHalf;

  /// No description provided for @hrvWasHigherEarlyInTheNight.
  ///
  /// In en, this message translates to:
  /// **'HRV was higher early in the night and eased off towards morning.'**
  String get hrvWasHigherEarlyInTheNight;

  /// No description provided for @hrvP0RestingHeartRateP1.
  ///
  /// In en, this message translates to:
  /// **'HRV {p0}, resting heart rate {p1}'**
  String hrvP0RestingHeartRateP1(String p0, String p1);

  /// No description provided for @hrv1st2ndHalf.
  ///
  /// In en, this message translates to:
  /// **'HRV, 1st → 2nd half'**
  String get hrv1st2ndHalf;

  /// No description provided for @hurts.
  ///
  /// In en, this message translates to:
  /// **'Hurts'**
  String get hurts;

  /// No description provided for @ifYouFeelRunDownMakeToday.
  ///
  /// In en, this message translates to:
  /// **'If you feel run down, make today an easy one.'**
  String get ifYouFeelRunDownMakeToday;

  /// No description provided for @illnessRaiseItAsWellAsPressure.
  ///
  /// In en, this message translates to:
  /// **'illness raise it as well as pressure.'**
  String get illnessRaiseItAsWellAsPressure;

  /// No description provided for @importFromAFile.
  ///
  /// In en, this message translates to:
  /// **'Import from a file'**
  String get importFromAFile;

  /// No description provided for @importGPX.
  ///
  /// In en, this message translates to:
  /// **'Import GPX'**
  String get importGPX;

  /// No description provided for @imported.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get imported;

  /// No description provided for @importedRoute.
  ///
  /// In en, this message translates to:
  /// **'Imported route'**
  String get importedRoute;

  /// No description provided for @imposesOnHeartbeats.
  ///
  /// In en, this message translates to:
  /// **'imposes on heartbeats.'**
  String get imposesOnHeartbeats;

  /// No description provided for @impulseVsWHOOPWorkoutStrainR0.
  ///
  /// In en, this message translates to:
  /// **'Impulse vs WHOOP workout strain R² 0.78 (706 workouts)'**
  String get impulseVsWHOOPWorkoutStrainR0;

  /// No description provided for @inBedBy.
  ///
  /// In en, this message translates to:
  /// **'in bed by'**
  String get inBedBy;

  /// No description provided for @inBedBy2.
  ///
  /// In en, this message translates to:
  /// **'In bed by '**
  String get inBedBy2;

  /// No description provided for @inBedByP0ForP1Of.
  ///
  /// In en, this message translates to:
  /// **'In bed by {p0} for {p1} of sleep before your usual {p2} wake.'**
  String inBedByP0ForP1Of(String p0, String p1, String p2);

  /// No description provided for @inBedByP0PutsTomorrowBack.
  ///
  /// In en, this message translates to:
  /// **'In bed by {p0} puts tomorrow back near your usual.'**
  String inBedByP0PutsTomorrowBack(String p0);

  /// No description provided for @inBedByP0TomorrowShouldStart.
  ///
  /// In en, this message translates to:
  /// **'In bed by {p0}, tomorrow should start near {p1} Reserve.'**
  String inBedByP0TomorrowShouldStart(String p0, String p1);

  /// No description provided for @inBedByP0.
  ///
  /// In en, this message translates to:
  /// **'In bed by {p0}.'**
  String inBedByP0(String p0);

  /// No description provided for @inBedP0.
  ///
  /// In en, this message translates to:
  /// **'in bed {p0}'**
  String inBedP0(String p0);

  /// No description provided for @inBedP0MinBeforeSleepYour.
  ///
  /// In en, this message translates to:
  /// **'In bed {p0} min before sleep, your usual time to fall asleep'**
  String inBedP0MinBeforeSleepYour(String p0);

  /// No description provided for @inBedTheNightBegins.
  ///
  /// In en, this message translates to:
  /// **'In bed. The night begins.'**
  String get inBedTheNightBegins;

  /// No description provided for @inHand.
  ///
  /// In en, this message translates to:
  /// **'in hand'**
  String get inHand;

  /// No description provided for @inNumbers.
  ///
  /// In en, this message translates to:
  /// **'In numbers'**
  String get inNumbers;

  /// No description provided for @inSession.
  ///
  /// In en, this message translates to:
  /// **'In session'**
  String get inSession;

  /// No description provided for @inSettings.
  ///
  /// In en, this message translates to:
  /// **'In Settings'**
  String get inSettings;

  /// No description provided for @inTheUsualRange.
  ///
  /// In en, this message translates to:
  /// **'in the usual range'**
  String get inTheUsualRange;

  /// No description provided for @inThisWeek.
  ///
  /// In en, this message translates to:
  /// **'In this week'**
  String get inThisWeek;

  /// No description provided for @inTrainingLoadAndActiveMinutes.
  ///
  /// In en, this message translates to:
  /// **'In training load and active minutes'**
  String get inTrainingLoadAndActiveMinutes;

  /// No description provided for @inP0YourNormalOfP1.
  ///
  /// In en, this message translates to:
  /// **'In {p0} your normal of {p1}.'**
  String inP0YourNormalOfP1(String p0, String p1);

  /// No description provided for @initial.
  ///
  /// In en, this message translates to:
  /// **'Initial'**
  String get initial;

  /// No description provided for @injured.
  ///
  /// In en, this message translates to:
  /// **'Injured'**
  String get injured;

  /// No description provided for @input.
  ///
  /// In en, this message translates to:
  /// **'Input'**
  String get input;

  /// No description provided for @insideTheLikelyRange.
  ///
  /// In en, this message translates to:
  /// **'Inside the likely range'**
  String get insideTheLikelyRange;

  /// No description provided for @isFittedThroughThemPaceAtYour.
  ///
  /// In en, this message translates to:
  /// **'is fitted through them. Pace at your reference heart rate is where that line crosses it, so runs of different speeds '**
  String get isFittedThroughThemPaceAtYour;

  /// No description provided for @isTheNetShortfallOverTheLast.
  ///
  /// In en, this message translates to:
  /// **'is the net shortfall over the last 7 nights, since restriction accumulates; tonight adds back a seventh '**
  String get isTheNetShortfallOverTheLast;

  /// No description provided for @itHasHeldP0DaysOfData.
  ///
  /// In en, this message translates to:
  /// **'It has held {p0} days of data. It keeps about {p1}, then the oldest is overwritten.'**
  String itHasHeldP0DaysOfData(String p0, String p1);

  /// No description provided for @itKeepsRecordingWhileItSOn.
  ///
  /// In en, this message translates to:
  /// **'It keeps recording while it\'s on your wrist. Bring your phone near it, or open TANS if it was closed.'**
  String get itKeepsRecordingWhileItSOn;

  /// No description provided for @itKeepsRecordingWhileItSOn2.
  ///
  /// In en, this message translates to:
  /// **'It keeps recording while it\'s on your wrist. Bring your phone near it.'**
  String get itKeepsRecordingWhileItSOn2;

  /// No description provided for @itNeedsP0MoreP1BeforeThe.
  ///
  /// In en, this message translates to:
  /// **'It needs {p0} more {p1} before the first reading.'**
  String itNeedsP0MoreP1BeforeThe(String p0, String p1);

  /// No description provided for @itShouldSettleInTheFirstHalf.
  ///
  /// In en, this message translates to:
  /// **'It should settle in the first half of the night and stay low; the lowest half-hour is your resting heart rate.'**
  String get itShouldSettleInTheFirstHalf;

  /// No description provided for @itWasFlat.
  ///
  /// In en, this message translates to:
  /// **'It was flat'**
  String get itWasFlat;

  /// No description provided for @itWasFlatForP0P1No.
  ///
  /// In en, this message translates to:
  /// **'It was flat for {p0}; {p1} no data.'**
  String itWasFlatForP0P1No(String p0, String p1);

  /// No description provided for @itWasFlatFrom0824Monday.
  ///
  /// In en, this message translates to:
  /// **'It was flat from 08:24 Monday to 14:10 today, so those 5 days have no data. Your normals leave them out.'**
  String get itWasFlatFrom0824Monday;

  /// No description provided for @itWasOffYourWristFromP0.
  ///
  /// In en, this message translates to:
  /// **'It was off your wrist from {p0} to {p1}{p2}, so {p3} no data.'**
  String itWasOffYourWristFromP0(String p0, String p1, String p2, String p3);

  /// No description provided for @itWasProbablyFlat.
  ///
  /// In en, this message translates to:
  /// **'It was probably flat'**
  String get itWasProbablyFlat;

  /// No description provided for @jan.
  ///
  /// In en, this message translates to:
  /// **'Jan'**
  String get jan;

  /// No description provided for @january.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get january;

  /// No description provided for @jul.
  ///
  /// In en, this message translates to:
  /// **'Jul'**
  String get jul;

  /// No description provided for @july.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get july;

  /// No description provided for @jun.
  ///
  /// In en, this message translates to:
  /// **'Jun'**
  String get jun;

  /// No description provided for @june.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get june;

  /// No description provided for @justDone.
  ///
  /// In en, this message translates to:
  /// **'Just done'**
  String get justDone;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get justNow;

  /// No description provided for @kcalToEat.
  ///
  /// In en, this message translates to:
  /// **'kcal to eat'**
  String get kcalToEat;

  /// No description provided for @keepItCloseAndAwakeTapIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it close and awake: tap it twice.'**
  String get keepItCloseAndAwakeTapIt;

  /// No description provided for @kettlebellP0P1.
  ///
  /// In en, this message translates to:
  /// **'Kettlebell {p0} {p1}'**
  String kettlebellP0P1(String p0, String p1);

  /// No description provided for @kettlebells.
  ///
  /// In en, this message translates to:
  /// **'Kettlebells'**
  String get kettlebells;

  /// No description provided for @kgE1RM.
  ///
  /// In en, this message translates to:
  /// **'kg e1RM'**
  String get kgE1RM;

  /// No description provided for @kgThisWeek.
  ///
  /// In en, this message translates to:
  /// **'kg this week'**
  String get kgThisWeek;

  /// No description provided for @kilograms.
  ///
  /// In en, this message translates to:
  /// **'Kilograms'**
  String get kilograms;

  /// No description provided for @kilogramsLiftedPerWeek.
  ///
  /// In en, this message translates to:
  /// **'Kilograms lifted per week'**
  String get kilogramsLiftedPerWeek;

  /// No description provided for @kilometres.
  ///
  /// In en, this message translates to:
  /// **'Kilometres'**
  String get kilometres;

  /// No description provided for @kilometresPerWeek.
  ///
  /// In en, this message translates to:
  /// **'Kilometres per week'**
  String get kilometresPerWeek;

  /// No description provided for @kimura.
  ///
  /// In en, this message translates to:
  /// **'Kimura'**
  String get kimura;

  /// No description provided for @km.
  ///
  /// In en, this message translates to:
  /// **'Km'**
  String get km;

  /// No description provided for @knee.
  ///
  /// In en, this message translates to:
  /// **'Knee'**
  String get knee;

  /// No description provided for @labelledBy.
  ///
  /// In en, this message translates to:
  /// **'Labelled by'**
  String get labelledBy;

  /// No description provided for @lap.
  ///
  /// In en, this message translates to:
  /// **'Lap'**
  String get lap;

  /// No description provided for @lapP0P1P2.
  ///
  /// In en, this message translates to:
  /// **'Lap {p0}. {p1}, {p2}.'**
  String lapP0P1P2(String p0, String p1, String p2);

  /// No description provided for @lapP0P1P22.
  ///
  /// In en, this message translates to:
  /// **'Lap {p0}: {p1}, {p2}'**
  String lapP0P1P22(String p0, String p1, String p2);

  /// No description provided for @laps.
  ///
  /// In en, this message translates to:
  /// **'Laps'**
  String get laps;

  /// No description provided for @last.
  ///
  /// In en, this message translates to:
  /// **'Last'**
  String get last;

  /// No description provided for @last12Weeks.
  ///
  /// In en, this message translates to:
  /// **'Last 12 weeks'**
  String get last12Weeks;

  /// No description provided for @last4Weeks.
  ///
  /// In en, this message translates to:
  /// **'Last 4 weeks'**
  String get last4Weeks;

  /// No description provided for @last6Months.
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get last6Months;

  /// No description provided for @last7Nights.
  ///
  /// In en, this message translates to:
  /// **'Last 7 nights'**
  String get last7Nights;

  /// No description provided for @lastClass.
  ///
  /// In en, this message translates to:
  /// **'Last class'**
  String get lastClass;

  /// No description provided for @lastKnownBattery.
  ///
  /// In en, this message translates to:
  /// **'Last known battery'**
  String get lastKnownBattery;

  /// No description provided for @lastNight.
  ///
  /// In en, this message translates to:
  /// **'last night'**
  String get lastNight;

  /// No description provided for @lastNight2.
  ///
  /// In en, this message translates to:
  /// **'Last night'**
  String get lastNight2;

  /// No description provided for @lastNightHasnTComeInYet.
  ///
  /// In en, this message translates to:
  /// **'Last night hasn\'t come in yet. If you wore your strap, the night is on it; open TANS near it to download.'**
  String get lastNightHasnTComeInYet;

  /// No description provided for @lastNightHasnTComeInYet2.
  ///
  /// In en, this message translates to:
  /// **'Last night hasn\'t come in yet. Keep the strap near your phone and it arrives in about a minute.'**
  String get lastNightHasnTComeInYet2;

  /// No description provided for @lastNightAtBedtime.
  ///
  /// In en, this message translates to:
  /// **'Last night, at bedtime'**
  String get lastNightAtBedtime;

  /// No description provided for @lastNightWindowByWindow.
  ///
  /// In en, this message translates to:
  /// **'Last night, window by window'**
  String get lastNightWindowByWindow;

  /// No description provided for @lastNightEveryDetail.
  ///
  /// In en, this message translates to:
  /// **'Last night: every detail'**
  String get lastNightEveryDetail;

  /// No description provided for @lastSeen1410.
  ///
  /// In en, this message translates to:
  /// **'Last seen 14:10'**
  String get lastSeen1410;

  /// No description provided for @lastSeenAt30824Monday.
  ///
  /// In en, this message translates to:
  /// **'Last seen at 3 % · 08:24 Monday'**
  String get lastSeenAt30824Monday;

  /// No description provided for @lastSeenAtP0P1ChargeIt.
  ///
  /// In en, this message translates to:
  /// **'Last seen at {p0} % {p1}. Charge it so tonight is measured.'**
  String lastSeenAtP0P1ChargeIt(String p0, String p1);

  /// No description provided for @lastSeenP0.
  ///
  /// In en, this message translates to:
  /// **'Last seen {p0}'**
  String lastSeenP0(String p0);

  /// No description provided for @lastSeenP0P1.
  ///
  /// In en, this message translates to:
  /// **'Last seen{p0} · {p1}'**
  String lastSeenP0P1(String p0, String p1);

  /// No description provided for @lastTime.
  ///
  /// In en, this message translates to:
  /// **'last time'**
  String get lastTime;

  /// No description provided for @lastTimeP0.
  ///
  /// In en, this message translates to:
  /// **'Last time {p0}'**
  String lastTimeP0(String p0);

  /// No description provided for @lastTimeP0SP1.
  ///
  /// In en, this message translates to:
  /// **'Last time {p0} s{p1}'**
  String lastTimeP0SP1(String p0, String p1);

  /// No description provided for @lastTimeP0P1.
  ///
  /// In en, this message translates to:
  /// **'Last time {p0} × {p1}'**
  String lastTimeP0P1(String p0, String p1);

  /// No description provided for @lastYear.
  ///
  /// In en, this message translates to:
  /// **'Last year'**
  String get lastYear;

  /// No description provided for @lastP0Days.
  ///
  /// In en, this message translates to:
  /// **'Last {p0} days'**
  String lastP0Days(String p0);

  /// No description provided for @lastP0KgOnP1.
  ///
  /// In en, this message translates to:
  /// **'Last {p0} kg on {p1}'**
  String lastP0KgOnP1(String p0, String p1);

  /// No description provided for @lastP0KgP1.
  ///
  /// In en, this message translates to:
  /// **'Last {p0} kg{p1}'**
  String lastP0KgP1(String p0, String p1);

  /// No description provided for @lastP0Nights.
  ///
  /// In en, this message translates to:
  /// **'Last {p0} nights'**
  String lastP0Nights(String p0);

  /// No description provided for @lastP0P1.
  ///
  /// In en, this message translates to:
  /// **'Last {p0} {p1}'**
  String lastP0P1(String p0, String p1);

  /// No description provided for @lastseen.
  ///
  /// In en, this message translates to:
  /// **'LastSeen'**
  String get lastseen;

  /// No description provided for @lateBigMeal.
  ///
  /// In en, this message translates to:
  /// **'Late big meal'**
  String get lateBigMeal;

  /// No description provided for @lateCoffee.
  ///
  /// In en, this message translates to:
  /// **'Late coffee'**
  String get lateCoffee;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @laterToday.
  ///
  /// In en, this message translates to:
  /// **'Later today.'**
  String get laterToday;

  /// No description provided for @latest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get latest;

  /// No description provided for @latestVsMean.
  ///
  /// In en, this message translates to:
  /// **'Latest vs mean'**
  String get latestVsMean;

  /// No description provided for @latestZ.
  ///
  /// In en, this message translates to:
  /// **'Latest, z'**
  String get latestZ;

  /// No description provided for @learnedFrom.
  ///
  /// In en, this message translates to:
  /// **'Learned from'**
  String get learnedFrom;

  /// No description provided for @learning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get learning;

  /// No description provided for @learningYourNormal.
  ///
  /// In en, this message translates to:
  /// **'Learning your normal'**
  String get learningYourNormal;

  /// No description provided for @learningYourRangeP0OfP1Still.
  ///
  /// In en, this message translates to:
  /// **'Learning your range, {p0} of {p1} still windows'**
  String learningYourRangeP0OfP1Still(String p0, String p1);

  /// No description provided for @learningP0Of3.
  ///
  /// In en, this message translates to:
  /// **'Learning, {p0} of 3'**
  String learningP0Of3(String p0);

  /// No description provided for @learningP0OfP1.
  ///
  /// In en, this message translates to:
  /// **'Learning, {p0} of {p1}'**
  String learningP0OfP1(String p0, String p1);

  /// No description provided for @learnsFromYourAnswers.
  ///
  /// In en, this message translates to:
  /// **'Learns from your answers'**
  String get learnsFromYourAnswers;

  /// No description provided for @left.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get left;

  /// No description provided for @leftP0.
  ///
  /// In en, this message translates to:
  /// **'left: {p0}'**
  String leftP0(String p0);

  /// No description provided for @legLocks.
  ///
  /// In en, this message translates to:
  /// **'Leg locks'**
  String get legLocks;

  /// No description provided for @legs.
  ///
  /// In en, this message translates to:
  /// **'Legs'**
  String get legs;

  /// No description provided for @length.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get length;

  /// No description provided for @lessThan1H.
  ///
  /// In en, this message translates to:
  /// **'less than 1 h'**
  String get lessThan1H;

  /// No description provided for @lessP0Napped.
  ///
  /// In en, this message translates to:
  /// **'less {p0} napped'**
  String lessP0Napped(String p0);

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get level;

  /// No description provided for @levelOnTheMonth.
  ///
  /// In en, this message translates to:
  /// **'level on the month'**
  String get levelOnTheMonth;

  /// No description provided for @libraryLabel.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryLabel;

  /// No description provided for @libraryFreeExerciseDbPublicDomainMovement.
  ///
  /// In en, this message translates to:
  /// **'Library: free-exercise-db, public domain. Movement and qualities assigned by rule.'**
  String get libraryFreeExerciseDbPublicDomainMovement;

  /// No description provided for @licences.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get licences;

  /// No description provided for @lifting.
  ///
  /// In en, this message translates to:
  /// **'Lifting'**
  String get lifting;

  /// No description provided for @liftingRecordsYouSetShowHereDated.
  ///
  /// In en, this message translates to:
  /// **'Lifting records you set show here, dated.'**
  String get liftingRecordsYouSetShowHereDated;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @live.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get live;

  /// No description provided for @liveFromYourStrap.
  ///
  /// In en, this message translates to:
  /// **'Live from your strap'**
  String get liveFromYourStrap;

  /// No description provided for @lnRMSSD.
  ///
  /// In en, this message translates to:
  /// **'ln RMSSD'**
  String get lnRMSSD;

  /// No description provided for @lnRMSSDLatest.
  ///
  /// In en, this message translates to:
  /// **'ln RMSSD, latest'**
  String get lnRMSSDLatest;

  /// No description provided for @load.
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get load;

  /// No description provided for @loadBuildingUp.
  ///
  /// In en, this message translates to:
  /// **'Load building up'**
  String get loadBuildingUp;

  /// No description provided for @loadCost.
  ///
  /// In en, this message translates to:
  /// **'Load cost'**
  String get loadCost;

  /// No description provided for @loadOnP0.
  ///
  /// In en, this message translates to:
  /// **'Load on {p0}'**
  String loadOnP0(String p0);

  /// No description provided for @loadPerDayThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Load per day this week'**
  String get loadPerDayThisWeek;

  /// No description provided for @loadSoFar.
  ///
  /// In en, this message translates to:
  /// **'Load so far'**
  String get loadSoFar;

  /// No description provided for @loadSOFAR.
  ///
  /// In en, this message translates to:
  /// **'LOAD SO FAR'**
  String get loadSOFAR;

  /// No description provided for @loadTargetP0.
  ///
  /// In en, this message translates to:
  /// **'Load target {p0}'**
  String loadTargetP0(String p0);

  /// No description provided for @loadToday.
  ///
  /// In en, this message translates to:
  /// **'Load today'**
  String get loadToday;

  /// No description provided for @loadTodayP0Pts.
  ///
  /// In en, this message translates to:
  /// **'Load today {p0} pts'**
  String loadTodayP0Pts(String p0);

  /// No description provided for @loadP0P1.
  ///
  /// In en, this message translates to:
  /// **'Load {p0}, {p1}'**
  String loadP0P1(String p0, String p1);

  /// No description provided for @loadEstimateAtLeastThisMuchWhen.
  ///
  /// In en, this message translates to:
  /// **'Load: Estimate, at least this much when part of the day is missing. Activities: Unvalidated. '**
  String get loadEstimateAtLeastThisMuchWhen;

  /// No description provided for @loadTheCostOfRaisedHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Load: the cost of raised heart rate over the seconds the strap recorded, from your usual wake, and '**
  String get loadTheCostOfRaisedHeartRate;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @locationIsNotAvailableHere.
  ///
  /// In en, this message translates to:
  /// **'Location is not available here.'**
  String get locationIsNotAvailableHere;

  /// No description provided for @locationIsOffForSANDInSettings.
  ///
  /// In en, this message translates to:
  /// **'Location is off for TANS in Settings.'**
  String get locationIsOffForSANDInSettings;

  /// No description provided for @locationIsOffForSANDSoThe.
  ///
  /// In en, this message translates to:
  /// **'Location is off for TANS, so the route cannot be mapped.'**
  String get locationIsOffForSANDSoThe;

  /// No description provided for @locationServicesAreOffForThePhone.
  ///
  /// In en, this message translates to:
  /// **'Location services are off for the phone.'**
  String get locationServicesAreOffForThePhone;

  /// No description provided for @log.
  ///
  /// In en, this message translates to:
  /// **'Log'**
  String get log;

  /// No description provided for @logALiftingSessionAndYourProgress.
  ///
  /// In en, this message translates to:
  /// **'Log a lifting session and your progress builds here: main lifts, hard sets, records.'**
  String get logALiftingSessionAndYourProgress;

  /// No description provided for @logRoundP0.
  ///
  /// In en, this message translates to:
  /// **'Log round {p0}'**
  String logRoundP0(String p0);

  /// No description provided for @logRoundsInYourBJJSessionsTo.
  ///
  /// In en, this message translates to:
  /// **'Log rounds in your BJJ sessions to see this.'**
  String get logRoundsInYourBJJSessionsTo;

  /// No description provided for @logSetsRoundsOrLapsForThis.
  ///
  /// In en, this message translates to:
  /// **'Log sets, rounds or laps for this'**
  String get logSetsRoundsOrLapsForThis;

  /// No description provided for @logTheSeconds.
  ///
  /// In en, this message translates to:
  /// **'Log the seconds'**
  String get logTheSeconds;

  /// No description provided for @logThisExerciseAndItsProgressBuilds.
  ///
  /// In en, this message translates to:
  /// **'Log this exercise and its progress builds here.'**
  String get logThisExerciseAndItsProgressBuilds;

  /// No description provided for @logWhatYouDid.
  ///
  /// In en, this message translates to:
  /// **'Log what you did'**
  String get logWhatYouDid;

  /// No description provided for @loggingAfterwardsP0ToP1.
  ///
  /// In en, this message translates to:
  /// **'Logging afterwards: {p0} to {p1}'**
  String loggingAfterwardsP0ToP1(String p0, String p1);

  /// No description provided for @longest.
  ///
  /// In en, this message translates to:
  /// **'Longest'**
  String get longest;

  /// No description provided for @lookItUp.
  ///
  /// In en, this message translates to:
  /// **'Look it up'**
  String get lookItUp;

  /// No description provided for @lookingForAWHOOPStrap.
  ///
  /// In en, this message translates to:
  /// **'Looking for a WHOOP strap'**
  String get lookingForAWHOOPStrap;

  /// No description provided for @lookingForYourStrap.
  ///
  /// In en, this message translates to:
  /// **'Looking for your strap'**
  String get lookingForYourStrap;

  /// No description provided for @looksLikeAP0P1P2.
  ///
  /// In en, this message translates to:
  /// **'Looks like a {p0} {p1}{p2}'**
  String looksLikeAP0P1P2(String p0, String p1, String p2);

  /// No description provided for @looksLikeYouStartedALift.
  ///
  /// In en, this message translates to:
  /// **'Looks like you started a lift'**
  String get looksLikeYouStartedALift;

  /// No description provided for @looksLikeYouStartedBJJ.
  ///
  /// In en, this message translates to:
  /// **'Looks like you started BJJ'**
  String get looksLikeYouStartedBJJ;

  /// No description provided for @loop.
  ///
  /// In en, this message translates to:
  /// **'Loop'**
  String get loop;

  /// No description provided for @lowerBack.
  ///
  /// In en, this message translates to:
  /// **'Lower back'**
  String get lowerBack;

  /// No description provided for @lowerBack2.
  ///
  /// In en, this message translates to:
  /// **'lower back'**
  String get lowerBack2;

  /// No description provided for @lowest30Min.
  ///
  /// In en, this message translates to:
  /// **'Lowest 30 min'**
  String get lowest30Min;

  /// No description provided for @lowest5Min.
  ///
  /// In en, this message translates to:
  /// **'Lowest 5 min'**
  String get lowest5Min;

  /// No description provided for @lowest5MinutesAndTheSleepMean.
  ///
  /// In en, this message translates to:
  /// **'lowest 5 minutes and the sleep mean are shown for reference.'**
  String get lowest5MinutesAndTheSleepMean;

  /// No description provided for @machinesAreSetOnTheirOwnCard.
  ///
  /// In en, this message translates to:
  /// **'Machines are set on their own card. Sets you have logged keep their weight.'**
  String get machinesAreSetOnTheirOwnCard;

  /// No description provided for @mainLifts.
  ///
  /// In en, this message translates to:
  /// **'Main lifts'**
  String get mainLifts;

  /// No description provided for @mainLiftsStillRising.
  ///
  /// In en, this message translates to:
  /// **'main lifts still rising'**
  String get mainLiftsStillRising;

  /// No description provided for @maintain.
  ///
  /// In en, this message translates to:
  /// **'Maintain'**
  String get maintain;

  /// No description provided for @makingThePicture.
  ///
  /// In en, this message translates to:
  /// **'Making the picture'**
  String get makingThePicture;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @mar.
  ///
  /// In en, this message translates to:
  /// **'Mar'**
  String get mar;

  /// No description provided for @march.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get march;

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get markDone;

  /// No description provided for @matTimePerWeek.
  ///
  /// In en, this message translates to:
  /// **'Mat time per week'**
  String get matTimePerWeek;

  /// No description provided for @matchedLastTime.
  ///
  /// In en, this message translates to:
  /// **'Matched last time'**
  String get matchedLastTime;

  /// No description provided for @may.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get may;

  /// No description provided for @mean.
  ///
  /// In en, this message translates to:
  /// **'Mean'**
  String get mean;

  /// No description provided for @meanHR.
  ///
  /// In en, this message translates to:
  /// **'Mean HR'**
  String get meanHR;

  /// No description provided for @meanSleepingHR.
  ///
  /// In en, this message translates to:
  /// **'Mean sleeping HR'**
  String get meanSleepingHR;

  /// No description provided for @meanAllNights.
  ///
  /// In en, this message translates to:
  /// **'Mean, all nights'**
  String get meanAllNights;

  /// No description provided for @meanLast7.
  ///
  /// In en, this message translates to:
  /// **'Mean, last 7'**
  String get meanLast7;

  /// No description provided for @measured.
  ///
  /// In en, this message translates to:
  /// **'Measured'**
  String get measured;

  /// No description provided for @measuredByTheStrap.
  ///
  /// In en, this message translates to:
  /// **'measured by the strap'**
  String get measuredByTheStrap;

  /// No description provided for @measuredByP0WithP1OwnMethods.
  ///
  /// In en, this message translates to:
  /// **'Measured by {p0} with {p1} own methods, before TANS. '**
  String measuredByP0WithP1OwnMethods(String p0, String p1);

  /// No description provided for @measuredFromYourStrap.
  ///
  /// In en, this message translates to:
  /// **'Measured from your strap'**
  String get measuredFromYourStrap;

  /// No description provided for @measuredUntilP0WhenTheStrapCame.
  ///
  /// In en, this message translates to:
  /// **'Measured until {p0}, when the strap came off your wrist.'**
  String measuredUntilP0WhenTheStrapCame(String p0);

  /// No description provided for @measuredUntilP0WhenTheStrapP1.
  ///
  /// In en, this message translates to:
  /// **'Measured until {p0}, when the strap {p1}.'**
  String measuredUntilP0WhenTheStrapP1(String p0, String p1);

  /// No description provided for @measurements.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get measurements;

  /// No description provided for @median.
  ///
  /// In en, this message translates to:
  /// **'Median'**
  String get median;

  /// No description provided for @medianBaevskyIndex.
  ///
  /// In en, this message translates to:
  /// **'Median Baevsky index'**
  String get medianBaevskyIndex;

  /// No description provided for @medianOfP0.
  ///
  /// In en, this message translates to:
  /// **'median of {p0}'**
  String medianOfP0(String p0);

  /// No description provided for @memoryFilling.
  ///
  /// In en, this message translates to:
  /// **'Memory filling'**
  String get memoryFilling;

  /// No description provided for @method.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get method;

  /// No description provided for @metricsTestRMSSDP0MsExpectedP1.
  ///
  /// In en, this message translates to:
  /// **'Metrics test RMSSD {p0} ms (expected {p1}). Protocol CRC-8 {p2}.'**
  String metricsTestRMSSDP0MsExpectedP1(String p0, String p1, String p2);

  /// No description provided for @middleBack.
  ///
  /// In en, this message translates to:
  /// **'middle back'**
  String get middleBack;

  /// No description provided for @min.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get min;

  /// No description provided for @minOnTheMat.
  ///
  /// In en, this message translates to:
  /// **'min on the mat'**
  String get minOnTheMat;

  /// No description provided for @minStressed.
  ///
  /// In en, this message translates to:
  /// **'min stressed'**
  String get minStressed;

  /// No description provided for @minMax.
  ///
  /// In en, this message translates to:
  /// **'Min – max'**
  String get minMax;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get minutes;

  /// No description provided for @minutesEach.
  ///
  /// In en, this message translates to:
  /// **'Minutes each'**
  String get minutesEach;

  /// No description provided for @minutesWithDataP0HoursFilledIn.
  ///
  /// In en, this message translates to:
  /// **'minutes with data: {p0} hours filled in'**
  String minutesWithDataP0HoursFilledIn(String p0);

  /// No description provided for @mobility.
  ///
  /// In en, this message translates to:
  /// **'Mobility'**
  String get mobility;

  /// No description provided for @moderateEquivalentWHO150300Wk.
  ///
  /// In en, this message translates to:
  /// **'moderate-equivalent, WHO 150–300/wk'**
  String get moderateEquivalentWHO150300Wk;

  /// No description provided for @mon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get mon;

  /// No description provided for @monP0SunP1.
  ///
  /// In en, this message translates to:
  /// **'Mon {p0} – Sun {p1}'**
  String monP0SunP1(String p0, String p1);

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @morning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get morning;

  /// No description provided for @morningAgainstTheForecastAndYourNights.
  ///
  /// In en, this message translates to:
  /// **'morning against the forecast, and your nights against your history. It fills in as you use TANS.'**
  String get morningAgainstTheForecastAndYourNights;

  /// No description provided for @morningLevelLastNightSHRVResting.
  ///
  /// In en, this message translates to:
  /// **'Morning level: last night\'s HRV, resting heart rate and breathing compared with your previous '**
  String get morningLevelLastNightSHRVResting;

  /// No description provided for @morningLevels.
  ///
  /// In en, this message translates to:
  /// **'Morning levels'**
  String get morningLevels;

  /// No description provided for @morningReserve.
  ///
  /// In en, this message translates to:
  /// **'Morning Reserve'**
  String get morningReserve;

  /// No description provided for @morningScore.
  ///
  /// In en, this message translates to:
  /// **'Morning score'**
  String get morningScore;

  /// No description provided for @morningWeight.
  ///
  /// In en, this message translates to:
  /// **'Morning weight'**
  String get morningWeight;

  /// No description provided for @mostDeepSleepCameInTheFirst.
  ///
  /// In en, this message translates to:
  /// **'Most deep sleep came in the first third of the night, as it should.'**
  String get mostDeepSleepCameInTheFirst;

  /// No description provided for @mostLikely.
  ///
  /// In en, this message translates to:
  /// **'Most likely'**
  String get mostLikely;

  /// No description provided for @mostUsed.
  ///
  /// In en, this message translates to:
  /// **'Most used'**
  String get mostUsed;

  /// No description provided for @mostlyBottom.
  ///
  /// In en, this message translates to:
  /// **'Mostly bottom'**
  String get mostlyBottom;

  /// No description provided for @mostlyCalm.
  ///
  /// In en, this message translates to:
  /// **'mostly calm'**
  String get mostlyCalm;

  /// No description provided for @mostlyDefending.
  ///
  /// In en, this message translates to:
  /// **'Mostly defending'**
  String get mostlyDefending;

  /// No description provided for @mostlyTop.
  ///
  /// In en, this message translates to:
  /// **'Mostly top'**
  String get mostlyTop;

  /// No description provided for @motionFitnessIsOff.
  ///
  /// In en, this message translates to:
  /// **'Motion & Fitness is off'**
  String get motionFitnessIsOff;

  /// No description provided for @motionAndHeartRateAgree.
  ///
  /// In en, this message translates to:
  /// **'Motion and heart rate agree'**
  String get motionAndHeartRateAgree;

  /// No description provided for @motionAndHeartRateDisagree.
  ///
  /// In en, this message translates to:
  /// **'Motion and heart rate disagree'**
  String get motionAndHeartRateDisagree;

  /// No description provided for @motionCaptures.
  ///
  /// In en, this message translates to:
  /// **'Motion captures'**
  String get motionCaptures;

  /// No description provided for @motionDuringActivity.
  ///
  /// In en, this message translates to:
  /// **'Motion during activity'**
  String get motionDuringActivity;

  /// No description provided for @motionOff.
  ///
  /// In en, this message translates to:
  /// **'Motion off'**
  String get motionOff;

  /// No description provided for @motionOnly.
  ///
  /// In en, this message translates to:
  /// **'Motion only'**
  String get motionOnly;

  /// No description provided for @mount.
  ///
  /// In en, this message translates to:
  /// **'Mount'**
  String get mount;

  /// No description provided for @moveP0To.
  ///
  /// In en, this message translates to:
  /// **'Move {p0} to…'**
  String moveP0To(String p0);

  /// No description provided for @movement.
  ///
  /// In en, this message translates to:
  /// **'Movement'**
  String get movement;

  /// No description provided for @movementCommutes.
  ///
  /// In en, this message translates to:
  /// **'movement, commutes'**
  String get movementCommutes;

  /// No description provided for @movesEarlierOnceTheSessionIsDone.
  ///
  /// In en, this message translates to:
  /// **'moves earlier once the session is done'**
  String get movesEarlierOnceTheSessionIsDone;

  /// No description provided for @movingTime.
  ///
  /// In en, this message translates to:
  /// **'Moving time'**
  String get movingTime;

  /// No description provided for @movingWithoutAPlan.
  ///
  /// In en, this message translates to:
  /// **'Moving, without a plan.'**
  String get movingWithoutAPlan;

  /// No description provided for @muscle.
  ///
  /// In en, this message translates to:
  /// **'Muscle'**
  String get muscle;

  /// No description provided for @n10P0.
  ///
  /// In en, this message translates to:
  /// **'N10@{p0}'**
  String n10P0(String p0);

  /// No description provided for @n11P0.
  ///
  /// In en, this message translates to:
  /// **'N11:{p0}'**
  String n11P0(String p0);

  /// No description provided for @n11P0P1.
  ///
  /// In en, this message translates to:
  /// **'N11@{p0}@{p1}'**
  String n11P0P1(String p0, String p1);

  /// No description provided for @n12P0.
  ///
  /// In en, this message translates to:
  /// **'N12@{p0}'**
  String n12P0(String p0);

  /// No description provided for @n14P0.
  ///
  /// In en, this message translates to:
  /// **'N14@{p0}'**
  String n14P0(String p0);

  /// No description provided for @n15P0.
  ///
  /// In en, this message translates to:
  /// **'N15:{p0}'**
  String n15P0(String p0);

  /// No description provided for @n15P02.
  ///
  /// In en, this message translates to:
  /// **'N15@{p0}'**
  String n15P02(String p0);

  /// No description provided for @n16P0.
  ///
  /// In en, this message translates to:
  /// **'N16@{p0}'**
  String n16P0(String p0);

  /// No description provided for @n17P0.
  ///
  /// In en, this message translates to:
  /// **'N17@{p0}'**
  String n17P0(String p0);

  /// No description provided for @n1P0.
  ///
  /// In en, this message translates to:
  /// **'N1@{p0}'**
  String n1P0(String p0);

  /// No description provided for @n2P0.
  ///
  /// In en, this message translates to:
  /// **'N2@{p0}'**
  String n2P0(String p0);

  /// No description provided for @n3P0.
  ///
  /// In en, this message translates to:
  /// **'N3@{p0}'**
  String n3P0(String p0);

  /// No description provided for @n4P0.
  ///
  /// In en, this message translates to:
  /// **'N4@{p0}'**
  String n4P0(String p0);

  /// No description provided for @n6P0.
  ///
  /// In en, this message translates to:
  /// **'N6@{p0}'**
  String n6P0(String p0);

  /// No description provided for @n7P0.
  ///
  /// In en, this message translates to:
  /// **'N7@{p0}'**
  String n7P0(String p0);

  /// No description provided for @n8P0.
  ///
  /// In en, this message translates to:
  /// **'N8@{p0}'**
  String n8P0(String p0);

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @nameIt.
  ///
  /// In en, this message translates to:
  /// **'Name it'**
  String get nameIt;

  /// No description provided for @nameItOnceItIsRecognisedFrom.
  ///
  /// In en, this message translates to:
  /// **'Name it once; it is recognised from then on'**
  String get nameItOnceItIsRecognisedFrom;

  /// No description provided for @nameTheRoute.
  ///
  /// In en, this message translates to:
  /// **'Name the route'**
  String get nameTheRoute;

  /// No description provided for @nameThisPlace.
  ///
  /// In en, this message translates to:
  /// **'Name this place'**
  String get nameThisPlace;

  /// No description provided for @nameWhereIAm.
  ///
  /// In en, this message translates to:
  /// **'Name where I am'**
  String get nameWhereIAm;

  /// No description provided for @nameWhereYouAreNowIfYou.
  ///
  /// In en, this message translates to:
  /// **'Name where you are now, if you are still there'**
  String get nameWhereYouAreNowIfYou;

  /// No description provided for @nameEGCultIndiranagar.
  ///
  /// In en, this message translates to:
  /// **'Name, e.g. Cult Indiranagar'**
  String get nameEGCultIndiranagar;

  /// No description provided for @nap.
  ///
  /// In en, this message translates to:
  /// **'Nap'**
  String get nap;

  /// No description provided for @nearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get nearby;

  /// No description provided for @nearbyStraps.
  ///
  /// In en, this message translates to:
  /// **'Nearby straps'**
  String get nearbyStraps;

  /// No description provided for @neck.
  ///
  /// In en, this message translates to:
  /// **'Neck'**
  String get neck;

  /// No description provided for @neededForCaloriesAndLoad.
  ///
  /// In en, this message translates to:
  /// **'Needed for calories and Load.'**
  String get neededForCaloriesAndLoad;

  /// No description provided for @needs2HOffTheCharger.
  ///
  /// In en, this message translates to:
  /// **'needs 2 h off the charger'**
  String get needs2HOffTheCharger;

  /// No description provided for @needs7NightsInARow.
  ///
  /// In en, this message translates to:
  /// **'needs 7 nights in a row'**
  String get needs7NightsInARow;

  /// No description provided for @needsAClearStop.
  ///
  /// In en, this message translates to:
  /// **'needs a clear stop'**
  String get needsAClearStop;

  /// No description provided for @needsMotion.
  ///
  /// In en, this message translates to:
  /// **'needs Motion'**
  String get needsMotion;

  /// No description provided for @neverReachedTheMacDroppedAfter14.
  ///
  /// In en, this message translates to:
  /// **'Never reached the Mac (dropped after 14 days): {p0}. '**
  String neverReachedTheMacDroppedAfter14(String p0);

  /// No description provided for @newBest.
  ///
  /// In en, this message translates to:
  /// **'New best'**
  String get newBest;

  /// No description provided for @newMove2.
  ///
  /// In en, this message translates to:
  /// **'New move'**
  String get newMove2;

  /// No description provided for @newProgram.
  ///
  /// In en, this message translates to:
  /// **'New program'**
  String get newProgram;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @nextExercise.
  ///
  /// In en, this message translates to:
  /// **'Next exercise'**
  String get nextExercise;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @nextSetP0P1.
  ///
  /// In en, this message translates to:
  /// **'Next · set {p0} · {p1}'**
  String nextSetP0P1(String p0, String p1);

  /// No description provided for @nextP0.
  ///
  /// In en, this message translates to:
  /// **'Next · {p0}'**
  String nextP0(String p0);

  /// No description provided for @nextLaterToday.
  ///
  /// In en, this message translates to:
  /// **'Next, later today'**
  String get nextLaterToday;

  /// No description provided for @nextToday.
  ///
  /// In en, this message translates to:
  /// **'Next, today'**
  String get nextToday;

  /// No description provided for @nextRoundP0P1.
  ///
  /// In en, this message translates to:
  /// **'Next: round {p0}{p1}'**
  String nextRoundP0P1(String p0, String p1);

  /// No description provided for @nightOfP0.
  ///
  /// In en, this message translates to:
  /// **'Night of {p0}'**
  String nightOfP0(String p0);

  /// No description provided for @nightOfP0P1.
  ///
  /// In en, this message translates to:
  /// **'Night of {p0} {p1}'**
  String nightOfP0P1(String p0, String p1);

  /// No description provided for @nightTo.
  ///
  /// In en, this message translates to:
  /// **'Night to'**
  String get nightTo;

  /// No description provided for @nightVsDayHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Night vs day heart rate'**
  String get nightVsDayHeartRate;

  /// No description provided for @nights.
  ///
  /// In en, this message translates to:
  /// **'Nights'**
  String get nights;

  /// No description provided for @nightsOfYourHistoryItShowsWhether.
  ///
  /// In en, this message translates to:
  /// **'nights of your history. It shows whether the shares are plausible for you, not whether each 30 seconds is '**
  String get nightsOfYourHistoryItShowsWhether;

  /// No description provided for @nightsDaysTrainingPlaces.
  ///
  /// In en, this message translates to:
  /// **'Nights, days, training, places'**
  String get nightsDaysTrainingPlaces;

  /// No description provided for @nightsFailedAfterP0MsAppP1.
  ///
  /// In en, this message translates to:
  /// **'nights: failed after {p0} ms (app {p1}): {p2}'**
  String nightsFailedAfterP0MsAppP1(String p0, String p1, String p2);

  /// No description provided for @nightsUpdatedInP0MsAppP1.
  ///
  /// In en, this message translates to:
  /// **'nights: updated in {p0} ms (app {p1})'**
  String nightsUpdatedInP0MsAppP1(String p0, String p1);

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @noAnswersYetTapAnActivityOn.
  ///
  /// In en, this message translates to:
  /// **'No answers yet. Tap an activity on the timeline and say what it was.'**
  String get noAnswersYetTapAnActivityOn;

  /// No description provided for @noBreaksInSleepOf30Seconds.
  ///
  /// In en, this message translates to:
  /// **'No breaks in sleep of 30 seconds or more.'**
  String get noBreaksInSleepOf30Seconds;

  /// No description provided for @noCounter.
  ///
  /// In en, this message translates to:
  /// **'no counter'**
  String get noCounter;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'no data'**
  String get noData;

  /// No description provided for @noData2.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noData2;

  /// No description provided for @noDataP0.
  ///
  /// In en, this message translates to:
  /// **'No data: {p0}'**
  String noDataP0(String p0);

  /// No description provided for @noEffect.
  ///
  /// In en, this message translates to:
  /// **'no effect'**
  String get noEffect;

  /// No description provided for @noEnergyWasStoredForThisDay.
  ///
  /// In en, this message translates to:
  /// **'No energy was stored for this day.'**
  String get noEnergyWasStoredForThisDay;

  /// No description provided for @noExportFiles.
  ///
  /// In en, this message translates to:
  /// **'no export files'**
  String get noExportFiles;

  /// No description provided for @noGapsInTheLast14Days.
  ///
  /// In en, this message translates to:
  /// **'No gaps in the last 14 days'**
  String get noGapsInTheLast14Days;

  /// No description provided for @noNightSinceP0.
  ///
  /// In en, this message translates to:
  /// **'No night since · {p0}'**
  String noNightSinceP0(String p0);

  /// No description provided for @noNightToReadSinceP0Your.
  ///
  /// In en, this message translates to:
  /// **'No night to read since {p0}: your strap has not been seen.'**
  String noNightToReadSinceP0Your(String p0);

  /// No description provided for @noNightToReadSinceP0Your2.
  ///
  /// In en, this message translates to:
  /// **'No night to read since {p0}: your strap was off your wrist.'**
  String noNightToReadSinceP0Your2(String p0);

  /// No description provided for @noNightToReadSinceP0Your3.
  ///
  /// In en, this message translates to:
  /// **'No night to read since {p0}: your strap {p1}.'**
  String noNightToReadSinceP0Your3(String p0, String p1);

  /// No description provided for @noNightYet.
  ///
  /// In en, this message translates to:
  /// **'No night yet.'**
  String get noNightYet;

  /// No description provided for @noPlaceRecorded.
  ///
  /// In en, this message translates to:
  /// **'No place recorded'**
  String get noPlaceRecorded;

  /// No description provided for @noPlates.
  ///
  /// In en, this message translates to:
  /// **'No plates'**
  String get noPlates;

  /// No description provided for @noSessionsInThisPeriod.
  ///
  /// In en, this message translates to:
  /// **'No sessions in this period.'**
  String get noSessionsInThisPeriod;

  /// No description provided for @noStepsRecordedYet.
  ///
  /// In en, this message translates to:
  /// **'no steps recorded yet'**
  String get noStepsRecordedYet;

  /// No description provided for @noStrapYet.
  ///
  /// In en, this message translates to:
  /// **'No strap yet'**
  String get noStrapYet;

  /// No description provided for @noSubs.
  ///
  /// In en, this message translates to:
  /// **'No subs'**
  String get noSubs;

  /// No description provided for @noTrackOrRoutePointsInThat.
  ///
  /// In en, this message translates to:
  /// **'No track or route points in that file'**
  String get noTrackOrRoutePointsInThat;

  /// No description provided for @noWHOOPStrapFoundYet.
  ///
  /// In en, this message translates to:
  /// **'No WHOOP strap found yet'**
  String get noWHOOPStrapFoundYet;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @noneNeeded.
  ///
  /// In en, this message translates to:
  /// **'none needed'**
  String get noneNeeded;

  /// No description provided for @noneYet.
  ///
  /// In en, this message translates to:
  /// **'none yet'**
  String get noneYet;

  /// No description provided for @noneYet2.
  ///
  /// In en, this message translates to:
  /// **'None yet.'**
  String get noneYet2;

  /// No description provided for @noneNothingToTap.
  ///
  /// In en, this message translates to:
  /// **'none · nothing to tap'**
  String get noneNothingToTap;

  /// No description provided for @noneFollowTheTargetAsItIs.
  ///
  /// In en, this message translates to:
  /// **'None: follow the target as it is'**
  String get noneFollowTheTargetAsItIs;

  /// No description provided for @normal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get normal;

  /// No description provided for @notAMedicalDevice.
  ///
  /// In en, this message translates to:
  /// **'Not a medical device.'**
  String get notAMedicalDevice;

  /// No description provided for @notAskedYet.
  ///
  /// In en, this message translates to:
  /// **'Not asked yet'**
  String get notAskedYet;

  /// No description provided for @notCharging.
  ///
  /// In en, this message translates to:
  /// **'not charging'**
  String get notCharging;

  /// No description provided for @notCheckedYet.
  ///
  /// In en, this message translates to:
  /// **'Not checked yet'**
  String get notCheckedYet;

  /// No description provided for @notConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get notConnected;

  /// No description provided for @notCountedP0P1.
  ///
  /// In en, this message translates to:
  /// **'Not counted: {p0}{p1}'**
  String notCountedP0P1(String p0, String p1);

  /// No description provided for @notDoneYet.
  ///
  /// In en, this message translates to:
  /// **'Not done yet'**
  String get notDoneYet;

  /// No description provided for @notDownloadedYet2.
  ///
  /// In en, this message translates to:
  /// **'not downloaded yet'**
  String get notDownloadedYet2;

  /// No description provided for @notEnoughChangeYetToCallIt.
  ///
  /// In en, this message translates to:
  /// **'Not enough change yet to call it fitter.'**
  String get notEnoughChangeYetToCallIt;

  /// No description provided for @notEnoughCleanHeartbeatsLastNightTo.
  ///
  /// In en, this message translates to:
  /// **'Not enough clean heartbeats last night to measure this.'**
  String get notEnoughCleanHeartbeatsLastNightTo;

  /// No description provided for @notEnoughFreeSpaceToSaveThe.
  ///
  /// In en, this message translates to:
  /// **'Not enough free space to save the current data first.'**
  String get notEnoughFreeSpaceToSaveThe;

  /// No description provided for @notEnoughFreeSpaceNeedsP0.
  ///
  /// In en, this message translates to:
  /// **'Not enough free space: needs {p0}.'**
  String notEnoughFreeSpaceNeedsP0(String p0);

  /// No description provided for @notInTheExport.
  ///
  /// In en, this message translates to:
  /// **'Not in the export'**
  String get notInTheExport;

  /// No description provided for @notMeasured2.
  ///
  /// In en, this message translates to:
  /// **'Not measured'**
  String get notMeasured2;

  /// No description provided for @notMeasured3.
  ///
  /// In en, this message translates to:
  /// **'not measured'**
  String get notMeasured3;

  /// No description provided for @notMeasuredTodayStrapFlat.
  ///
  /// In en, this message translates to:
  /// **'Not measured today: strap flat'**
  String get notMeasuredTodayStrapFlat;

  /// No description provided for @notMeasuredYetToday.
  ///
  /// In en, this message translates to:
  /// **'Not measured yet today'**
  String get notMeasuredYetToday;

  /// No description provided for @notMeasuredP0.
  ///
  /// In en, this message translates to:
  /// **'Not measured: {p0}'**
  String notMeasuredP0(String p0);

  /// No description provided for @notPartOfTheWebBuild.
  ///
  /// In en, this message translates to:
  /// **'not part of the web build'**
  String get notPartOfTheWebBuild;

  /// No description provided for @notRunningP0P1P2.
  ///
  /// In en, this message translates to:
  /// **'not running {p0} → {p1} ({p2})'**
  String notRunningP0P1P2(String p0, String p1, String p2);

  /// No description provided for @notSeen.
  ///
  /// In en, this message translates to:
  /// **'Not seen'**
  String get notSeen;

  /// No description provided for @notThisWeek.
  ///
  /// In en, this message translates to:
  /// **'not this week'**
  String get notThisWeek;

  /// No description provided for @notTraining.
  ///
  /// In en, this message translates to:
  /// **'not training'**
  String get notTraining;

  /// No description provided for @notYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get notYet;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @noteForP0.
  ///
  /// In en, this message translates to:
  /// **'Note for {p0}'**
  String noteForP0(String p0);

  /// No description provided for @notedForLastNight.
  ///
  /// In en, this message translates to:
  /// **'Noted for last night'**
  String get notedForLastNight;

  /// No description provided for @notedForToday.
  ///
  /// In en, this message translates to:
  /// **'Noted for today'**
  String get notedForToday;

  /// No description provided for @notedForP0.
  ///
  /// In en, this message translates to:
  /// **'Noted for {p0}'**
  String notedForP0(String p0);

  /// No description provided for @notedP0.
  ///
  /// In en, this message translates to:
  /// **'Noted: {p0}'**
  String notedP0(String p0);

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @notesHowYouFeltAnyPainOr.
  ///
  /// In en, this message translates to:
  /// **'Notes: how you felt, any pain or tweak (optional)'**
  String get notesHowYouFeltAnyPainOr;

  /// No description provided for @nothingHurts.
  ///
  /// In en, this message translates to:
  /// **'Nothing hurts'**
  String get nothingHurts;

  /// No description provided for @nothingImportedYetAddAWHOOPOr.
  ///
  /// In en, this message translates to:
  /// **'Nothing imported yet. Add a WHOOP or NOOP export under You › Bring your history.'**
  String get nothingImportedYetAddAWHOOPOr;

  /// No description provided for @nothingLeavesItUnlessYouExportIt.
  ///
  /// In en, this message translates to:
  /// **'Nothing leaves it unless you export it.'**
  String get nothingLeavesItUnlessYouExportIt;

  /// No description provided for @nothingMeasuredYetEachNightYouWear.
  ///
  /// In en, this message translates to:
  /// **'Nothing measured yet. Each night you wear the strap adds a point here.'**
  String get nothingMeasuredYetEachNightYouWear;

  /// No description provided for @nothingMeasuredP0WeekP1.
  ///
  /// In en, this message translates to:
  /// **'Nothing measured {p0} week{p1}.'**
  String nothingMeasuredP0WeekP1(String p0, String p1);

  /// No description provided for @nothingOf10MinutesOrMoreAbove.
  ///
  /// In en, this message translates to:
  /// **'Nothing of 10 minutes or more above a brisk walk yet today.'**
  String get nothingOf10MinutesOrMoreAbove;

  /// No description provided for @nothingPickedYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing picked yet'**
  String get nothingPickedYet;

  /// No description provided for @nothingRecordedThisDay.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded this day.'**
  String get nothingRecordedThisDay;

  /// No description provided for @nothingToLoad.
  ///
  /// In en, this message translates to:
  /// **'Nothing to load'**
  String get nothingToLoad;

  /// No description provided for @nothingUnusualThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Nothing unusual this week.'**
  String get nothingUnusualThisWeek;

  /// No description provided for @nothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet'**
  String get nothingYet;

  /// No description provided for @nothingYet2.
  ///
  /// In en, this message translates to:
  /// **'nothing yet'**
  String get nothingYet2;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notifyP0.
  ///
  /// In en, this message translates to:
  /// **'notify: {p0}'**
  String notifyP0(String p0);

  /// No description provided for @nov.
  ///
  /// In en, this message translates to:
  /// **'Nov'**
  String get nov;

  /// No description provided for @november.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get november;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get now;

  /// No description provided for @now2.
  ///
  /// In en, this message translates to:
  /// **'Now.'**
  String get now2;

  /// No description provided for @numbersSportsScienceTracksForAdaptationAnd.
  ///
  /// In en, this message translates to:
  /// **'numbers sports science tracks for adaptation and fatigue.'**
  String get numbersSportsScienceTracksForAdaptationAnd;

  /// No description provided for @nutrition.
  ///
  /// In en, this message translates to:
  /// **'Nutrition'**
  String get nutrition;

  /// No description provided for @oct.
  ///
  /// In en, this message translates to:
  /// **'Oct'**
  String get oct;

  /// No description provided for @october.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get october;

  /// No description provided for @ofItSoItIsRepaidOver.
  ///
  /// In en, this message translates to:
  /// **'of it, so it is repaid over about a week.'**
  String get ofItSoItIsRepaidOver;

  /// No description provided for @ofRaisedHeartRateBanisterImpulseTomorrow.
  ///
  /// In en, this message translates to:
  /// **'of raised heart rate (Banister impulse). Tomorrow\'s range: fitted on 753 day pairs of one person\'s '**
  String get ofRaisedHeartRateBanisterImpulseTomorrow;

  /// No description provided for @ofP02.
  ///
  /// In en, this message translates to:
  /// **'of {p0}'**
  String ofP02(String p0);

  /// No description provided for @ofP0Km.
  ///
  /// In en, this message translates to:
  /// **'of {p0} km'**
  String ofP0Km(String p0);

  /// No description provided for @ofP0Needed.
  ///
  /// In en, this message translates to:
  /// **'of {p0} needed'**
  String ofP0Needed(String p0);

  /// No description provided for @ofP0ScoredWhileStillP1Calm.
  ///
  /// In en, this message translates to:
  /// **'Of {p0} scored while still, {p1} calm and '**
  String ofP0ScoredWhileStillP1Calm(String p0, String p1);

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @offAtBedtime.
  ///
  /// In en, this message translates to:
  /// **'Off at bedtime'**
  String get offAtBedtime;

  /// No description provided for @offRouteP0MAway.
  ///
  /// In en, this message translates to:
  /// **'Off route, {p0} m away'**
  String offRouteP0MAway(String p0);

  /// No description provided for @offRoute.
  ///
  /// In en, this message translates to:
  /// **'Off route.'**
  String get offRoute;

  /// No description provided for @offWrist.
  ///
  /// In en, this message translates to:
  /// **'off wrist'**
  String get offWrist;

  /// No description provided for @offYourWrist.
  ///
  /// In en, this message translates to:
  /// **'off your wrist'**
  String get offYourWrist;

  /// No description provided for @offYourWrist2.
  ///
  /// In en, this message translates to:
  /// **'Off your wrist'**
  String get offYourWrist2;

  /// No description provided for @offYourWristSynced0829.
  ///
  /// In en, this message translates to:
  /// **'Off your wrist · synced 08:29'**
  String get offYourWristSynced0829;

  /// No description provided for @offYourWristP0.
  ///
  /// In en, this message translates to:
  /// **'Off your wrist{p0}'**
  String offYourWristP0(String p0);

  /// No description provided for @offPutItOn.
  ///
  /// In en, this message translates to:
  /// **'Off, put it on'**
  String get offPutItOn;

  /// No description provided for @office.
  ///
  /// In en, this message translates to:
  /// **'Office'**
  String get office;

  /// No description provided for @onSleepSCardsUntilSANDHas.
  ///
  /// In en, this message translates to:
  /// **'on Sleep\'s cards, until TANS has 30 nights of its own. The Data cards show them before '**
  String get onSleepSCardsUntilSANDHas;

  /// No description provided for @onStrap.
  ///
  /// In en, this message translates to:
  /// **'on strap'**
  String get onStrap;

  /// No description provided for @onTheMat.
  ///
  /// In en, this message translates to:
  /// **'on the mat'**
  String get onTheMat;

  /// No description provided for @onThisPhone.
  ///
  /// In en, this message translates to:
  /// **'On this phone'**
  String get onThisPhone;

  /// No description provided for @onYourWHOOPHistory175Points.
  ///
  /// In en, this message translates to:
  /// **'on your WHOOP history: 17.5 points'**
  String get onYourWHOOPHistory175Points;

  /// No description provided for @onYourWrist.
  ///
  /// In en, this message translates to:
  /// **'on your wrist'**
  String get onYourWrist;

  /// No description provided for @onYourWrist2.
  ///
  /// In en, this message translates to:
  /// **'On your wrist'**
  String get onYourWrist2;

  /// No description provided for @onYourWristSynced0829.
  ///
  /// In en, this message translates to:
  /// **'On your wrist · synced 08:29'**
  String get onYourWristSynced0829;

  /// No description provided for @onP02.
  ///
  /// In en, this message translates to:
  /// **'on {p0}'**
  String onP02(String p0);

  /// No description provided for @onNotCharging.
  ///
  /// In en, this message translates to:
  /// **'On, not charging'**
  String get onNotCharging;

  /// No description provided for @one.
  ///
  /// In en, this message translates to:
  /// **'One'**
  String get one;

  /// No description provided for @oneBarPerNightDashedLinesAre.
  ///
  /// In en, this message translates to:
  /// **'One bar per night; dashed lines are your usual times'**
  String get oneBarPerNightDashedLinesAre;

  /// No description provided for @oneFileWithAllYourNightsDays.
  ///
  /// In en, this message translates to:
  /// **'One file with all your nights, days, sessions and settings. Open it on your Mac with TANS\'s tools, or keep it as a backup.'**
  String get oneFileWithAllYourNightsDays;

  /// No description provided for @oneNightPerDayTheOneYou.
  ///
  /// In en, this message translates to:
  /// **'One night per day, the one you woke from. Where both exports have a day, WHOOP\'s row is kept. '**
  String get oneNightPerDayTheOneYou;

  /// No description provided for @oneTarget.
  ///
  /// In en, this message translates to:
  /// **'One target'**
  String get oneTarget;

  /// No description provided for @oneWakeUp.
  ///
  /// In en, this message translates to:
  /// **'One wake-up'**
  String get oneWakeUp;

  /// No description provided for @oneP0NightButYour7Night.
  ///
  /// In en, this message translates to:
  /// **'One {p0} night, but your 7-night average is still inside your normal.'**
  String oneP0NightButYour7Night(String p0);

  /// No description provided for @onlyAfterCompletingEverySet.
  ///
  /// In en, this message translates to:
  /// **'Only after completing every set'**
  String get onlyAfterCompletingEverySet;

  /// No description provided for @onset.
  ///
  /// In en, this message translates to:
  /// **'Onset'**
  String get onset;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @openMat.
  ///
  /// In en, this message translates to:
  /// **'Open mat'**
  String get openMat;

  /// No description provided for @openRoundsOfP0P1RestUntil.
  ///
  /// In en, this message translates to:
  /// **'Open rounds of {p0}, {p1} rest, until you stop'**
  String openRoundsOfP0P1RestUntil(String p0, String p1);

  /// No description provided for @openSANDToDownloadYourStrap.
  ///
  /// In en, this message translates to:
  /// **'Open TANS to download your strap'**
  String get openSANDToDownloadYourStrap;

  /// No description provided for @openSession.
  ///
  /// In en, this message translates to:
  /// **'Open session'**
  String get openSession;

  /// No description provided for @openSourceAGPL30.
  ///
  /// In en, this message translates to:
  /// **'Open source, AGPL-3.0'**
  String get openSourceAGPL30;

  /// No description provided for @openStrap.
  ///
  /// In en, this message translates to:
  /// **'Open Strap'**
  String get openStrap;

  /// No description provided for @openSummary.
  ///
  /// In en, this message translates to:
  /// **'Open summary'**
  String get openSummary;

  /// No description provided for @openTheSession.
  ///
  /// In en, this message translates to:
  /// **'Open the session'**
  String get openTheSession;

  /// No description provided for @openingHero.
  ///
  /// In en, this message translates to:
  /// **'opening hero'**
  String get openingHero;

  /// No description provided for @orSomethingElse.
  ///
  /// In en, this message translates to:
  /// **'Or something else'**
  String get orSomethingElse;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @otherAppData.
  ///
  /// In en, this message translates to:
  /// **'Other app data'**
  String get otherAppData;

  /// No description provided for @otherItem.
  ///
  /// In en, this message translates to:
  /// **'Other item'**
  String get otherItem;

  /// No description provided for @otherNumber.
  ///
  /// In en, this message translates to:
  /// **'Other number'**
  String get otherNumber;

  /// No description provided for @over7Nights.
  ///
  /// In en, this message translates to:
  /// **'over 7 nights'**
  String get over7Nights;

  /// No description provided for @overP0P1TheWHOOPRangeIs.
  ///
  /// In en, this message translates to:
  /// **'Over {p0} {p1}. The WHOOP range is the middle half of 804 '**
  String overP0P1TheWHOOPRangeIs(String p0, String p1);

  /// No description provided for @overnightRefill.
  ///
  /// In en, this message translates to:
  /// **'Overnight refill'**
  String get overnightRefill;

  /// No description provided for @overnightRefillEveryNumber.
  ///
  /// In en, this message translates to:
  /// **'Overnight refill: every number'**
  String get overnightRefillEveryNumber;

  /// No description provided for @p10P90.
  ///
  /// In en, this message translates to:
  /// **'P10 – P90'**
  String get p10P90;

  /// No description provided for @pace.
  ///
  /// In en, this message translates to:
  /// **'Pace'**
  String get pace;

  /// No description provided for @paceAtASetHeartRateNeeds.
  ///
  /// In en, this message translates to:
  /// **'Pace at a set heart rate needs two runs with the strap.'**
  String get paceAtASetHeartRateNeeds;

  /// No description provided for @paceAtP0BpmEachRun.
  ///
  /// In en, this message translates to:
  /// **'Pace at {p0} bpm, each run'**
  String paceAtP0BpmEachRun(String p0);

  /// No description provided for @paceNow.
  ///
  /// In en, this message translates to:
  /// **'Pace now'**
  String get paceNow;

  /// No description provided for @paceP0PerKilometre.
  ///
  /// In en, this message translates to:
  /// **'Pace {p0} per kilometre.'**
  String paceP0PerKilometre(String p0);

  /// No description provided for @packingP0Percent.
  ///
  /// In en, this message translates to:
  /// **'Packing {p0} percent'**
  String packingP0Percent(String p0);

  /// No description provided for @packingP0.
  ///
  /// In en, this message translates to:
  /// **'Packing · {p0} %'**
  String packingP0(String p0);

  /// No description provided for @pairYourStrap.
  ///
  /// In en, this message translates to:
  /// **'Pair your strap'**
  String get pairYourStrap;

  /// No description provided for @pairYourStrapThenWearItTonight.
  ///
  /// In en, this message translates to:
  /// **'Pair your strap, then wear it tonight.'**
  String get pairYourStrapThenWearItTonight;

  /// No description provided for @pass.
  ///
  /// In en, this message translates to:
  /// **'Pass'**
  String get pass;

  /// No description provided for @passed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get passed;

  /// No description provided for @passedSANDSNumbersMatchTheReference.
  ///
  /// In en, this message translates to:
  /// **'Passed. TANS\'s numbers match the reference test.'**
  String get passedSANDSNumbersMatchTheReference;

  /// No description provided for @passing.
  ///
  /// In en, this message translates to:
  /// **'Passing'**
  String get passing;

  /// No description provided for @pastYourUsual.
  ///
  /// In en, this message translates to:
  /// **'past your usual'**
  String get pastYourUsual;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @pausedProgramsLeaveYourWeek.
  ///
  /// In en, this message translates to:
  /// **'Paused programs leave your week'**
  String get pausedProgramsLeaveYourWeek;

  /// No description provided for @peak.
  ///
  /// In en, this message translates to:
  /// **'Peak'**
  String get peak;

  /// No description provided for @peakHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Peak heart rate'**
  String get peakHeartRate;

  /// No description provided for @peakHR.
  ///
  /// In en, this message translates to:
  /// **'Peak HR'**
  String get peakHR;

  /// No description provided for @peakP0Bpm.
  ///
  /// In en, this message translates to:
  /// **'peak {p0} bpm'**
  String peakP0Bpm(String p0);

  /// No description provided for @perWeek.
  ///
  /// In en, this message translates to:
  /// **'Per week'**
  String get perWeek;

  /// No description provided for @perfectlyRegularRegularSleepersInLargeCohorts.
  ///
  /// In en, this message translates to:
  /// **'perfectly regular. Regular sleepers in large cohorts score around 80; below 70 has been linked to '**
  String get perfectlyRegularRegularSleepersInLargeCohorts;

  /// No description provided for @period.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get period;

  /// No description provided for @personalRecords.
  ///
  /// In en, this message translates to:
  /// **'personal records'**
  String get personalRecords;

  /// No description provided for @personalRecords2.
  ///
  /// In en, this message translates to:
  /// **'Personal records'**
  String get personalRecords2;

  /// No description provided for @phillipsEtAl2017WindredEtAl.
  ///
  /// In en, this message translates to:
  /// **'Phillips et al. 2017; Windred et al. 2024; docs/metrics/21-sleep-details.md'**
  String get phillipsEtAl2017WindredEtAl;

  /// No description provided for @phonePedometer.
  ///
  /// In en, this message translates to:
  /// **'phone pedometer'**
  String get phonePedometer;

  /// No description provided for @phoneMergedAcross6MinutePausesLabelled.
  ///
  /// In en, this message translates to:
  /// **'phone, merged across 6-minute pauses; labelled by the phone where confident. Zones: ACSM bands of '**
  String get phoneMergedAcross6MinutePausesLabelled;

  /// No description provided for @pickADay.
  ///
  /// In en, this message translates to:
  /// **'Pick a day'**
  String get pickADay;

  /// No description provided for @pickANight.
  ///
  /// In en, this message translates to:
  /// **'Pick a night'**
  String get pickANight;

  /// No description provided for @pickOneToFollowOrMakeA.
  ///
  /// In en, this message translates to:
  /// **'Pick one to follow, or make a new one.'**
  String get pickOneToFollowOrMakeA;

  /// No description provided for @pitch.
  ///
  /// In en, this message translates to:
  /// **'Pitch'**
  String get pitch;

  /// No description provided for @places.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get places;

  /// No description provided for @placesAreOff.
  ///
  /// In en, this message translates to:
  /// **'Places are off'**
  String get placesAreOff;

  /// No description provided for @placesYouGoOften.
  ///
  /// In en, this message translates to:
  /// **'Places you go often'**
  String get placesYouGoOften;

  /// No description provided for @planARoute.
  ///
  /// In en, this message translates to:
  /// **'Plan a route'**
  String get planARoute;

  /// No description provided for @planOneImportGPXOrRunFree.
  ///
  /// In en, this message translates to:
  /// **'Plan one, import GPX, or run free'**
  String get planOneImportGPXOrRunFree;

  /// No description provided for @planned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get planned;

  /// No description provided for @plannedToday.
  ///
  /// In en, this message translates to:
  /// **'Planned today'**
  String get plannedToday;

  /// No description provided for @plannedP0NotDone.
  ///
  /// In en, this message translates to:
  /// **'planned {p0}, not done'**
  String plannedP0NotDone(String p0);

  /// No description provided for @plannedP0.
  ///
  /// In en, this message translates to:
  /// **'Planned: {p0}'**
  String plannedP0(String p0);

  /// No description provided for @plates.
  ///
  /// In en, this message translates to:
  /// **'Plates'**
  String get plates;

  /// No description provided for @platesOnly.
  ///
  /// In en, this message translates to:
  /// **'Plates only'**
  String get platesOnly;

  /// No description provided for @plews2013Buchheit2014BorbLy1982.
  ///
  /// In en, this message translates to:
  /// **'Plews 2013; Buchheit 2014; Borbély 1982; Daan, Beersma & Borbély 1984; Banister 1991. '**
  String get plews2013Buchheit2014BorbLy1982;

  /// No description provided for @plews2013Buchheit2014DocsMetrics30.
  ///
  /// In en, this message translates to:
  /// **'Plews 2013; Buchheit 2014; docs/metrics/30-sleep-load-reserve.md'**
  String get plews2013Buchheit2014DocsMetrics30;

  /// No description provided for @points.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get points;

  /// No description provided for @pool.
  ///
  /// In en, this message translates to:
  /// **'Pool'**
  String get pool;

  /// No description provided for @possibleP0.
  ///
  /// In en, this message translates to:
  /// **'possible {p0}'**
  String possibleP0(String p0);

  /// No description provided for @pounds.
  ///
  /// In en, this message translates to:
  /// **'Pounds'**
  String get pounds;

  /// No description provided for @prP0.
  ///
  /// In en, this message translates to:
  /// **'PR, {p0}'**
  String prP0(String p0);

  /// No description provided for @prP0P1KgP2.
  ///
  /// In en, this message translates to:
  /// **'PR: {p0} {p1} kg × {p2}'**
  String prP0P1KgP2(String p0, String p1, String p2);

  /// No description provided for @predictionForTheNextMorningStoredBefore.
  ///
  /// In en, this message translates to:
  /// **'prediction for the next morning, stored before that morning existed. Stages: your stage shares against '**
  String get predictionForTheNextMorningStoredBefore;

  /// No description provided for @previousExercise.
  ///
  /// In en, this message translates to:
  /// **'Previous exercise'**
  String get previousExercise;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @probablyFlat.
  ///
  /// In en, this message translates to:
  /// **'probably flat'**
  String get probablyFlat;

  /// No description provided for @probablyFlat2.
  ///
  /// In en, this message translates to:
  /// **'Probably flat'**
  String get probablyFlat2;

  /// No description provided for @probablyFlatPutTheBatteryPackOn.
  ///
  /// In en, this message translates to:
  /// **'Probably flat. Put the battery pack on; it reconnects by itself.'**
  String get probablyFlatPutTheBatteryPackOn;

  /// No description provided for @program.
  ///
  /// In en, this message translates to:
  /// **'Program'**
  String get program;

  /// No description provided for @programs.
  ///
  /// In en, this message translates to:
  /// **'Programs'**
  String get programs;

  /// No description provided for @progression.
  ///
  /// In en, this message translates to:
  /// **'Progression'**
  String get progression;

  /// No description provided for @projected.
  ///
  /// In en, this message translates to:
  /// **'Projected'**
  String get projected;

  /// No description provided for @promoted.
  ///
  /// In en, this message translates to:
  /// **'Promoted?'**
  String get promoted;

  /// No description provided for @promotion.
  ///
  /// In en, this message translates to:
  /// **'Promotion'**
  String get promotion;

  /// No description provided for @protein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get protein;

  /// No description provided for @proteinFirstP0G.
  ///
  /// In en, this message translates to:
  /// **'Protein first: {p0} g.'**
  String proteinFirstP0G(String p0);

  /// No description provided for @ptsSoFar.
  ///
  /// In en, this message translates to:
  /// **'pts so far'**
  String get ptsSoFar;

  /// No description provided for @ptsSoFarAboutP0Planned.
  ///
  /// In en, this message translates to:
  /// **'pts so far, about {p0} planned'**
  String ptsSoFarAboutP0Planned(String p0);

  /// No description provided for @ptsThatWeek.
  ///
  /// In en, this message translates to:
  /// **'pts that week'**
  String get ptsThatWeek;

  /// No description provided for @purple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get purple;

  /// No description provided for @putItOnSoTonightIsMeasured.
  ///
  /// In en, this message translates to:
  /// **'Put it on so tonight is measured.'**
  String get putItOnSoTonightIsMeasured;

  /// No description provided for @putTheBatteryPackOn.
  ///
  /// In en, this message translates to:
  /// **'Put the battery pack on.'**
  String get putTheBatteryPackOn;

  /// No description provided for @quietHours.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get quietHours;

  /// No description provided for @raisedTwoNightsRunningAPossibleEarly.
  ///
  /// In en, this message translates to:
  /// **'Raised two nights running: a possible early sign of illness.'**
  String get raisedTwoNightsRunningAPossibleEarly;

  /// No description provided for @rank084VsWHOOPRecovery826.
  ///
  /// In en, this message translates to:
  /// **'Rank 0.84 vs WHOOP recovery, 826 nights'**
  String get rank084VsWHOOPRecovery826;

  /// No description provided for @rate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get rate;

  /// No description provided for @rawStrapPackets.
  ///
  /// In en, this message translates to:
  /// **'Raw strap packets'**
  String get rawStrapPackets;

  /// No description provided for @reachedAfterOnset.
  ///
  /// In en, this message translates to:
  /// **'Reached after onset'**
  String get reachedAfterOnset;

  /// No description provided for @readingYourNights.
  ///
  /// In en, this message translates to:
  /// **'Reading your nights.'**
  String get readingYourNights;

  /// No description provided for @reading.
  ///
  /// In en, this message translates to:
  /// **'Reading…'**
  String get reading;

  /// No description provided for @readyToAdd.
  ///
  /// In en, this message translates to:
  /// **'Ready to add'**
  String get readyToAdd;

  /// No description provided for @rearNaked.
  ///
  /// In en, this message translates to:
  /// **'Rear naked'**
  String get rearNaked;

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recent;

  /// No description provided for @recognisingActivities.
  ///
  /// In en, this message translates to:
  /// **'Recognising activities'**
  String get recognisingActivities;

  /// No description provided for @recordARunFromActivityWithThe.
  ///
  /// In en, this message translates to:
  /// **'Record a run from Activity with the strap on to see pace at heart rate.'**
  String get recordARunFromActivityWithThe;

  /// No description provided for @recordWristMotion.
  ///
  /// In en, this message translates to:
  /// **'Record wrist motion'**
  String get recordWristMotion;

  /// No description provided for @recording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get recording;

  /// No description provided for @records.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get records;

  /// No description provided for @recordsYouSetShowHereDated.
  ///
  /// In en, this message translates to:
  /// **'Records you set show here, dated.'**
  String get recordsYouSetShowHereDated;

  /// No description provided for @recovery.
  ///
  /// In en, this message translates to:
  /// **'Recovery'**
  String get recovery;

  /// No description provided for @referenceTestShippedWithSAND.
  ///
  /// In en, this message translates to:
  /// **'Reference test shipped with TANS'**
  String get referenceTestShippedWithSAND;

  /// No description provided for @refilledTo.
  ///
  /// In en, this message translates to:
  /// **'Refilled to'**
  String get refilledTo;

  /// No description provided for @refilledToP0ThisMorningAboutP1.
  ///
  /// In en, this message translates to:
  /// **'Refilled to {p0} this morning; about {p1} by {p2}'**
  String refilledToP0ThisMorningAboutP1(String p0, String p1, String p2);

  /// No description provided for @refilledToP0P1.
  ///
  /// In en, this message translates to:
  /// **'Refilled to {p0}{p1}: '**
  String refilledToP0P1(String p0, String p1);

  /// No description provided for @regularityP0Nights.
  ///
  /// In en, this message translates to:
  /// **'regularity, {p0} nights'**
  String regularityP0Nights(String p0);

  /// No description provided for @rem.
  ///
  /// In en, this message translates to:
  /// **'REM'**
  String get rem;

  /// No description provided for @rememberedButConnectingByItselfIsPaused.
  ///
  /// In en, this message translates to:
  /// **'Remembered, but connecting by itself is paused.'**
  String get rememberedButConnectingByItselfIsPaused;

  /// No description provided for @rememberedConnectsWhenNearby.
  ///
  /// In en, this message translates to:
  /// **'Remembered, connects when nearby'**
  String get rememberedConnectsWhenNearby;

  /// No description provided for @rememberedItConnectsByItselfWheneverIt.
  ///
  /// In en, this message translates to:
  /// **'Remembered. It connects by itself whenever it is near your phone, even if you never open this page.'**
  String get rememberedItConnectsByItselfWheneverIt;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @removeTheLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Remove the last week'**
  String get removeTheLastWeek;

  /// No description provided for @removeP0.
  ///
  /// In en, this message translates to:
  /// **'Remove {p0}'**
  String removeP0(String p0);

  /// No description provided for @removeP0P1.
  ///
  /// In en, this message translates to:
  /// **'Remove {p0} {p1}'**
  String removeP0P1(String p0, String p1);

  /// No description provided for @removedADayAfterYouMakeOne.
  ///
  /// In en, this message translates to:
  /// **'Removed a day after you make one'**
  String get removedADayAfterYouMakeOne;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @repairFailedTriedAgainAtNextStart.
  ///
  /// In en, this message translates to:
  /// **'repair failed, tried again at next start: {p0}'**
  String repairFailedTriedAgainAtNextStart(String p0);

  /// No description provided for @repairFutureStampsP0RawPacketsRefiled.
  ///
  /// In en, this message translates to:
  /// **'repair future stamps: {p0} raw packets refiled under their arrival'**
  String repairFutureStampsP0RawPacketsRefiled(String p0);

  /// No description provided for @repairLayout25DatabaseP0DayFiles.
  ///
  /// In en, this message translates to:
  /// **'repair layout 25: database {p0}; day files {p1}'**
  String repairLayout25DatabaseP0DayFiles(String p0, String p1);

  /// No description provided for @replaceCurrentData.
  ///
  /// In en, this message translates to:
  /// **'Replace current data'**
  String get replaceCurrentData;

  /// No description provided for @replacesTheDataOnThisPhoneCurrent.
  ///
  /// In en, this message translates to:
  /// **'Replaces the data on this phone. Current data is saved first.'**
  String get replacesTheDataOnThisPhoneCurrent;

  /// No description provided for @reps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get reps;

  /// No description provided for @repsDone.
  ///
  /// In en, this message translates to:
  /// **'Reps done'**
  String get repsDone;

  /// No description provided for @reserve.
  ///
  /// In en, this message translates to:
  /// **'Reserve'**
  String get reserve;

  /// No description provided for @reserveAtDayEnd.
  ///
  /// In en, this message translates to:
  /// **'Reserve at day end'**
  String get reserveAtDayEnd;

  /// No description provided for @reserveAtP0.
  ///
  /// In en, this message translates to:
  /// **'Reserve at {p0}'**
  String reserveAtP0(String p0);

  /// No description provided for @reserveComparesEachMorningSHRVResting.
  ///
  /// In en, this message translates to:
  /// **'Reserve compares each morning\'s HRV, resting heart rate and breathing with your own normal. '**
  String get reserveComparesEachMorningSHRVResting;

  /// No description provided for @reserveFromP0OnWakingToP1.
  ///
  /// In en, this message translates to:
  /// **'Reserve from {p0} on waking to {p1} now'**
  String reserveFromP0OnWakingToP1(String p0, String p1);

  /// No description provided for @reserveNow.
  ///
  /// In en, this message translates to:
  /// **'Reserve now'**
  String get reserveNow;

  /// No description provided for @reserveOnWakingAgainstLoadPerWeek.
  ///
  /// In en, this message translates to:
  /// **'Reserve on waking, against Load per week'**
  String get reserveOnWakingAgainstLoadPerWeek;

  /// No description provided for @reserveStartsInP0P1.
  ///
  /// In en, this message translates to:
  /// **'Reserve starts in {p0} {p1}'**
  String reserveStartsInP0P1(String p0, String p1);

  /// No description provided for @reserveUsesP0P1FromYourEarlier.
  ///
  /// In en, this message translates to:
  /// **'Reserve uses {p0} {p1} from your earlier app until TANS has measured its own.'**
  String reserveUsesP0P1FromYourEarlier(String p0, String p1);

  /// No description provided for @reserveP0Of100P1.
  ///
  /// In en, this message translates to:
  /// **'Reserve {p0} of 100. {p1}'**
  String reserveP0Of100P1(String p0, String p1);

  /// No description provided for @reserveP0P1.
  ///
  /// In en, this message translates to:
  /// **'Reserve {p0} · {p1}'**
  String reserveP0P1(String p0, String p1);

  /// No description provided for @rest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get rest;

  /// No description provided for @restS.
  ///
  /// In en, this message translates to:
  /// **'Rest (s)'**
  String get restS;

  /// No description provided for @restLeft.
  ///
  /// In en, this message translates to:
  /// **'rest left'**
  String get restLeft;

  /// No description provided for @restOfTheNight.
  ///
  /// In en, this message translates to:
  /// **'rest of the night'**
  String get restOfTheNight;

  /// No description provided for @restP0LeftTapToSkip.
  ///
  /// In en, this message translates to:
  /// **'Rest, {p0} left. Tap to skip'**
  String restP0LeftTapToSkip(String p0);

  /// No description provided for @restedAndOnSchedule.
  ///
  /// In en, this message translates to:
  /// **'Rested and on schedule.'**
  String get restedAndOnSchedule;

  /// No description provided for @restingBurn.
  ///
  /// In en, this message translates to:
  /// **'Resting burn'**
  String get restingBurn;

  /// No description provided for @restingHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Resting heart rate'**
  String get restingHeartRate;

  /// No description provided for @restingHeartRate2.
  ///
  /// In en, this message translates to:
  /// **'resting heart rate'**
  String get restingHeartRate2;

  /// No description provided for @restingHeartRateHRVAndSkinTemperature.
  ///
  /// In en, this message translates to:
  /// **'Resting heart rate, HRV and skin temperature are all off your normal. Keep today easy.'**
  String get restingHeartRateHRVAndSkinTemperature;

  /// No description provided for @restingHR.
  ///
  /// In en, this message translates to:
  /// **'Resting HR'**
  String get restingHR;

  /// No description provided for @restingP0Bpm.
  ///
  /// In en, this message translates to:
  /// **'resting {p0} bpm'**
  String restingP0Bpm(String p0);

  /// No description provided for @restoreFromSANDExport.
  ///
  /// In en, this message translates to:
  /// **'Restore from SAND/TANS export'**
  String get restoreFromSANDExport;

  /// No description provided for @restoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring…'**
  String get restoring;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @returnLabel.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get returnLabel;

  /// No description provided for @ribs.
  ///
  /// In en, this message translates to:
  /// **'Ribs'**
  String get ribs;

  /// No description provided for @ride.
  ///
  /// In en, this message translates to:
  /// **'Ride'**
  String get ride;

  /// No description provided for @spinning.
  ///
  /// In en, this message translates to:
  /// **'Spinning'**
  String get spinning;

  /// No description provided for @rightTheBenchmarkAgainstSleepLabRecordings.
  ///
  /// In en, this message translates to:
  /// **'right. The benchmark against sleep-lab recordings is in docs/metrics/22.'**
  String get rightTheBenchmarkAgainstSleepLabRecordings;

  /// No description provided for @risingSteeplyWithIntensitySoHardMinutes.
  ///
  /// In en, this message translates to:
  /// **'rising steeply with intensity, so hard minutes count far more than easy ones; 0.048 points per unit, '**
  String get risingSteeplyWithIntensitySoHardMinutes;

  /// No description provided for @rmssdOverCleanBeatIntervalsInEach.
  ///
  /// In en, this message translates to:
  /// **'RMSSD over clean beat intervals in each 5-minute window of sleep (artefacts removed: outside '**
  String get rmssdOverCleanBeatIntervalsInEach;

  /// No description provided for @rollP0Rounds.
  ///
  /// In en, this message translates to:
  /// **'Roll {p0} rounds'**
  String rollP0Rounds(String p0);

  /// No description provided for @roomForAHardDay.
  ///
  /// In en, this message translates to:
  /// **'Room for a hard day'**
  String get roomForAHardDay;

  /// No description provided for @roomForP0.
  ///
  /// In en, this message translates to:
  /// **'room for {p0}'**
  String roomForP0(String p0);

  /// No description provided for @round.
  ///
  /// In en, this message translates to:
  /// **'Round'**
  String get round;

  /// No description provided for @roundP0Done.
  ///
  /// In en, this message translates to:
  /// **'Round {p0} done'**
  String roundP0Done(String p0);

  /// No description provided for @roundP0P1.
  ///
  /// In en, this message translates to:
  /// **'Round {p0}{p1}'**
  String roundP0P1(String p0, String p1);

  /// No description provided for @rounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds'**
  String get rounds;

  /// No description provided for @roundsEnded.
  ///
  /// In en, this message translates to:
  /// **'Rounds ended'**
  String get roundsEnded;

  /// No description provided for @roundsLogged.
  ///
  /// In en, this message translates to:
  /// **'Rounds logged'**
  String get roundsLogged;

  /// No description provided for @routeP0.
  ///
  /// In en, this message translates to:
  /// **'Route, {p0}'**
  String routeP0(String p0);

  /// No description provided for @routes.
  ///
  /// In en, this message translates to:
  /// **'Routes'**
  String get routes;

  /// No description provided for @routesToFollowOnARunWalk.
  ///
  /// In en, this message translates to:
  /// **'Routes to follow on a run, walk or ride.'**
  String get routesToFollowOnARunWalk;

  /// No description provided for @rulesAndNotes.
  ///
  /// In en, this message translates to:
  /// **'Rules and notes'**
  String get rulesAndNotes;

  /// No description provided for @run.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get run;

  /// No description provided for @runWithTheStrapOnToSee.
  ///
  /// In en, this message translates to:
  /// **'Run with the strap on to see pace at heart rate.'**
  String get runWithTheStrapOnToSee;

  /// No description provided for @running.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get running;

  /// No description provided for @runs.
  ///
  /// In en, this message translates to:
  /// **'Runs'**
  String get runs;

  /// No description provided for @sToHold.
  ///
  /// In en, this message translates to:
  /// **'s to hold'**
  String get sToHold;

  /// No description provided for @sameAsBefore.
  ///
  /// In en, this message translates to:
  /// **'same as before'**
  String get sameAsBefore;

  /// No description provided for @sameMovementSameMainMuscles.
  ///
  /// In en, this message translates to:
  /// **'Same movement, same main muscles'**
  String get sameMovementSameMainMuscles;

  /// No description provided for @sameWeightAsLastTime.
  ///
  /// In en, this message translates to:
  /// **'Same weight as last time'**
  String get sameWeightAsLastTime;

  /// No description provided for @sand01OpenSource.
  ///
  /// In en, this message translates to:
  /// **'TANS 0.1 · open source'**
  String get sand01OpenSource;

  /// No description provided for @sandAsksAfterYourFirstMeasuredNight.
  ///
  /// In en, this message translates to:
  /// **'TANS asks after your first measured night.'**
  String get sandAsksAfterYourFirstMeasuredNight;

  /// No description provided for @sandIsStillLearningYourNormal.
  ///
  /// In en, this message translates to:
  /// **'TANS is still learning your normal.'**
  String get sandIsStillLearningYourNormal;

  /// No description provided for @sandReadsAWHOOP40Or.
  ///
  /// In en, this message translates to:
  /// **'TANS reads a WHOOP 4.0 or 5.0 directly.'**
  String get sandReadsAWHOOP40Or;

  /// No description provided for @sandWillKeepTryingIfItStays.
  ///
  /// In en, this message translates to:
  /// **'TANS will keep trying. If it stays stuck, open the Strap page.'**
  String get sandWillKeepTryingIfItStays;

  /// No description provided for @sandP0.
  ///
  /// In en, this message translates to:
  /// **'TANS {p0}'**
  String sandP0(String p0);

  /// No description provided for @sandP0BuildP1.
  ///
  /// In en, this message translates to:
  /// **'TANS {p0} (build {p1})'**
  String sandP0BuildP1(String p0, String p1);

  /// No description provided for @sandSFirstNight.
  ///
  /// In en, this message translates to:
  /// **'TANS\'s first night.'**
  String get sandSFirstNight;

  /// No description provided for @sandSOwnMeasurementsAreNotChecked.
  ///
  /// In en, this message translates to:
  /// **'TANS\'s own measurements are not checked against a reference yet. Tomorrow: ±16 for half of that person\'s days'**
  String get sandSOwnMeasurementsAreNotChecked;

  /// No description provided for @sandMean.
  ///
  /// In en, this message translates to:
  /// **'TANS, mean'**
  String get sandMean;

  /// No description provided for @sandSleepActivityNutritionData.
  ///
  /// In en, this message translates to:
  /// **'TANS, today activity nutrition sleep'**
  String get sandSleepActivityNutritionData;

  /// No description provided for @sandgroupNotDivided.
  ///
  /// In en, this message translates to:
  /// **'SandGroup, not divided'**
  String get sandgroupNotDivided;

  /// No description provided for @sandnoteP0P1P2.
  ///
  /// In en, this message translates to:
  /// **'SandNote({p0}: {p1} / {p2})'**
  String sandnoteP0P1P2(String p0, String p1, String p2);

  /// No description provided for @sandtabbarWithAddButton.
  ///
  /// In en, this message translates to:
  /// **'SandTabBar with AddButton'**
  String get sandtabbarWithAddButton;

  /// No description provided for @sat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get sat;

  /// No description provided for @saturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get saturday;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveAsARoute.
  ///
  /// In en, this message translates to:
  /// **'Save as a route'**
  String get saveAsARoute;

  /// No description provided for @savePlace.
  ///
  /// In en, this message translates to:
  /// **'Save place'**
  String get savePlace;

  /// No description provided for @saveRoute.
  ///
  /// In en, this message translates to:
  /// **'Save route'**
  String get saveRoute;

  /// No description provided for @saveSession.
  ///
  /// In en, this message translates to:
  /// **'Save session'**
  String get saveSession;

  /// No description provided for @saveWeekP0.
  ///
  /// In en, this message translates to:
  /// **'Save week {p0}'**
  String saveWeekP0(String p0);

  /// No description provided for @saveDatedToday.
  ///
  /// In en, this message translates to:
  /// **'Save, dated today'**
  String get saveDatedToday;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @savedToFilesSANDReadyForStrava.
  ///
  /// In en, this message translates to:
  /// **'Saved to Files › TANS, ready for Strava or any app'**
  String get savedToFilesSANDReadyForStrava;

  /// No description provided for @savedP0DaysReserveStartsFromYour.
  ///
  /// In en, this message translates to:
  /// **'Saved {p0} days. Reserve starts from your last {p1} nights.'**
  String savedP0DaysReserveStartsFromYour(String p0, String p1);

  /// No description provided for @savedP0DaysTheyAreOverP1.
  ///
  /// In en, this message translates to:
  /// **'Saved {p0} days. They are over {p1} days old, so Reserve learns from TANS\'s nights.'**
  String savedP0DaysTheyAreOverP1(String p0, String p1);

  /// No description provided for @savedP0Kg.
  ///
  /// In en, this message translates to:
  /// **'Saved {p0} kg'**
  String savedP0Kg(String p0);

  /// No description provided for @savedP0ToFilesSAND.
  ///
  /// In en, this message translates to:
  /// **'Saved {p0} to Files › TANS'**
  String savedP0ToFilesSAND(String p0);

  /// No description provided for @savedP0ToYourRoutes.
  ///
  /// In en, this message translates to:
  /// **'Saved {p0} to your routes'**
  String savedP0ToYourRoutes(String p0);

  /// No description provided for @scale.
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get scale;

  /// No description provided for @scaleBreathingNeverRaisesItSleepLength.
  ///
  /// In en, this message translates to:
  /// **'scale. Breathing never raises it. Sleep length is not added directly.'**
  String get scaleBreathingNeverRaisesItSleepLength;

  /// No description provided for @scanAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get scanAgain;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// No description provided for @scoredWhileStill.
  ///
  /// In en, this message translates to:
  /// **'Scored while still'**
  String get scoredWhileStill;

  /// No description provided for @sdConsistency.
  ///
  /// In en, this message translates to:
  /// **'SD (consistency)'**
  String get sdConsistency;

  /// No description provided for @searchTheLibrary.
  ///
  /// In en, this message translates to:
  /// **'Search the library'**
  String get searchTheLibrary;

  /// No description provided for @searchP0Exercises.
  ///
  /// In en, this message translates to:
  /// **'Search {p0} exercises'**
  String searchP0Exercises(String p0);

  /// No description provided for @searchP0Techniques.
  ///
  /// In en, this message translates to:
  /// **'Search {p0} techniques'**
  String searchP0Techniques(String p0);

  /// No description provided for @secondHalf.
  ///
  /// In en, this message translates to:
  /// **'second half'**
  String get secondHalf;

  /// No description provided for @secondsEach.
  ///
  /// In en, this message translates to:
  /// **'Seconds each'**
  String get secondsEach;

  /// No description provided for @seeTheGap.
  ///
  /// In en, this message translates to:
  /// **'See the gap'**
  String get seeTheGap;

  /// No description provided for @selectASANDExport.
  ///
  /// In en, this message translates to:
  /// **'Select a SAND/TANS export'**
  String get selectASANDExport;

  /// No description provided for @selectYourWHOOPExportCSVsOrNOOP.
  ///
  /// In en, this message translates to:
  /// **'Select your WHOOP export CSVs or NOOP\'s export zip'**
  String get selectYourWHOOPExportCSVsOrNOOP;

  /// No description provided for @selfCheck.
  ///
  /// In en, this message translates to:
  /// **'Self-check'**
  String get selfCheck;

  /// No description provided for @sep.
  ///
  /// In en, this message translates to:
  /// **'Sep'**
  String get sep;

  /// No description provided for @september.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get september;

  /// No description provided for @session.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get session;

  /// No description provided for @sessionDidNotStartP0.
  ///
  /// In en, this message translates to:
  /// **'session did not start: {p0}'**
  String sessionDidNotStartP0(String p0);

  /// No description provided for @sessionLoad.
  ///
  /// In en, this message translates to:
  /// **'Session load'**
  String get sessionLoad;

  /// No description provided for @sessionReminders.
  ///
  /// In en, this message translates to:
  /// **'Session reminders'**
  String get sessionReminders;

  /// No description provided for @sessionStartPrompt.
  ///
  /// In en, this message translates to:
  /// **'Session start prompt'**
  String get sessionStartPrompt;

  /// No description provided for @sessionP0.
  ///
  /// In en, this message translates to:
  /// **'Session {p0}'**
  String sessionP0(String p0);

  /// No description provided for @sessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get sessions;

  /// No description provided for @sessionsWithAStrapOnShowHow.
  ///
  /// In en, this message translates to:
  /// **'Sessions with a strap on show how hard they were.'**
  String get sessionsWithAStrapOnShowHow;

  /// No description provided for @setLabel.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get setLabel;

  /// No description provided for @setDone.
  ///
  /// In en, this message translates to:
  /// **'Set done'**
  String get setDone;

  /// No description provided for @setItOnceSANDKeepsItFor.
  ///
  /// In en, this message translates to:
  /// **'Set it once. TANS keeps it for this machine{p0}; '**
  String setItOnceSANDKeepsItFor(String p0);

  /// No description provided for @setLogged.
  ///
  /// In en, this message translates to:
  /// **'Set logged'**
  String get setLogged;

  /// No description provided for @setLoggedNewBest.
  ///
  /// In en, this message translates to:
  /// **'Set logged, new best'**
  String get setLoggedNewBest;

  /// No description provided for @setUp.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get setUp;

  /// No description provided for @setP0Done.
  ///
  /// In en, this message translates to:
  /// **'Set {p0} done'**
  String setP0Done(String p0);

  /// No description provided for @setP0OfP1.
  ///
  /// In en, this message translates to:
  /// **'set {p0} of {p1}'**
  String setP0OfP1(String p0, String p1);

  /// No description provided for @setP0OfP12.
  ///
  /// In en, this message translates to:
  /// **'Set {p0} of {p1}'**
  String setP0OfP12(String p0, String p1);

  /// No description provided for @setP0P1P2.
  ///
  /// In en, this message translates to:
  /// **'Set {p0} · {p1} × {p2}'**
  String setP0P1P2(String p0, String p1, String p2);

  /// No description provided for @setP0P1.
  ///
  /// In en, this message translates to:
  /// **'Set {p0}, {p1}'**
  String setP0P1(String p0, String p1);

  /// No description provided for @setP0P12.
  ///
  /// In en, this message translates to:
  /// **'Set {p0}{p1}'**
  String setP0P12(String p0, String p1);

  /// No description provided for @sets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get sets;

  /// No description provided for @setsPerMuscle.
  ///
  /// In en, this message translates to:
  /// **'Sets per muscle'**
  String get setsPerMuscle;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @seven.
  ///
  /// In en, this message translates to:
  /// **'Seven'**
  String get seven;

  /// No description provided for @sex.
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get sex;

  /// No description provided for @sfSymbolsMissingP0.
  ///
  /// In en, this message translates to:
  /// **'SF Symbols missing: {p0}'**
  String sfSymbolsMissingP0(String p0);

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareYourDay.
  ///
  /// In en, this message translates to:
  /// **'Share your day'**
  String get shareYourDay;

  /// No description provided for @shortRounds.
  ///
  /// In en, this message translates to:
  /// **'Short rounds'**
  String get shortRounds;

  /// No description provided for @shoulder.
  ///
  /// In en, this message translates to:
  /// **'Shoulder'**
  String get shoulder;

  /// No description provided for @shoulders.
  ///
  /// In en, this message translates to:
  /// **'Shoulders'**
  String get shoulders;

  /// No description provided for @showLabel.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get showLabel;

  /// No description provided for @showAllP0Rows.
  ///
  /// In en, this message translates to:
  /// **'Show all {p0} rows'**
  String showAllP0Rows(String p0);

  /// No description provided for @showFewer.
  ///
  /// In en, this message translates to:
  /// **'Show fewer'**
  String get showFewer;

  /// No description provided for @showing80SearchOrFilterToNarrow.
  ///
  /// In en, this message translates to:
  /// **'Showing 80; search or filter to narrow.'**
  String get showing80SearchOrFilterToNarrow;

  /// No description provided for @shownInTheRingOnToday.
  ///
  /// In en, this message translates to:
  /// **'Shown in the ring on Today'**
  String get shownInTheRingOnToday;

  /// No description provided for @sick.
  ///
  /// In en, this message translates to:
  /// **'Sick'**
  String get sick;

  /// No description provided for @side.
  ///
  /// In en, this message translates to:
  /// **'Side'**
  String get side;

  /// No description provided for @sideControl.
  ///
  /// In en, this message translates to:
  /// **'Side control'**
  String get sideControl;

  /// No description provided for @signal.
  ///
  /// In en, this message translates to:
  /// **'Signal'**
  String get signal;

  /// No description provided for @sinceP0.
  ///
  /// In en, this message translates to:
  /// **'Since {p0}'**
  String sinceP0(String p0);

  /// No description provided for @sinceP02.
  ///
  /// In en, this message translates to:
  /// **'since {p0}'**
  String sinceP02(String p0);

  /// No description provided for @sitOutNext.
  ///
  /// In en, this message translates to:
  /// **'Sit out next'**
  String get sitOutNext;

  /// No description provided for @sittingOut.
  ///
  /// In en, this message translates to:
  /// **'Sitting out'**
  String get sittingOut;

  /// No description provided for @sittingOutRoundP0ThenP1.
  ///
  /// In en, this message translates to:
  /// **'Sitting out round {p0}, then {p1}'**
  String sittingOutRoundP0ThenP1(String p0, String p1);

  /// No description provided for @six.
  ///
  /// In en, this message translates to:
  /// **'Six'**
  String get six;

  /// No description provided for @size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get size;

  /// No description provided for @skinTemperature.
  ///
  /// In en, this message translates to:
  /// **'Skin temperature'**
  String get skinTemperature;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @skipRest.
  ///
  /// In en, this message translates to:
  /// **'Skip rest'**
  String get skipRest;

  /// No description provided for @skipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get skipped;

  /// No description provided for @skippedP0.
  ///
  /// In en, this message translates to:
  /// **'Skipped {p0}.'**
  String skippedP0(String p0);

  /// No description provided for @sleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get sleep;

  /// No description provided for @sleep2.
  ///
  /// In en, this message translates to:
  /// **'Sleep '**
  String get sleep2;

  /// No description provided for @sleepAsSoonAsYouCan.
  ///
  /// In en, this message translates to:
  /// **'Sleep as soon as you can'**
  String get sleepAsSoonAsYouCan;

  /// No description provided for @sleepAsSoonAsYouCanYou.
  ///
  /// In en, this message translates to:
  /// **'Sleep as soon as you can. You need {p0} of sleep.'**
  String sleepAsSoonAsYouCanYou(String p0);

  /// No description provided for @sleepAsSoonAsYouCanP0.
  ///
  /// In en, this message translates to:
  /// **'Sleep as soon as you can: {p0} of sleep before your usual {p1} wake.'**
  String sleepAsSoonAsYouCanP0(String p0, String p1);

  /// No description provided for @sleepConsistency.
  ///
  /// In en, this message translates to:
  /// **'Sleep consistency'**
  String get sleepConsistency;

  /// No description provided for @sleepDebt.
  ///
  /// In en, this message translates to:
  /// **'Sleep debt'**
  String get sleepDebt;

  /// No description provided for @sleepEffect.
  ///
  /// In en, this message translates to:
  /// **'Sleep effect'**
  String get sleepEffect;

  /// No description provided for @sleepMean.
  ///
  /// In en, this message translates to:
  /// **'Sleep mean'**
  String get sleepMean;

  /// No description provided for @sleepNeedEveryNight.
  ///
  /// In en, this message translates to:
  /// **'Sleep need: every night'**
  String get sleepNeedEveryNight;

  /// No description provided for @sleepPressureBuildingSinceP0.
  ///
  /// In en, this message translates to:
  /// **'sleep pressure building since {p0}'**
  String sleepPressureBuildingSinceP0(String p0);

  /// No description provided for @sleepPressureSinceP0.
  ///
  /// In en, this message translates to:
  /// **'sleep pressure since {p0}'**
  String sleepPressureSinceP0(String p0);

  /// No description provided for @sleepRegularityIndex.
  ///
  /// In en, this message translates to:
  /// **'Sleep Regularity Index'**
  String get sleepRegularityIndex;

  /// No description provided for @sleepRegularityIndexOverTheLast7.
  ///
  /// In en, this message translates to:
  /// **'Sleep Regularity Index over the last 7 days, minute by minute, from the detected sleep and wake '**
  String get sleepRegularityIndexOverTheLast7;

  /// No description provided for @sleepStages.
  ///
  /// In en, this message translates to:
  /// **'Sleep stages'**
  String get sleepStages;

  /// No description provided for @sleepWindow.
  ///
  /// In en, this message translates to:
  /// **'Sleep window'**
  String get sleepWindow;

  /// No description provided for @sleepWindowWristStillnessVanHees2018.
  ///
  /// In en, this message translates to:
  /// **'Sleep window: wrist stillness (van Hees 2018) trimmed by heart rate (Perez-Pozuelo 2022); asleep = '**
  String get sleepWindowWristStillnessVanHees2018;

  /// No description provided for @sleepACTIVITYNUTRITIONDATA.
  ///
  /// In en, this message translates to:
  /// **'TODAY, ACTIVITY, NUTRITION, SLEEP'**
  String get sleepACTIVITYNUTRITIONDATA;

  /// No description provided for @sleptShort.
  ///
  /// In en, this message translates to:
  /// **'Slept short'**
  String get sleptShort;

  /// No description provided for @sleptP0P1OfTimeInBed.
  ///
  /// In en, this message translates to:
  /// **'Slept {p0} · {p1} % of time in bed'**
  String sleptP0P1OfTimeInBed(String p0, String p1);

  /// No description provided for @sleptP0P1OfYourTimeIn.
  ///
  /// In en, this message translates to:
  /// **'Slept {p0}, {p1} % of your time in bed.'**
  String sleptP0P1OfYourTimeIn(String p0, String p1);

  /// No description provided for @sleptP0.
  ///
  /// In en, this message translates to:
  /// **'Slept {p0}.'**
  String sleptP0(String p0);

  /// No description provided for @sleptP0P1P2.
  ///
  /// In en, this message translates to:
  /// **'Slept {p0}{p1}{p2}'**
  String sleptP0P1P2(String p0, String p1, String p2);

  /// No description provided for @smallestPlate.
  ///
  /// In en, this message translates to:
  /// **'Smallest plate'**
  String get smallestPlate;

  /// No description provided for @smarrEtAl2020DocsMetrics23.
  ///
  /// In en, this message translates to:
  /// **'Smarr et al. 2020; docs/metrics/23-skin-temperature.md'**
  String get smarrEtAl2020DocsMetrics23;

  /// No description provided for @smithLegPressHackSquatLeverageT.
  ///
  /// In en, this message translates to:
  /// **'smith|leg press|hack squat|leverage|t-bar|sled|lying machine squat'**
  String get smithLegPressHackSquatLeverageT;

  /// No description provided for @soFar.
  ///
  /// In en, this message translates to:
  /// **'so far'**
  String get soFar;

  /// No description provided for @soFarToday.
  ///
  /// In en, this message translates to:
  /// **'So far today'**
  String get soFarToday;

  /// No description provided for @solidWhenTheStrapWasWornAll.
  ///
  /// In en, this message translates to:
  /// **'Solid when the strap was worn all day and all night'**
  String get solidWhenTheStrapWasWornAll;

  /// No description provided for @someSleepToRepay.
  ///
  /// In en, this message translates to:
  /// **'Some sleep to repay.'**
  String get someSleepToRepay;

  /// No description provided for @somethingElse.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get somethingElse;

  /// No description provided for @sparring.
  ///
  /// In en, this message translates to:
  /// **'Sparring'**
  String get sparring;

  /// No description provided for @speed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get speed;

  /// No description provided for @speedNow.
  ///
  /// In en, this message translates to:
  /// **'Speed now'**
  String get speedNow;

  /// No description provided for @speedP0KilometresAnHour.
  ///
  /// In en, this message translates to:
  /// **'Speed {p0} kilometres an hour.'**
  String speedP0KilometresAnHour(String p0);

  /// No description provided for @splits.
  ///
  /// In en, this message translates to:
  /// **'Splits'**
  String get splits;

  /// No description provided for @sport.
  ///
  /// In en, this message translates to:
  /// **'Sport'**
  String get sport;

  /// No description provided for @stage.
  ///
  /// In en, this message translates to:
  /// **'Stage'**
  String get stage;

  /// No description provided for @stagechartNightCutShort.
  ///
  /// In en, this message translates to:
  /// **'StageChart, night cut short'**
  String get stagechartNightCutShort;

  /// No description provided for @stagesAreAnEstimate.
  ///
  /// In en, this message translates to:
  /// **'Stages are an estimate'**
  String get stagesAreAnEstimate;

  /// No description provided for @standard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get standard;

  /// No description provided for @standing.
  ///
  /// In en, this message translates to:
  /// **'Standing'**
  String get standing;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @startASession.
  ///
  /// In en, this message translates to:
  /// **'Start a session'**
  String get startASession;

  /// No description provided for @startNow.
  ///
  /// In en, this message translates to:
  /// **'Start now'**
  String get startNow;

  /// No description provided for @startOnTheBuzzer.
  ///
  /// In en, this message translates to:
  /// **'Start on the buzzer'**
  String get startOnTheBuzzer;

  /// No description provided for @startRound1.
  ///
  /// In en, this message translates to:
  /// **'Start round 1'**
  String get startRound1;

  /// No description provided for @startTheSessionToLogYourSets.
  ///
  /// In en, this message translates to:
  /// **'Start the session to log your sets.'**
  String get startTheSessionToLogYourSets;

  /// No description provided for @startTheSessionToTimeYourRounds.
  ///
  /// In en, this message translates to:
  /// **'Start the session to time your rounds.'**
  String get startTheSessionToTimeYourRounds;

  /// No description provided for @started.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get started;

  /// No description provided for @startedFollowingP0.
  ///
  /// In en, this message translates to:
  /// **'Started. Following {p0}.'**
  String startedFollowingP0(String p0);

  /// No description provided for @starting.
  ///
  /// In en, this message translates to:
  /// **'Starting'**
  String get starting;

  /// No description provided for @startingInP0.
  ///
  /// In en, this message translates to:
  /// **'Starting in {p0}'**
  String startingInP0(String p0);

  /// No description provided for @starts.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get starts;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @staysAsYouSetItSetsYou.
  ///
  /// In en, this message translates to:
  /// **'Stays as you set it. Sets you have logged keep their weight.'**
  String get staysAsYouSetItSetsYou;

  /// No description provided for @staysOnThisPhone.
  ///
  /// In en, this message translates to:
  /// **'Stays on this phone.'**
  String get staysOnThisPhone;

  /// No description provided for @steadyAerobicEnduranceHolding.
  ///
  /// In en, this message translates to:
  /// **'steady: aerobic endurance holding'**
  String get steadyAerobicEnduranceHolding;

  /// No description provided for @steepStretchesAreWhereTheDayCost.
  ///
  /// In en, this message translates to:
  /// **'Steep stretches are where the day cost most'**
  String get steepStretchesAreWhereTheDayCost;

  /// No description provided for @step.
  ///
  /// In en, this message translates to:
  /// **'Step'**
  String get step;

  /// No description provided for @steps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get steps;

  /// No description provided for @strapSteps.
  ///
  /// In en, this message translates to:
  /// **'Strap'**
  String get strapSteps;

  /// No description provided for @iPhoneSteps.
  ///
  /// In en, this message translates to:
  /// **'iPhone'**
  String get iPhoneSteps;

  /// No description provided for @unverifiedOnThisFirmware.
  ///
  /// In en, this message translates to:
  /// **'Unverified on this firmware'**
  String get unverifiedOnThisFirmware;

  /// No description provided for @strapStepsAreTheDailyCountWhenTheStrap.
  ///
  /// In en, this message translates to:
  /// **'Strap steps are the daily count when the strap carried a counter. iPhone steps fill only stretches the strap missed. The strap counter is not yet verified on firmware 50.38.1.0.'**
  String get strapStepsAreTheDailyCountWhenTheStrap;

  /// No description provided for @strapAndIPhoneStepsDifferBy.
  ///
  /// In en, this message translates to:
  /// **'Strap and iPhone differ by {p0}.'**
  String strapAndIPhoneStepsDifferBy(String p0);

  /// No description provided for @stillLearningYourUsual.
  ///
  /// In en, this message translates to:
  /// **'Still learning your usual'**
  String get stillLearningYourUsual;

  /// No description provided for @stillRefusedThisIPhoneMayHoldAn.
  ///
  /// In en, this message translates to:
  /// **'Still refused? This iPhone may hold an old pairing: open Settings → Bluetooth, '**
  String get stillRefusedThisIPhoneMayHoldAn;

  /// No description provided for @stillSyncingLastNight.
  ///
  /// In en, this message translates to:
  /// **'Still syncing last night.'**
  String get stillSyncingLastNight;

  /// No description provided for @stillAboutSixHoursOfThemIn.
  ///
  /// In en, this message translates to:
  /// **'still, about six hours of them in all; {p0} scored today. Until then nothing is called '**
  String stillAboutSixHoursOfThemIn(String p0);

  /// No description provided for @stopLogP0S.
  ///
  /// In en, this message translates to:
  /// **'Stop · log {p0} s'**
  String stopLogP0S(String p0);

  /// No description provided for @storage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storage;

  /// No description provided for @strain.
  ///
  /// In en, this message translates to:
  /// **'Strain'**
  String get strain;

  /// No description provided for @strap.
  ///
  /// In en, this message translates to:
  /// **'Strap'**
  String get strap;

  /// No description provided for @strapAtP0PutTheBatteryPack.
  ///
  /// In en, this message translates to:
  /// **'Strap at {p0} %, put the battery pack on'**
  String strapAtP0PutTheBatteryPack(String p0);

  /// No description provided for @strapBack.
  ///
  /// In en, this message translates to:
  /// **'Strap back'**
  String get strapBack;

  /// No description provided for @strapBatteryAtP0.
  ///
  /// In en, this message translates to:
  /// **'Strap battery at {p0} %'**
  String strapBatteryAtP0(String p0);

  /// No description provided for @strapBuzzesAtTheTarget.
  ///
  /// In en, this message translates to:
  /// **'Strap buzzes at the target'**
  String get strapBuzzesAtTheTarget;

  /// No description provided for @strapChargingP0.
  ///
  /// In en, this message translates to:
  /// **'Strap charging{p0}'**
  String strapChargingP0(String p0);

  /// No description provided for @strapConnectedP0.
  ///
  /// In en, this message translates to:
  /// **'Strap connected{p0}'**
  String strapConnectedP0(String p0);

  /// No description provided for @strapData.
  ///
  /// In en, this message translates to:
  /// **'Strap data'**
  String get strapData;

  /// No description provided for @strapFlat.
  ///
  /// In en, this message translates to:
  /// **'strap flat'**
  String get strapFlat;

  /// No description provided for @strapLastSeenP0P1.
  ///
  /// In en, this message translates to:
  /// **'Strap last seen {p0}{p1}'**
  String strapLastSeenP0P1(String p0, String p1);

  /// No description provided for @strapLog.
  ///
  /// In en, this message translates to:
  /// **'Strap log'**
  String get strapLog;

  /// No description provided for @strapNotConnectedP0.
  ///
  /// In en, this message translates to:
  /// **'Strap not connected{p0}'**
  String strapNotConnectedP0(String p0);

  /// No description provided for @strapNotSeen.
  ///
  /// In en, this message translates to:
  /// **'strap not seen'**
  String get strapNotSeen;

  /// No description provided for @strapNotSeenSinceP0.
  ///
  /// In en, this message translates to:
  /// **'Strap not seen since {p0}'**
  String strapNotSeenSinceP0(String p0);

  /// No description provided for @strapNotSeenSinceP0P1.
  ///
  /// In en, this message translates to:
  /// **'Strap not seen since {p0}{p1}'**
  String strapNotSeenSinceP0P1(String p0, String p1);

  /// No description provided for @strapOff.
  ///
  /// In en, this message translates to:
  /// **'strap off'**
  String get strapOff;

  /// No description provided for @strapOffYourWrist.
  ///
  /// In en, this message translates to:
  /// **'strap off your wrist'**
  String get strapOffYourWrist;

  /// No description provided for @strapOffYourWristP0.
  ///
  /// In en, this message translates to:
  /// **'Strap off your wrist{p0}'**
  String strapOffYourWristP0(String p0);

  /// No description provided for @strapOff2.
  ///
  /// In en, this message translates to:
  /// **'Strap off?'**
  String get strapOff2;

  /// No description provided for @strapProbablyFlatSinceP0.
  ///
  /// In en, this message translates to:
  /// **'Strap probably flat since {p0}'**
  String strapProbablyFlatSinceP0(String p0);

  /// No description provided for @strapP0.
  ///
  /// In en, this message translates to:
  /// **'strap {p0}'**
  String strapP0(String p0);

  /// No description provided for @strapcard.
  ///
  /// In en, this message translates to:
  /// **'StrapCard'**
  String get strapcard;

  /// No description provided for @strapcontactP0P1ChargingP2WornP3.
  ///
  /// In en, this message translates to:
  /// **'StrapContact({p0}, {p1} %, charging {p2}, worn {p3})'**
  String strapcontactP0P1ChargingP2WornP3(
    String p0,
    String p1,
    String p2,
    String p3,
  );

  /// No description provided for @strapsThatMeasureItWHOOP50.
  ///
  /// In en, this message translates to:
  /// **'Straps that measure it (WHOOP 5.0); not a fever thermometer'**
  String get strapsThatMeasureItWHOOP50;

  /// No description provided for @stress.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get stress;

  /// No description provided for @stressIsJudgedAgainstYourOwnRange.
  ///
  /// In en, this message translates to:
  /// **'Stress is judged against your own range, not a population one: wrist pulse timing reads lower than '**
  String get stressIsJudgedAgainstYourOwnRange;

  /// No description provided for @stressIsScoredOnlyIn5Minute.
  ///
  /// In en, this message translates to:
  /// **'Stress is scored only in 5-minute stretches when you sit still and are not exercising. None yet today.'**
  String get stressIsScoredOnlyIn5Minute;

  /// No description provided for @stressToday.
  ///
  /// In en, this message translates to:
  /// **'Stress today'**
  String get stressToday;

  /// No description provided for @stressWhileStill.
  ///
  /// In en, this message translates to:
  /// **'Stress while still'**
  String get stressWhileStill;

  /// No description provided for @stressEveryNumber.
  ///
  /// In en, this message translates to:
  /// **'Stress: every number'**
  String get stressEveryNumber;

  /// No description provided for @stressUnvalidatedStepsThePhoneSOwn.
  ///
  /// In en, this message translates to:
  /// **'Stress: Unvalidated. Steps: the phone\'s own count. No Reserve without a night'**
  String get stressUnvalidatedStepsThePhoneSOwn;

  /// No description provided for @stressed.
  ///
  /// In en, this message translates to:
  /// **'Stressed'**
  String get stressed;

  /// No description provided for @stripes.
  ///
  /// In en, this message translates to:
  /// **'Stripes'**
  String get stripes;

  /// No description provided for @stuckAtP0ForP1Weeks.
  ///
  /// In en, this message translates to:
  /// **'Stuck at {p0} for {p1} weeks.'**
  String stuckAtP0ForP1Weeks(String p0, String p1);

  /// No description provided for @stuckP0Weeks.
  ///
  /// In en, this message translates to:
  /// **'stuck {p0} weeks'**
  String stuckP0Weeks(String p0);

  /// No description provided for @stuckP0Wk.
  ///
  /// In en, this message translates to:
  /// **'stuck {p0} wk'**
  String stuckP0Wk(String p0);

  /// No description provided for @submissions.
  ///
  /// In en, this message translates to:
  /// **'Submissions'**
  String get submissions;

  /// No description provided for @submittedThem.
  ///
  /// In en, this message translates to:
  /// **'Submitted them'**
  String get submittedThem;

  /// No description provided for @suggestioncard.
  ///
  /// In en, this message translates to:
  /// **'SuggestionCard'**
  String get suggestioncard;

  /// No description provided for @sun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get sun;

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// No description provided for @sureAndWrong.
  ///
  /// In en, this message translates to:
  /// **'Sure, and wrong'**
  String get sureAndWrong;

  /// No description provided for @sustainedStillnessVanHees2015BridgingThe.
  ///
  /// In en, this message translates to:
  /// **'sustained stillness (van Hees 2015), bridging the strap\'s short data gaps. HRV: median of clean '**
  String get sustainedStillnessVanHees2015BridgingThe;

  /// No description provided for @swapForAnother.
  ///
  /// In en, this message translates to:
  /// **'Swap for another'**
  String get swapForAnother;

  /// No description provided for @swapP0.
  ///
  /// In en, this message translates to:
  /// **'Swap {p0}'**
  String swapP0(String p0);

  /// No description provided for @sweep.
  ///
  /// In en, this message translates to:
  /// **'Sweep'**
  String get sweep;

  /// No description provided for @sweepsAndPasses.
  ///
  /// In en, this message translates to:
  /// **'Sweeps and passes'**
  String get sweepsAndPasses;

  /// No description provided for @swim.
  ///
  /// In en, this message translates to:
  /// **'Swim'**
  String get swim;

  /// No description provided for @swimming.
  ///
  /// In en, this message translates to:
  /// **'Swimming'**
  String get swimming;

  /// No description provided for @tableTennis.
  ///
  /// In en, this message translates to:
  /// **'Table tennis'**
  String get tableTennis;

  /// No description provided for @swipeForEarlierWeeks.
  ///
  /// In en, this message translates to:
  /// **'Swipe for earlier weeks'**
  String get swipeForEarlierWeeks;

  /// No description provided for @sympatheticTensionBandsBaevskySUnder50.
  ///
  /// In en, this message translates to:
  /// **'sympathetic tension. Bands: Baevsky\'s (under 50 calm, 50 to 150 normal, 150 to 500 stressed, over 500 high) '**
  String get sympatheticTensionBandsBaevskySUnder50;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncedJustNow.
  ///
  /// In en, this message translates to:
  /// **'Synced just now'**
  String get syncedJustNow;

  /// No description provided for @syncedP0P1.
  ///
  /// In en, this message translates to:
  /// **'Synced {p0}{p1}'**
  String syncedP0P1(String p0, String p1);

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get syncing;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @tagTheTechniquesYouLogInA.
  ///
  /// In en, this message translates to:
  /// **'Tag the techniques you log in a class to see what you work on.'**
  String get tagTheTechniquesYouLogInA;

  /// No description provided for @tagchips.
  ///
  /// In en, this message translates to:
  /// **'TagChips'**
  String get tagchips;

  /// No description provided for @takedown.
  ///
  /// In en, this message translates to:
  /// **'Takedown'**
  String get takedown;

  /// No description provided for @takedowns.
  ///
  /// In en, this message translates to:
  /// **'Takedowns'**
  String get takedowns;

  /// No description provided for @tapAWeekToChangeIt.
  ///
  /// In en, this message translates to:
  /// **'Tap a week to change it'**
  String get tapAWeekToChangeIt;

  /// No description provided for @tapIfItHurts.
  ///
  /// In en, this message translates to:
  /// **'Tap if it hurts'**
  String get tapIfItHurts;

  /// No description provided for @tapTheMapAtEachTurn.
  ///
  /// In en, this message translates to:
  /// **'Tap the map at each turn'**
  String get tapTheMapAtEachTurn;

  /// No description provided for @tapTheMapWhereTheRouteStarts.
  ///
  /// In en, this message translates to:
  /// **'Tap the map where the route starts'**
  String get tapTheMapWhereTheRouteStarts;

  /// No description provided for @tapTheNextTurn.
  ///
  /// In en, this message translates to:
  /// **'Tap the next turn'**
  String get tapTheNextTurn;

  /// No description provided for @tapToChoose.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose'**
  String get tapToChoose;

  /// No description provided for @tapToConfirmOrChangeIt.
  ///
  /// In en, this message translates to:
  /// **'Tap to confirm or change it.'**
  String get tapToConfirmOrChangeIt;

  /// No description provided for @tapToStart.
  ///
  /// In en, this message translates to:
  /// **'Tap to start.'**
  String get tapToStart;

  /// No description provided for @tapWhereThePinGoes.
  ///
  /// In en, this message translates to:
  /// **'Tap where the pin goes'**
  String get tapWhereThePinGoes;

  /// No description provided for @tapNextToYourWHOOPTapForget.
  ///
  /// In en, this message translates to:
  /// **'tap ⓘ next to your WHOOP, tap Forget This Device, then repeat both steps. '**
  String get tapNextToYourWHOOPTapForget;

  /// No description provided for @targetHitKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Target hit · keep going'**
  String get targetHitKeepGoing;

  /// No description provided for @targetP0P1.
  ///
  /// In en, this message translates to:
  /// **'Target: {p0}{p1}'**
  String targetP0P1(String p0, String p1);

  /// No description provided for @targetsAppearSoon.
  ///
  /// In en, this message translates to:
  /// **'Targets appear soon.'**
  String get targetsAppearSoon;

  /// No description provided for @targetsMatchWhatYouBurn.
  ///
  /// In en, this message translates to:
  /// **'Targets match what you burn'**
  String get targetsMatchWhatYouBurn;

  /// No description provided for @targetsNeedYourBody.
  ///
  /// In en, this message translates to:
  /// **'Targets need your body.'**
  String get targetsNeedYourBody;

  /// No description provided for @targetsSitAboveWhatYouBurn.
  ///
  /// In en, this message translates to:
  /// **'Targets sit above what you burn'**
  String get targetsSitAboveWhatYouBurn;

  /// No description provided for @targetsSitBelowWhatYouBurn.
  ///
  /// In en, this message translates to:
  /// **'Targets sit below what you burn'**
  String get targetsSitBelowWhatYouBurn;

  /// No description provided for @taskForce1996Miller2021PlewsEt.
  ///
  /// In en, this message translates to:
  /// **'Task Force 1996; Miller 2021; Plews et al. 2012, 2013; Buchheit 2014'**
  String get taskForce1996Miller2021PlewsEt;

  /// No description provided for @technicalLog.
  ///
  /// In en, this message translates to:
  /// **'Technical log'**
  String get technicalLog;

  /// No description provided for @techniqueJournal.
  ///
  /// In en, this message translates to:
  /// **'Technique journal'**
  String get techniqueJournal;

  /// No description provided for @techniques.
  ///
  /// In en, this message translates to:
  /// **'Techniques'**
  String get techniques;

  /// No description provided for @techniquesYouLogInAClassShow.
  ///
  /// In en, this message translates to:
  /// **'Techniques you log in a class show here, searchable.'**
  String get techniquesYouLogInAClassShow;

  /// No description provided for @tenserThanP0OfYourLastP1.
  ///
  /// In en, this message translates to:
  /// **'Tenser than {p0} of your last {p1} days.'**
  String tenserThanP0OfYourLastP1(String p0, String p1);

  /// No description provided for @thatDay.
  ///
  /// In en, this message translates to:
  /// **'That day'**
  String get thatDay;

  /// No description provided for @thatDay2.
  ///
  /// In en, this message translates to:
  /// **'that day'**
  String get thatDay2;

  /// No description provided for @thatFileIsNotASANDProgram.
  ///
  /// In en, this message translates to:
  /// **'That file is not a TANS program.'**
  String get thatFileIsNotASANDProgram;

  /// No description provided for @theChanceYouAreInTheSame.
  ///
  /// In en, this message translates to:
  /// **'The chance you are in the same state, asleep or awake, at the same time on consecutive days: 100 is '**
  String get theChanceYouAreInTheSame;

  /// No description provided for @theDefaultP0.
  ///
  /// In en, this message translates to:
  /// **'The default {p0}'**
  String theDefaultP0(String p0);

  /// No description provided for @theECGThePublishedBandsComeFrom.
  ///
  /// In en, this message translates to:
  /// **'the ECG the published bands come from. TANS learns your range from 5-minute stretches when you sit '**
  String get theECGThePublishedBandsComeFrom;

  /// No description provided for @theGapBetweenOnePairAndThe.
  ///
  /// In en, this message translates to:
  /// **'The gap between one pair and the next.'**
  String get theGapBetweenOnePairAndThe;

  /// No description provided for @theHighEndOf.
  ///
  /// In en, this message translates to:
  /// **'the high end of'**
  String get theHighEndOf;

  /// No description provided for @theLast14DaysAtMost50.
  ///
  /// In en, this message translates to:
  /// **'The last 14 days, at most 50 MB'**
  String get theLast14DaysAtMost50;

  /// No description provided for @theLast60DaysOfHRVResting.
  ///
  /// In en, this message translates to:
  /// **'The last 60 days of HRV, resting heart rate and breathing start your Reserve and the normal '**
  String get theLast60DaysOfHRVResting;

  /// No description provided for @theLast7Nights.
  ///
  /// In en, this message translates to:
  /// **'The last 7 nights'**
  String get theLast7Nights;

  /// No description provided for @theLightestPlateYouCanPutOn.
  ///
  /// In en, this message translates to:
  /// **'The lightest plate you can put on a bar.'**
  String get theLightestPlateYouCanPutOn;

  /// No description provided for @theLowEndOf.
  ///
  /// In en, this message translates to:
  /// **'the low end of'**
  String get theLowEndOf;

  /// No description provided for @theLowest30MinuteAverageHeartRate.
  ///
  /// In en, this message translates to:
  /// **'The lowest 30-minute average heart rate during sleep (windows need 80 % valid seconds). The '**
  String get theLowest30MinuteAverageHeartRate;

  /// No description provided for @theMedianOfSettledSkinTemperatureReadings.
  ///
  /// In en, this message translates to:
  /// **'The median of settled skin-temperature readings during sleep, after the first 30 minutes '**
  String get theMedianOfSettledSkinTemperatureReadings;

  /// No description provided for @theMedianOfTheNightsThatHave.
  ///
  /// In en, this message translates to:
  /// **'the median of the nights that have it; the band is the middle of their spread.'**
  String get theMedianOfTheNightsThatHave;

  /// No description provided for @theMiddleOf.
  ///
  /// In en, this message translates to:
  /// **'the middle of'**
  String get theMiddleOf;

  /// No description provided for @theNight.
  ///
  /// In en, this message translates to:
  /// **'The night'**
  String get theNight;

  /// No description provided for @theOvernightRefillNeeds7EarlierNights.
  ///
  /// In en, this message translates to:
  /// **'The overnight refill needs 7 earlier nights to know your normal; it appears on the 8th.'**
  String get theOvernightRefillNeeds7EarlierNights;

  /// No description provided for @thePhoneThenKeepsOnlyWhatThe.
  ///
  /// In en, this message translates to:
  /// **'the phone then keeps only what the app needs.'**
  String get thePhoneThenKeepsOnlyWhatThe;

  /// No description provided for @thePlan.
  ///
  /// In en, this message translates to:
  /// **'The plan'**
  String get thePlan;

  /// No description provided for @theRangeYourWHOOPHistoryPutThem.
  ///
  /// In en, this message translates to:
  /// **'the range your WHOOP history put them in.'**
  String get theRangeYourWHOOPHistoryPutThem;

  /// No description provided for @theSameRoundsCostYouLessHeart.
  ///
  /// In en, this message translates to:
  /// **'The same rounds cost you less: heart rate {p0} bpm lower, and it falls {p1} bpm further in the minute after each round.'**
  String theSameRoundsCostYouLessHeart(String p0, String p1);

  /// No description provided for @theSleepRegularityIndexNeeds7Nights.
  ///
  /// In en, this message translates to:
  /// **'The Sleep Regularity Index needs 7 nights in a row. Meanwhile: bedtime varies by '**
  String get theSleepRegularityIndexNeeds7Nights;

  /// No description provided for @theSmallPlateSomeStacksHaveOn.
  ///
  /// In en, this message translates to:
  /// **'The small plate some stacks have on a peg or magnet.'**
  String get theSmallPlateSomeStacksHaveOn;

  /// No description provided for @theStrapBuzzesAtEveryStartAnd.
  ///
  /// In en, this message translates to:
  /// **'The strap buzzes at every start and end'**
  String get theStrapBuzzesAtEveryStartAnd;

  /// No description provided for @theStrapFound.
  ///
  /// In en, this message translates to:
  /// **'The strap found'**
  String get theStrapFound;

  /// No description provided for @theStrapHasNoHeartRateFor.
  ///
  /// In en, this message translates to:
  /// **'The strap has no heart rate for that time, so this is kept for your record and adds no Load.'**
  String get theStrapHasNoHeartRateFor;

  /// No description provided for @theStrapIsNotAcceptingThisIPhone.
  ///
  /// In en, this message translates to:
  /// **'The strap is not accepting this iPhone yet'**
  String get theStrapIsNotAcceptingThisIPhone;

  /// No description provided for @theStrapSHeartRateAndLoad.
  ///
  /// In en, this message translates to:
  /// **'The strap\'s heart rate and Load for that time are attached.'**
  String get theStrapSHeartRateAndLoad;

  /// No description provided for @theTenseStretchWasP0ToP1.
  ///
  /// In en, this message translates to:
  /// **'The tense stretch was {p0} to {p1}.'**
  String theTenseStretchWasP0ToP1(String p0, String p1);

  /// No description provided for @theTrendAppearsWithTheSecondNight.
  ///
  /// In en, this message translates to:
  /// **'The trend appears with the second night.'**
  String get theTrendAppearsWithTheSecondNight;

  /// No description provided for @theWeekAhead.
  ///
  /// In en, this message translates to:
  /// **'The week ahead'**
  String get theWeekAhead;

  /// No description provided for @theWeightYouHaveNowStays.
  ///
  /// In en, this message translates to:
  /// **'the weight you have now stays.'**
  String get theWeightYouHaveNowStays;

  /// No description provided for @theP0WeeksP1StalledAreThe.
  ///
  /// In en, this message translates to:
  /// **'The {p0} weeks {p1} stalled are the {p2} weeks Load rose and Reserve fell.'**
  String theP0WeeksP1StalledAreThe(String p0, String p1, String p2);

  /// No description provided for @theirScoresAreNeverShown.
  ///
  /// In en, this message translates to:
  /// **'Their scores are never shown.'**
  String get theirScoresAreNeverShown;

  /// No description provided for @theyFillYourCardsUntilSANDHas.
  ///
  /// In en, this message translates to:
  /// **'They fill your cards until TANS has nights of its own, always marked as from your earlier app. '**
  String get theyFillYourCardsUntilSANDHas;

  /// No description provided for @theyTellSANDWhatEachActivityWas.
  ///
  /// In en, this message translates to:
  /// **'They tell TANS what each activity was.'**
  String get theyTellSANDWhatEachActivityWas;

  /// No description provided for @thisExportIsFromANewerSAND.
  ///
  /// In en, this message translates to:
  /// **'This export is from a newer SAND or TANS. Update the app, then restore.'**
  String get thisExportIsFromANewerSAND;

  /// No description provided for @thisFileIsNotASANDDatabase.
  ///
  /// In en, this message translates to:
  /// **'This file is not a SAND or TANS database.'**
  String get thisFileIsNotASANDDatabase;

  /// No description provided for @thisMachine.
  ///
  /// In en, this message translates to:
  /// **'This machine'**
  String get thisMachine;

  /// No description provided for @thisPhoneHasNoStepCounter.
  ///
  /// In en, this message translates to:
  /// **'this phone has no step counter'**
  String get thisPhoneHasNoStepCounter;

  /// No description provided for @thisReplacesEverythingOnThisPhoneWith.
  ///
  /// In en, this message translates to:
  /// **'This replaces everything on this phone with the export. TANS saves your current data first, so you can restore that file if you need it back.'**
  String get thisReplacesEverythingOnThisPhoneWith;

  /// No description provided for @thisSessionDidNotStartGoBack.
  ///
  /// In en, this message translates to:
  /// **'This session did not start. Go back and try again.'**
  String get thisSessionDidNotStartGoBack;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @thisWeek2.
  ///
  /// In en, this message translates to:
  /// **'this week'**
  String get thisWeek2;

  /// No description provided for @three.
  ///
  /// In en, this message translates to:
  /// **'Three'**
  String get three;

  /// No description provided for @thu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get thu;

  /// No description provided for @thursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get thursday;

  /// No description provided for @tick10SetsAWeekACommon.
  ///
  /// In en, this message translates to:
  /// **'Tick: 10 sets a week, a common reference for growth (Schoenfeld 2017). Secondary muscles count half.'**
  String get tick10SetsAWeekACommon;

  /// No description provided for @tickedOffWhenDone.
  ///
  /// In en, this message translates to:
  /// **'Ticked off when done.'**
  String get tickedOffWhenDone;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @timeAsleep.
  ///
  /// In en, this message translates to:
  /// **'Time asleep'**
  String get timeAsleep;

  /// No description provided for @timeInHeartRateZones.
  ///
  /// In en, this message translates to:
  /// **'Time in heart-rate zones'**
  String get timeInHeartRateZones;

  /// No description provided for @timeInZones.
  ///
  /// In en, this message translates to:
  /// **'Time in zones'**
  String get timeInZones;

  /// No description provided for @timeLeft.
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get timeLeft;

  /// No description provided for @timeToWindDown.
  ///
  /// In en, this message translates to:
  /// **'Time to wind down.'**
  String get timeToWindDown;

  /// No description provided for @timeP0.
  ///
  /// In en, this message translates to:
  /// **'Time {p0}.'**
  String timeP0(String p0);

  /// No description provided for @timelineOfP0RoundsStartOnThe.
  ///
  /// In en, this message translates to:
  /// **'Timeline of {p0} rounds. Start on the buzzer, {p1}'**
  String timelineOfP0RoundsStartOnThe(String p0, String p1);

  /// No description provided for @timesAWeek.
  ///
  /// In en, this message translates to:
  /// **'Times a week'**
  String get timesAWeek;

  /// No description provided for @timestrip.
  ///
  /// In en, this message translates to:
  /// **'TimeStrip'**
  String get timestrip;

  /// No description provided for @tintTheMorningLevelThatDayDot.
  ///
  /// In en, this message translates to:
  /// **'Tint: the morning level that day. Dot: training. Tap any day with data to open it as it was.'**
  String get tintTheMorningLevelThatDayDot;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @toBeBackToYourUsual.
  ///
  /// In en, this message translates to:
  /// **'to be back to your usual'**
  String get toBeBackToYourUsual;

  /// No description provided for @toBeatToday.
  ///
  /// In en, this message translates to:
  /// **'To beat today'**
  String get toBeatToday;

  /// No description provided for @toCome.
  ///
  /// In en, this message translates to:
  /// **'to come'**
  String get toCome;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @todaySLoadSoFar.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Load, so far'**
  String get todaySLoadSoFar;

  /// No description provided for @todaySNaps.
  ///
  /// In en, this message translates to:
  /// **'Today\'s naps'**
  String get todaySNaps;

  /// No description provided for @todaySRoomUsed.
  ///
  /// In en, this message translates to:
  /// **'Today\'s room used'**
  String get todaySRoomUsed;

  /// No description provided for @todaySPlan.
  ///
  /// In en, this message translates to:
  /// **'Today’s plan'**
  String get todaySPlan;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @tomorrowLikelyP0P1.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow likely {p0}–{p1}'**
  String tomorrowLikelyP0P1(String p0, String p1);

  /// No description provided for @tomorrowSForecast.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow\'s forecast'**
  String get tomorrowSForecast;

  /// No description provided for @tomorrowIfYouDo.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow, if you do'**
  String get tomorrowIfYouDo;

  /// No description provided for @tonight.
  ///
  /// In en, this message translates to:
  /// **'Tonight'**
  String get tonight;

  /// No description provided for @tonightAppearsAfterYourFirstNight.
  ///
  /// In en, this message translates to:
  /// **'Tonight appears after your first night.'**
  String get tonightAppearsAfterYourFirstNight;

  /// No description provided for @tonightIsP0P1NothingToRepay.
  ///
  /// In en, this message translates to:
  /// **'Tonight is {p0} {p1}: nothing to repay.'**
  String tonightIsP0P1NothingToRepay(String p0, String p1);

  /// No description provided for @tonightSBedtimeMakesItUp.
  ///
  /// In en, this message translates to:
  /// **'Tonight\'s bedtime makes it up.'**
  String get tonightSBedtimeMakesItUp;

  /// No description provided for @tonightInBedByP0.
  ///
  /// In en, this message translates to:
  /// **'Tonight: in bed by {p0}'**
  String tonightInBedByP0(String p0);

  /// No description provided for @tonightcardLate.
  ///
  /// In en, this message translates to:
  /// **'TonightCard, late'**
  String get tonightcardLate;

  /// No description provided for @topOrBottom.
  ///
  /// In en, this message translates to:
  /// **'top or bottom'**
  String get topOrBottom;

  /// No description provided for @topSet.
  ///
  /// In en, this message translates to:
  /// **'Top set'**
  String get topSet;

  /// No description provided for @touchADay.
  ///
  /// In en, this message translates to:
  /// **'Touch a day'**
  String get touchADay;

  /// No description provided for @touchADayDashedP0.
  ///
  /// In en, this message translates to:
  /// **'Touch a day. Dashed: {p0}'**
  String touchADayDashedP0(String p0);

  /// No description provided for @touchTheNightToReadIt.
  ///
  /// In en, this message translates to:
  /// **'Touch the night to read it'**
  String get touchTheNightToReadIt;

  /// No description provided for @touchToReadAnyMoment.
  ///
  /// In en, this message translates to:
  /// **'Touch to read any moment'**
  String get touchToReadAnyMoment;

  /// No description provided for @training.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get training;

  /// No description provided for @trains.
  ///
  /// In en, this message translates to:
  /// **'Trains'**
  String get trains;

  /// No description provided for @travel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get travel;

  /// No description provided for @trend.
  ///
  /// In en, this message translates to:
  /// **'Trend'**
  String get trend;

  /// No description provided for @triangle.
  ///
  /// In en, this message translates to:
  /// **'Triangle'**
  String get triangle;

  /// No description provided for @tue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get tue;

  /// No description provided for @tuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get tuesday;

  /// No description provided for @turnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get turnOn;

  /// No description provided for @turnOnPlaces.
  ///
  /// In en, this message translates to:
  /// **'Turn on places'**
  String get turnOnPlaces;

  /// No description provided for @turnOnPlacesSoTheVisitsYou.
  ///
  /// In en, this message translates to:
  /// **'Turn on places so the visits you make are noted.'**
  String get turnOnPlacesSoTheVisitsYou;

  /// No description provided for @turnedOffInIPhoneSettings.
  ///
  /// In en, this message translates to:
  /// **'Turned off in iPhone Settings.'**
  String get turnedOffInIPhoneSettings;

  /// No description provided for @turtle.
  ///
  /// In en, this message translates to:
  /// **'Turtle'**
  String get turtle;

  /// No description provided for @two.
  ///
  /// In en, this message translates to:
  /// **'Two'**
  String get two;

  /// No description provided for @twoEasierDaysUsuallyBringYourAverage.
  ///
  /// In en, this message translates to:
  /// **'Two easier days usually bring your average back into your normal.'**
  String get twoEasierDaysUsuallyBringYourAverage;

  /// No description provided for @twoSessionsDrawTheChart.
  ///
  /// In en, this message translates to:
  /// **'Two sessions draw the chart.'**
  String get twoSessionsDrawTheChart;

  /// No description provided for @under3HAsleep.
  ///
  /// In en, this message translates to:
  /// **'Under 3 h asleep'**
  String get under3HAsleep;

  /// No description provided for @underTheHealthy10DipOnP0.
  ///
  /// In en, this message translates to:
  /// **'Under the healthy 10 % dip on {p0} of the last {p1} nights.'**
  String underTheHealthy10DipOnP0(String p0, String p1);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @undoSet.
  ///
  /// In en, this message translates to:
  /// **'Undo set'**
  String get undoSet;

  /// No description provided for @unnamedPlace.
  ///
  /// In en, this message translates to:
  /// **'Unnamed place'**
  String get unnamedPlace;

  /// No description provided for @unreadableTheScoreIsTheBaevskyStress.
  ///
  /// In en, this message translates to:
  /// **'unreadable. The score is the Baevsky Stress Index of the beat intervals: narrow, regular beats mean '**
  String get unreadableTheScoreIsTheBaevskyStress;

  /// No description provided for @untilTheDayIsWrittenForThe.
  ///
  /// In en, this message translates to:
  /// **'Until the day is written for the Mac'**
  String get untilTheDayIsWrittenForThe;

  /// No description provided for @untilTwoWeeksOfYourOwnStill.
  ///
  /// In en, this message translates to:
  /// **'until two weeks of your own still windows exist, then your own: median ± 1 and + 2 robust standard '**
  String get untilTwoWeeksOfYourOwnStill;

  /// No description provided for @untilYouStop.
  ///
  /// In en, this message translates to:
  /// **'until you stop'**
  String get untilYouStop;

  /// No description provided for @unusuallyUpAndDownThisWeekMore.
  ///
  /// In en, this message translates to:
  /// **'Unusually up and down this week: more than any normal week.'**
  String get unusuallyUpAndDownThisWeekMore;

  /// No description provided for @up01Kg.
  ///
  /// In en, this message translates to:
  /// **'Up 0.1 kg'**
  String get up01Kg;

  /// No description provided for @up3BpmOrMoreFor3.
  ///
  /// In en, this message translates to:
  /// **'Up 3 bpm or more for 3 nights: a common early sign of illness or too little recovery.'**
  String get up3BpmOrMoreFor3;

  /// No description provided for @upToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get upToDate;

  /// No description provided for @upP0In12WeeksAboutP1.
  ///
  /// In en, this message translates to:
  /// **'Up {p0} in 12 weeks, about {p1} {p2} a week, and still rising.'**
  String upP0In12WeeksAboutP1(String p0, String p1, String p2);

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @upperAPlanned.
  ///
  /// In en, this message translates to:
  /// **'Upper A planned'**
  String get upperAPlanned;

  /// No description provided for @upperA1800.
  ///
  /// In en, this message translates to:
  /// **'Upper A · 18:00'**
  String get upperA1800;

  /// No description provided for @useThisRoute.
  ///
  /// In en, this message translates to:
  /// **'Use this route'**
  String get useThisRoute;

  /// No description provided for @used.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get used;

  /// No description provided for @usedByBeingAwake.
  ///
  /// In en, this message translates to:
  /// **'Used by being awake'**
  String get usedByBeingAwake;

  /// No description provided for @usedByLoad.
  ///
  /// In en, this message translates to:
  /// **'Used by Load'**
  String get usedByLoad;

  /// No description provided for @usedOnlyForCaloriesRestingEnergyMifflin.
  ///
  /// In en, this message translates to:
  /// **'Used only for calories: resting energy (Mifflin–St Jeor) and energy from heart rate (Keytel). '**
  String get usedOnlyForCaloriesRestingEnergyMifflin;

  /// No description provided for @using8HUntilSANDLearnsYour.
  ///
  /// In en, this message translates to:
  /// **'Using 8 h until TANS learns your need'**
  String get using8HUntilSANDLearnsYour;

  /// No description provided for @usual.
  ///
  /// In en, this message translates to:
  /// **'Usual'**
  String get usual;

  /// No description provided for @usualMedian30Mornings.
  ///
  /// In en, this message translates to:
  /// **'Usual (median, 30 mornings)'**
  String get usualMedian30Mornings;

  /// No description provided for @usualBedtimeP0.
  ///
  /// In en, this message translates to:
  /// **'usual bedtime {p0}'**
  String usualBedtimeP0(String p0);

  /// No description provided for @usualDay.
  ///
  /// In en, this message translates to:
  /// **'usual day'**
  String get usualDay;

  /// No description provided for @usualNeed.
  ///
  /// In en, this message translates to:
  /// **'Usual need'**
  String get usualNeed;

  /// No description provided for @usualWakeP0.
  ///
  /// In en, this message translates to:
  /// **'usual wake {p0}'**
  String usualWakeP0(String p0);

  /// No description provided for @usualP0P1.
  ///
  /// In en, this message translates to:
  /// **'usual {p0}–{p1}'**
  String usualP0P1(String p0, String p1);

  /// No description provided for @usuallyAboutP0P1InsideTodayS.
  ///
  /// In en, this message translates to:
  /// **'Usually about {p0} {p1}, inside today\'s room of about {p2}.'**
  String usuallyAboutP0P1InsideTodayS(String p0, String p1, String p2);

  /// No description provided for @usuallyAboutP0P1.
  ///
  /// In en, this message translates to:
  /// **'Usually about {p0} {p1}.'**
  String usuallyAboutP0P1(String p0, String p1);

  /// No description provided for @usuallyAboutP0P1AboutP2Of.
  ///
  /// In en, this message translates to:
  /// **'Usually about {p0} {p1}. About {p2} of today\'s room is left.'**
  String usuallyAboutP0P1AboutP2Of(String p0, String p1, String p2);

  /// No description provided for @usuallyAboutP0P1TodaySRoom.
  ///
  /// In en, this message translates to:
  /// **'Usually about {p0} {p1}. Today\'s room is used up.'**
  String usuallyAboutP0P1TodaySRoom(String p0, String p1);

  /// No description provided for @valuesMayStillChange.
  ///
  /// In en, this message translates to:
  /// **'Values may still change.'**
  String get valuesMayStillChange;

  /// No description provided for @vanDongenEtAl2003DocsMetrics.
  ///
  /// In en, this message translates to:
  /// **'Van Dongen et al. 2003; docs/metrics/21-sleep-details.md'**
  String get vanDongenEtAl2003DocsMetrics;

  /// No description provided for @vanHees20152018PerezPozuelo2022.
  ///
  /// In en, this message translates to:
  /// **'van Hees 2015, 2018; Perez-Pozuelo 2022; Task Force 1996; Phillips 2017; Van Dongen 2003'**
  String get vanHees20152018PerezPozuelo2022;

  /// No description provided for @verdictP0.
  ///
  /// In en, this message translates to:
  /// **'verdict {p0}'**
  String verdictP0(String p0);

  /// No description provided for @videosAndFormGuidesOnTheWeb.
  ///
  /// In en, this message translates to:
  /// **'Videos and form guides on the web'**
  String get videosAndFormGuidesOnTheWeb;

  /// No description provided for @voltage.
  ///
  /// In en, this message translates to:
  /// **'Voltage'**
  String get voltage;

  /// No description provided for @volume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get volume;

  /// No description provided for @voMax.
  ///
  /// In en, this message translates to:
  /// **'VO₂max'**
  String get voMax;

  /// No description provided for @waitingForActivity.
  ///
  /// In en, this message translates to:
  /// **'Waiting for activity'**
  String get waitingForActivity;

  /// No description provided for @waitingForGPSOutdoorsWithAClear.
  ///
  /// In en, this message translates to:
  /// **'Waiting for GPS. Outdoors with a clear sky is quickest.'**
  String get waitingForGPSOutdoorsWithAClear;

  /// No description provided for @waitingForMotionFitness.
  ///
  /// In en, this message translates to:
  /// **'waiting for Motion & Fitness'**
  String get waitingForMotionFitness;

  /// No description provided for @waitingForTheMac.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the Mac'**
  String get waitingForTheMac;

  /// No description provided for @waitingForTheStrap.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the strap'**
  String get waitingForTheStrap;

  /// No description provided for @wake.
  ///
  /// In en, this message translates to:
  /// **'Wake'**
  String get wake;

  /// No description provided for @wakeTimeSpreadSD.
  ///
  /// In en, this message translates to:
  /// **'Wake time spread (SD)'**
  String get wakeTimeSpreadSD;

  /// No description provided for @wakingIsTheLooseEndItVaries.
  ///
  /// In en, this message translates to:
  /// **'Waking is the loose end: it varies by ± {p0} min, bedtime by ± {p1} min.'**
  String wakingIsTheLooseEndItVaries(String p0, String p1);

  /// No description provided for @walk.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get walk;

  /// No description provided for @walkingAboutLightEffortAndP0Short.
  ///
  /// In en, this message translates to:
  /// **'walking about, light effort, and {p0} short {p1} under the activity bar'**
  String walkingAboutLightEffortAndP0Short(String p0, String p1);

  /// No description provided for @walkingAboutStandingLightEffort.
  ///
  /// In en, this message translates to:
  /// **'walking about, standing, light effort'**
  String get walkingAboutStandingLightEffort;

  /// No description provided for @warmUp.
  ///
  /// In en, this message translates to:
  /// **'Warm-up'**
  String get warmUp;

  /// No description provided for @wasThisP0.
  ///
  /// In en, this message translates to:
  /// **'Was this {p0}?'**
  String wasThisP0(String p0);

  /// No description provided for @wearTheStrapTonight.
  ///
  /// In en, this message translates to:
  /// **'Wear the strap tonight.'**
  String get wearTheStrapTonight;

  /// No description provided for @wed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get wed;

  /// No description provided for @wednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesday;

  /// No description provided for @week1Starts.
  ///
  /// In en, this message translates to:
  /// **'Week 1 starts'**
  String get week1Starts;

  /// No description provided for @weekByWeek.
  ///
  /// In en, this message translates to:
  /// **'Week by week'**
  String get weekByWeek;

  /// No description provided for @weekOfP0.
  ///
  /// In en, this message translates to:
  /// **'Week of {p0}'**
  String weekOfP0(String p0);

  /// No description provided for @weekP0.
  ///
  /// In en, this message translates to:
  /// **'Week {p0}'**
  String weekP0(String p0);

  /// No description provided for @weekP0P1.
  ///
  /// In en, this message translates to:
  /// **'week {p0}{p1}'**
  String weekP0P1(String p0, String p1);

  /// No description provided for @weekchart.
  ///
  /// In en, this message translates to:
  /// **'WeekChart'**
  String get weekchart;

  /// No description provided for @weekdays.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get weekdays;

  /// No description provided for @weeklyVolume.
  ///
  /// In en, this message translates to:
  /// **'Weekly volume'**
  String get weeklyVolume;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @weightKg.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get weightKg;

  /// No description provided for @weightStackPinAtP0P1.
  ///
  /// In en, this message translates to:
  /// **'Weight stack, pin at {p0} {p1}'**
  String weightStackPinAtP0P1(String p0, String p1);

  /// No description provided for @weightP0KgLongPressToType.
  ///
  /// In en, this message translates to:
  /// **'Weight {p0} kg. Long press to type.'**
  String weightP0KgLongPressToType(String p0);

  /// No description provided for @weight1Reps30ARecordIs.
  ///
  /// In en, this message translates to:
  /// **'weight × (1 + reps ÷ 30). A record is a new best for the estimate or for any rep count.'**
  String get weight1Reps30ARecordIs;

  /// No description provided for @weightruler.
  ///
  /// In en, this message translates to:
  /// **'WeightRuler'**
  String get weightruler;

  /// No description provided for @weights.
  ///
  /// In en, this message translates to:
  /// **'Weights'**
  String get weights;

  /// No description provided for @wellAboveYourNormal.
  ///
  /// In en, this message translates to:
  /// **'well above your normal'**
  String get wellAboveYourNormal;

  /// No description provided for @wellBelowYourNormal.
  ///
  /// In en, this message translates to:
  /// **'well below your normal'**
  String get wellBelowYourNormal;

  /// No description provided for @whatHappened.
  ///
  /// In en, this message translates to:
  /// **'What happened'**
  String get whatHappened;

  /// No description provided for @whatMovedIt.
  ///
  /// In en, this message translates to:
  /// **'What moved it'**
  String get whatMovedIt;

  /// No description provided for @whatSANDDoesWithThem.
  ///
  /// In en, this message translates to:
  /// **'What TANS does with them'**
  String get whatSANDDoesWithThem;

  /// No description provided for @whatStandsOut.
  ///
  /// In en, this message translates to:
  /// **'What stands out'**
  String get whatStandsOut;

  /// No description provided for @whatToDo.
  ///
  /// In en, this message translates to:
  /// **'What to do'**
  String get whatToDo;

  /// No description provided for @whatWasIt.
  ///
  /// In en, this message translates to:
  /// **'what was it?'**
  String get whatWasIt;

  /// No description provided for @whatWasThis.
  ///
  /// In en, this message translates to:
  /// **'What was this?'**
  String get whatWasThis;

  /// No description provided for @whatYouDid.
  ///
  /// In en, this message translates to:
  /// **'What you did'**
  String get whatYouDid;

  /// No description provided for @whatYouWorkOn.
  ///
  /// In en, this message translates to:
  /// **'What you work on'**
  String get whatYouWorkOn;

  /// No description provided for @when.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get when;

  /// No description provided for @whenADetectedActivityEndsAndNeeds.
  ///
  /// In en, this message translates to:
  /// **'When a detected activity ends and needs confirming'**
  String get whenADetectedActivityEndsAndNeeds;

  /// No description provided for @whenADownloadFromTheStrapGets.
  ///
  /// In en, this message translates to:
  /// **'When a download from the strap gets stuck'**
  String get whenADownloadFromTheStrapGets;

  /// No description provided for @whenSANDSeesYouStartALift.
  ///
  /// In en, this message translates to:
  /// **'When TANS sees you start a lift or BJJ'**
  String get whenSANDSeesYouStartALift;

  /// No description provided for @whenTheBatteryWillNotLastThe.
  ///
  /// In en, this message translates to:
  /// **'When the battery will not last the night'**
  String get whenTheBatteryWillNotLastThe;

  /// No description provided for @whenTheReferenceSitsInsideTheMiddle.
  ///
  /// In en, this message translates to:
  /// **'when the reference sits inside the middle 80 % of its heart rates. Easy time is zones 1–2; about 80 % easy is the '**
  String get whenTheReferenceSitsInsideTheMiddle;

  /// No description provided for @whenTheStrapHasNotBeenHeard.
  ///
  /// In en, this message translates to:
  /// **'When the strap has not been heard for 6 h'**
  String get whenTheStrapHasNotBeenHeard;

  /// No description provided for @whenTheStrapHasProbablyRunFlat.
  ///
  /// In en, this message translates to:
  /// **'When the strap has probably run flat'**
  String get whenTheStrapHasProbablyRunFlat;

  /// No description provided for @whenTheStrapHoldsMoreThanIt.
  ///
  /// In en, this message translates to:
  /// **'When the strap holds more than it can keep'**
  String get whenTheStrapHoldsMoreThanIt;

  /// No description provided for @whenTheStrapIsOffYourWrist.
  ///
  /// In en, this message translates to:
  /// **'When the strap is off your wrist at bedtime'**
  String get whenTheStrapIsOffYourWrist;

  /// No description provided for @whenTheStrapReaches15.
  ///
  /// In en, this message translates to:
  /// **'When the strap reaches 15 %'**
  String get whenTheStrapReaches15;

  /// No description provided for @whenTheStrapReturnsAfter6H.
  ///
  /// In en, this message translates to:
  /// **'When the strap returns after 6 h or more'**
  String get whenTheStrapReturnsAfter6H;

  /// No description provided for @whenTodaySLoadReachesTheRoom.
  ///
  /// In en, this message translates to:
  /// **'When today\'s Load reaches the room for today'**
  String get whenTodaySLoadReachesTheRoom;

  /// No description provided for @whenYouSleep.
  ///
  /// In en, this message translates to:
  /// **'When you sleep'**
  String get whenYouSleep;

  /// No description provided for @whenP0.
  ///
  /// In en, this message translates to:
  /// **'When · {p0}'**
  String whenP0(String p0);

  /// No description provided for @whereItWent.
  ///
  /// In en, this message translates to:
  /// **'Where it went'**
  String get whereItWent;

  /// No description provided for @whereYesterdayEnded.
  ///
  /// In en, this message translates to:
  /// **'where yesterday ended'**
  String get whereYesterdayEnded;

  /// No description provided for @whereYouAreIsTheStrongestClue.
  ///
  /// In en, this message translates to:
  /// **'Where you are is the strongest clue to what an activity was. Places stay on this phone.'**
  String get whereYouAreIsTheStrongestClue;

  /// No description provided for @whereYouSpentIt.
  ///
  /// In en, this message translates to:
  /// **'Where you spent it'**
  String get whereYouSpentIt;

  /// No description provided for @whileTheSensorWarmsWhatMattersIs.
  ///
  /// In en, this message translates to:
  /// **'while the sensor warms. What matters is the change against your own normal (the median of up to 30 '**
  String get whileTheSensorWarmsWhatMattersIs;

  /// No description provided for @whileYourHeartRateSaysYouAre.
  ///
  /// In en, this message translates to:
  /// **'While your heart rate says you are active, so TANS learns what each activity looks like. '**
  String get whileYourHeartRateSaysYouAre;

  /// No description provided for @whileYourStrapWasFlat.
  ///
  /// In en, this message translates to:
  /// **'While your strap was flat'**
  String get whileYourStrapWasFlat;

  /// No description provided for @whileYourStrapWasOffYourWrist.
  ///
  /// In en, this message translates to:
  /// **'While your strap was off your wrist'**
  String get whileYourStrapWasOffYourWrist;

  /// No description provided for @whileYourStrapWasnTRecording.
  ///
  /// In en, this message translates to:
  /// **'While your strap wasn\'t recording'**
  String get whileYourStrapWasnTRecording;

  /// No description provided for @white.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get white;

  /// No description provided for @whoop40.
  ///
  /// In en, this message translates to:
  /// **'WHOOP 4.0'**
  String get whoop40;

  /// No description provided for @whoop40RMSSDVsECGCCC.
  ///
  /// In en, this message translates to:
  /// **'WHOOP 4.0 RMSSD vs ECG: CCC 0.94 (Dial 2025)'**
  String get whoop40RMSSDVsECGCCC;

  /// No description provided for @whoopAndNOOP.
  ///
  /// In en, this message translates to:
  /// **'WHOOP and NOOP'**
  String get whoopAndNOOP;

  /// No description provided for @whoopNOOP.
  ///
  /// In en, this message translates to:
  /// **'WHOOP, NOOP'**
  String get whoopNOOP;

  /// No description provided for @whySANDThinksSo.
  ///
  /// In en, this message translates to:
  /// **'Why TANS thinks so'**
  String get whySANDThinksSo;

  /// No description provided for @whyThisGuess.
  ///
  /// In en, this message translates to:
  /// **'Why this guess'**
  String get whyThisGuess;

  /// No description provided for @windDown.
  ///
  /// In en, this message translates to:
  /// **'wind down'**
  String get windDown;

  /// No description provided for @windDown2.
  ///
  /// In en, this message translates to:
  /// **'Wind down'**
  String get windDown2;

  /// No description provided for @windDownAtP0.
  ///
  /// In en, this message translates to:
  /// **'Wind down at {p0}.'**
  String windDownAtP0(String p0);

  /// No description provided for @windDownFromP0InBedBy.
  ///
  /// In en, this message translates to:
  /// **'Wind down from {p0}, in bed by {p1} for {p2} of sleep.'**
  String windDownFromP0InBedBy(String p0, String p1, String p2);

  /// No description provided for @windows.
  ///
  /// In en, this message translates to:
  /// **'Windows'**
  String get windows;

  /// No description provided for @windowsWithEnoughCleanBeatsThe7.
  ///
  /// In en, this message translates to:
  /// **'windows with enough clean beats. The 7-night rolling mean and the CV of ln RMSSD are the two '**
  String get windowsWithEnoughCleanBeatsThe7;

  /// No description provided for @wokeAtP0.
  ///
  /// In en, this message translates to:
  /// **'Woke at {p0}'**
  String wokeAtP0(String p0);

  /// No description provided for @wokeUp.
  ///
  /// In en, this message translates to:
  /// **'Woke up'**
  String get wokeUp;

  /// No description provided for @wokeP0.
  ///
  /// In en, this message translates to:
  /// **'woke {p0}'**
  String wokeP0(String p0);

  /// No description provided for @worseHealthOutcomes.
  ///
  /// In en, this message translates to:
  /// **'worse health outcomes.'**
  String get worseHealthOutcomes;

  /// No description provided for @wristMotionP0P1PublicDataModel.
  ///
  /// In en, this message translates to:
  /// **'wrist motion: {p0}, {p1} % (public-data model)'**
  String wristMotionP0P1PublicDataModel(String p0, String p1);

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @youAndParts.
  ///
  /// In en, this message translates to:
  /// **'You and + parts'**
  String get youAndParts;

  /// No description provided for @youFellAsleepAtP0AndWoke.
  ///
  /// In en, this message translates to:
  /// **'You fell asleep at {p0} and woke at {p1}, asleep for '**
  String youFellAsleepAtP0AndWoke(String p0, String p1);

  /// No description provided for @youGot.
  ///
  /// In en, this message translates to:
  /// **'You got'**
  String get youGot;

  /// No description provided for @youRecoverFasterBetweenRounds.
  ///
  /// In en, this message translates to:
  /// **'You recover faster between rounds.'**
  String get youRecoverFasterBetweenRounds;

  /// No description provided for @youSaid.
  ///
  /// In en, this message translates to:
  /// **'You said'**
  String get youSaid;

  /// No description provided for @youSleptStraightThroughWithNothingLonger.
  ///
  /// In en, this message translates to:
  /// **'You slept straight through, with nothing longer than a moment awake.'**
  String get youSleptStraightThroughWithNothingLonger;

  /// No description provided for @youWokeOnceForAboutP0Min.
  ///
  /// In en, this message translates to:
  /// **'You woke once, for about {p0} min around {p1}.'**
  String youWokeOnceForAboutP0Min(String p0, String p1);

  /// No description provided for @youWokeWithP0AfterP1Asleep.
  ///
  /// In en, this message translates to:
  /// **'You woke with {p0} after {p1} asleep. '**
  String youWokeWithP0AfterP1Asleep(String p0, String p1);

  /// No description provided for @youWokeP0TimesTheLongestFor.
  ///
  /// In en, this message translates to:
  /// **'You woke {p0} times, the longest for about {p1} min around {p2}; the dots on the chart show when.'**
  String youWokeP0TimesTheLongestFor(String p0, String p1, String p2);

  /// No description provided for @youReP0BehindOverTheLast.
  ///
  /// In en, this message translates to:
  /// **'You\'re {p0} behind over the last {p1} nights.'**
  String youReP0BehindOverTheLast(String p0, String p1);

  /// No description provided for @youVeUsedTodaySRoomP0.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used today\'s room: {p0} pts'**
  String youVeUsedTodaySRoomP0(String p0);

  /// No description provided for @youStrapNotPaired.
  ///
  /// In en, this message translates to:
  /// **'You. Strap not paired'**
  String get youStrapNotPaired;

  /// No description provided for @youStrapP0P1.
  ///
  /// In en, this message translates to:
  /// **'You. Strap {p0}{p1}'**
  String youStrapP0P1(String p0, String p1);

  /// No description provided for @your7NightAverageP0LeftYour.
  ///
  /// In en, this message translates to:
  /// **'Your 7-night average {p0} left your normal {p1}, on the {p2} side.'**
  String your7NightAverageP0LeftYour(String p0, String p1, String p2);

  /// No description provided for @yourBedtimeHasMovedP0P1Over.
  ///
  /// In en, this message translates to:
  /// **'Your bedtime has moved {p0} {p1} over {p2} nights.'**
  String yourBedtimeHasMovedP0P1Over(String p0, String p1, String p2);

  /// No description provided for @yourBody.
  ///
  /// In en, this message translates to:
  /// **'Your body'**
  String get yourBody;

  /// No description provided for @yourBodyIsFightingSomethingRestOr.
  ///
  /// In en, this message translates to:
  /// **'Your body is fighting something. Rest or keep it easy.'**
  String get yourBodyIsFightingSomethingRestOr;

  /// No description provided for @yourBodyMayBeFightingSomething.
  ///
  /// In en, this message translates to:
  /// **'Your body may be fighting something'**
  String get yourBodyMayBeFightingSomething;

  /// No description provided for @yourBodyOvernight.
  ///
  /// In en, this message translates to:
  /// **'Your body overnight'**
  String get yourBodyOvernight;

  /// No description provided for @yourBreathingIsFaster.
  ///
  /// In en, this message translates to:
  /// **'your breathing is faster'**
  String get yourBreathingIsFaster;

  /// No description provided for @yourBreathingIsSlower.
  ///
  /// In en, this message translates to:
  /// **'your breathing is slower'**
  String get yourBreathingIsSlower;

  /// No description provided for @yourData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get yourData;

  /// No description provided for @yourDay.
  ///
  /// In en, this message translates to:
  /// **'Your day'**
  String get yourDay;

  /// No description provided for @yourDayWhileStill.
  ///
  /// In en, this message translates to:
  /// **'Your day, while still'**
  String get yourDayWhileStill;

  /// No description provided for @yourEasyPaceAtP0BpmIs.
  ///
  /// In en, this message translates to:
  /// **'Your easy pace at {p0} bpm is steady.'**
  String yourEasyPaceAtP0BpmIs(String p0);

  /// No description provided for @yourEasyRunsAreFasterAtThe.
  ///
  /// In en, this message translates to:
  /// **'Your easy runs are faster at the same heart rate.'**
  String get yourEasyRunsAreFasterAtThe;

  /// No description provided for @yourEvening.
  ///
  /// In en, this message translates to:
  /// **'Your evening'**
  String get yourEvening;

  /// No description provided for @yourFirstNightAppearsHereAfterThe.
  ///
  /// In en, this message translates to:
  /// **'Your first night appears here after the strap syncs it.'**
  String get yourFirstNightAppearsHereAfterThe;

  /// No description provided for @yourFirstWeighIn.
  ///
  /// In en, this message translates to:
  /// **'Your first weigh-in'**
  String get yourFirstWeighIn;

  /// No description provided for @yourGasTank.
  ///
  /// In en, this message translates to:
  /// **'Your gas tank'**
  String get yourGasTank;

  /// No description provided for @yourGoal.
  ///
  /// In en, this message translates to:
  /// **'Your goal'**
  String get yourGoal;

  /// No description provided for @yourGymAcademyOrPoolIsThe.
  ///
  /// In en, this message translates to:
  /// **'Your gym, academy or pool is the strongest clue to what an activity was.'**
  String get yourGymAcademyOrPoolIsThe;

  /// No description provided for @yourHardestSessions.
  ///
  /// In en, this message translates to:
  /// **'Your hardest sessions'**
  String get yourHardestSessions;

  /// No description provided for @yourHeartRateSettledLowestP0Bpm.
  ///
  /// In en, this message translates to:
  /// **'Your heart rate settled lowest, {p0} bpm, from {p1} to '**
  String yourHeartRateSettledLowestP0Bpm(String p0, String p1);

  /// No description provided for @yourHistorical0100.
  ///
  /// In en, this message translates to:
  /// **'your historical 0–100'**
  String get yourHistorical0100;

  /// No description provided for @yourHRVIsDown.
  ///
  /// In en, this message translates to:
  /// **'your HRV is down'**
  String get yourHRVIsDown;

  /// No description provided for @yourNeedIsStillBeingLearned.
  ///
  /// In en, this message translates to:
  /// **'your need is still being learned'**
  String get yourNeedIsStillBeingLearned;

  /// No description provided for @yourNeedIsThe75thPercentileOf.
  ///
  /// In en, this message translates to:
  /// **'Your need is the 75th percentile of time asleep on free nights (no alarm; weekends for now). Debt '**
  String get yourNeedIsThe75thPercentileOf;

  /// No description provided for @yourNormal.
  ///
  /// In en, this message translates to:
  /// **'Your normal'**
  String get yourNormal;

  /// No description provided for @yourNormal2.
  ///
  /// In en, this message translates to:
  /// **'Your normal '**
  String get yourNormal2;

  /// No description provided for @yourNormalP0P1P2.
  ///
  /// In en, this message translates to:
  /// **'your normal {p0}–{p1}{p2}'**
  String yourNormalP0P1P2(String p0, String p1, String p2);

  /// No description provided for @yourPlaces.
  ///
  /// In en, this message translates to:
  /// **'Your places'**
  String get yourPlaces;

  /// No description provided for @yourPrevious30NightsMeanAndSample.
  ///
  /// In en, this message translates to:
  /// **'your previous 30 nights (mean and sample SD; at least 7), then placed on your own historical 0–100 '**
  String get yourPrevious30NightsMeanAndSample;

  /// No description provided for @yourPrograms.
  ///
  /// In en, this message translates to:
  /// **'Your programs'**
  String get yourPrograms;

  /// No description provided for @yourProgressAppearsHereOnceYouLog.
  ///
  /// In en, this message translates to:
  /// **'Your progress appears here once you log it. {p0}'**
  String yourProgressAppearsHereOnceYouLog(String p0);

  /// No description provided for @yourReserveOnceTheNightIsScored.
  ///
  /// In en, this message translates to:
  /// **'Your Reserve, once the night is scored'**
  String get yourReserveOnceTheNightIsScored;

  /// No description provided for @yourRestingHeartRateIsUp.
  ///
  /// In en, this message translates to:
  /// **'your resting heart rate is up'**
  String get yourRestingHeartRateIsUp;

  /// No description provided for @yourSkinIsCoolerThanUsual.
  ///
  /// In en, this message translates to:
  /// **'your skin is cooler than usual'**
  String get yourSkinIsCoolerThanUsual;

  /// No description provided for @yourSkinIsWarmerThanUsual.
  ///
  /// In en, this message translates to:
  /// **'your skin is warmer than usual'**
  String get yourSkinIsWarmerThanUsual;

  /// No description provided for @yourSportsHistoryIsBuilding.
  ///
  /// In en, this message translates to:
  /// **'Your sports history is building.'**
  String get yourSportsHistoryIsBuilding;

  /// No description provided for @yourStages.
  ///
  /// In en, this message translates to:
  /// **'Your stages'**
  String get yourStages;

  /// No description provided for @yourStrapHasProbablyRunFlat.
  ///
  /// In en, this message translates to:
  /// **'Your strap has probably run flat'**
  String get yourStrapHasProbablyRunFlat;

  /// No description provided for @yourStrapIsBack.
  ///
  /// In en, this message translates to:
  /// **'Your strap is back'**
  String get yourStrapIsBack;

  /// No description provided for @yourStrapIsBackAfterP0P1.
  ///
  /// In en, this message translates to:
  /// **'Your strap is back after {p0} {p1}. Wear it tonight and Reserve returns in the morning.'**
  String yourStrapIsBackAfterP0P1(String p0, String p1);

  /// No description provided for @yourStrapIsOffYourWrist.
  ///
  /// In en, this message translates to:
  /// **'Your strap is off your wrist'**
  String get yourStrapIsOffYourWrist;

  /// No description provided for @yourStrapProbablyRanFlatBeforeLast.
  ///
  /// In en, this message translates to:
  /// **'Your strap probably ran flat before last night, so there is no night to read. Charge it and wear it tonight.'**
  String get yourStrapProbablyRanFlatBeforeLast;

  /// No description provided for @yourStrapWasOffYourWristLast.
  ///
  /// In en, this message translates to:
  /// **'Your strap was off your wrist last night, so there is no night to read.'**
  String get yourStrapWasOffYourWristLast;

  /// No description provided for @yourSwimsAreGettingFaster.
  ///
  /// In en, this message translates to:
  /// **'Your swims are getting faster.'**
  String get yourSwimsAreGettingFaster;

  /// No description provided for @yourUsual.
  ///
  /// In en, this message translates to:
  /// **'your usual'**
  String get yourUsual;

  /// No description provided for @yourUsual2.
  ///
  /// In en, this message translates to:
  /// **'Your usual'**
  String get yourUsual2;

  /// No description provided for @yourUsualP0.
  ///
  /// In en, this message translates to:
  /// **'Your usual {p0}'**
  String yourUsualP0(String p0);

  /// No description provided for @yourWeightAWeekHelms2014Build.
  ///
  /// In en, this message translates to:
  /// **'your weight a week (Helms 2014); build muscle adds 10 % (Iraki 2019). Protein: 1.6 g per kg '**
  String get yourWeightAWeekHelms2014Build;

  /// No description provided for @yourWHOOPYears.
  ///
  /// In en, this message translates to:
  /// **'Your WHOOP years'**
  String get yourWHOOPYears;

  /// No description provided for @zonesFromYourRestingP0AndMax.
  ///
  /// In en, this message translates to:
  /// **'Zones from your resting {p0} and max {p1} bpm, e.g. Near max {p2}'**
  String zonesFromYourRestingP0AndMax(String p0, String p1, String p2);

  /// No description provided for @p0P12.
  ///
  /// In en, this message translates to:
  /// **'{p0}  {p1}'**
  String p0P12(String p0, String p1);

  /// No description provided for @p0P1P2.
  ///
  /// In en, this message translates to:
  /// **'{p0}  {p1} {p2}'**
  String p0P1P2(String p0, String p1, String p2);

  /// No description provided for @p04.
  ///
  /// In en, this message translates to:
  /// **'{p0} %'**
  String p04(String p0);

  /// No description provided for @p0EasyZones12MostBase.
  ///
  /// In en, this message translates to:
  /// **'{p0} % easy (zones 1–2). Most base plans aim for about 80 %.'**
  String p0EasyZones12MostBase(String p0);

  /// No description provided for @p0Efficient.
  ///
  /// In en, this message translates to:
  /// **'{p0} % efficient'**
  String p0Efficient(String p0);

  /// No description provided for @p0OfMaxP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} % of max {p1}'**
  String p0OfMaxP1(String p0, String p1);

  /// No description provided for @p0OfNeed.
  ///
  /// In en, this message translates to:
  /// **'{p0} % of need'**
  String p0OfNeed(String p0);

  /// No description provided for @p0OfTheP1YouNeeded.
  ///
  /// In en, this message translates to:
  /// **'{p0} % of the {p1} you needed'**
  String p0OfTheP1YouNeeded(String p0, String p1);

  /// No description provided for @p0P13.
  ///
  /// In en, this message translates to:
  /// **'{p0} %{p1}'**
  String p0P13(String p0, String p1);

  /// No description provided for @p0Of30.
  ///
  /// In en, this message translates to:
  /// **'{p0} (of 30)'**
  String p0Of30(String p0);

  /// No description provided for @p0Impulse.
  ///
  /// In en, this message translates to:
  /// **'{p0} / impulse'**
  String p0Impulse(String p0);

  /// No description provided for @p0100M.
  ///
  /// In en, this message translates to:
  /// **'{p0} /100 m'**
  String p0100M(String p0);

  /// No description provided for @p0Km.
  ///
  /// In en, this message translates to:
  /// **'{p0} /km'**
  String p0Km(String p0);

  /// No description provided for @p0Min.
  ///
  /// In en, this message translates to:
  /// **'{p0} /min'**
  String p0Min(String p0);

  /// No description provided for @p0ABrokenNight.
  ///
  /// In en, this message translates to:
  /// **'{p0} A broken night.'**
  String p0ABrokenNight(String p0);

  /// No description provided for @p0AMinute.
  ///
  /// In en, this message translates to:
  /// **'{p0} a minute'**
  String p0AMinute(String p0);

  /// No description provided for @p0AShortNight.
  ///
  /// In en, this message translates to:
  /// **'{p0} A short night.'**
  String p0AShortNight(String p0);

  /// No description provided for @p0Activities.
  ///
  /// In en, this message translates to:
  /// **'{p0} activities'**
  String p0Activities(String p0);

  /// No description provided for @p0ActivitiesToConfirm.
  ///
  /// In en, this message translates to:
  /// **'{p0} activities to confirm'**
  String p0ActivitiesToConfirm(String p0);

  /// No description provided for @p0AndP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} and {p1}'**
  String p0AndP1(String p0, String p1);

  /// No description provided for @p0AsleepRefilledToP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} asleep, refilled to {p1}'**
  String p0AsleepRefilledToP1(String p0, String p1);

  /// No description provided for @p0AtP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} at {p1}'**
  String p0AtP1(String p0, String p1);

  /// No description provided for @p0AtP12.
  ///
  /// In en, this message translates to:
  /// **'{p0} at {p1}.'**
  String p0AtP12(String p0, String p1);

  /// No description provided for @p0AtP13.
  ///
  /// In en, this message translates to:
  /// **'{p0} at {p1}?'**
  String p0AtP13(String p0, String p1);

  /// No description provided for @p0AvgP1Peak.
  ///
  /// In en, this message translates to:
  /// **'{p0} avg, {p1} peak'**
  String p0AvgP1Peak(String p0, String p1);

  /// No description provided for @p0Bad.
  ///
  /// In en, this message translates to:
  /// **'{p0} bad'**
  String p0Bad(String p0);

  /// No description provided for @p0BeforePacking.
  ///
  /// In en, this message translates to:
  /// **'{p0} before packing'**
  String p0BeforePacking(String p0);

  /// No description provided for @p0BeltP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} belt{p1}'**
  String p0BeltP1(String p0, String p1);

  /// No description provided for @p0Bpm2.
  ///
  /// In en, this message translates to:
  /// **'{p0} bpm'**
  String p0Bpm2(String p0);

  /// No description provided for @p0BpmSettling.
  ///
  /// In en, this message translates to:
  /// **'{p0} bpm · settling'**
  String p0BpmSettling(String p0);

  /// No description provided for @p0ByP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} by {p1}'**
  String p0ByP1(String p0, String p1);

  /// No description provided for @p0CameUpP1InP2Weeks.
  ///
  /// In en, this message translates to:
  /// **'{p0} came up {p1} in {p2} weeks.'**
  String p0CameUpP1InP2Weeks(String p0, String p1, String p2);

  /// No description provided for @p0Copy.
  ///
  /// In en, this message translates to:
  /// **'{p0} copy'**
  String p0Copy(String p0);

  /// No description provided for @p0D.
  ///
  /// In en, this message translates to:
  /// **'{p0} d'**
  String p0D(String p0);

  /// No description provided for @p0DP1H.
  ///
  /// In en, this message translates to:
  /// **'{p0} d {p1} h'**
  String p0DP1H(String p0, String p1);

  /// No description provided for @p0Days.
  ///
  /// In en, this message translates to:
  /// **'{p0} days'**
  String p0Days(String p0);

  /// No description provided for @p0DaysFromWHOOPOrNOOPTheir.
  ///
  /// In en, this message translates to:
  /// **'{p0} days from WHOOP or NOOP. Their own scores are never shown.'**
  String p0DaysFromWHOOPOrNOOPTheir(String p0);

  /// No description provided for @p0DaysP1H.
  ///
  /// In en, this message translates to:
  /// **'{p0} days {p1} h'**
  String p0DaysP1H(String p0, String p1);

  /// No description provided for @p0DidnTComeUpInP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} didn\'t come up in {p1} weeks.'**
  String p0DidnTComeUpInP1(String p0, String p1);

  /// No description provided for @p0DownloadedEverythingIsIn.
  ///
  /// In en, this message translates to:
  /// **'{p0} downloaded. Everything is in.'**
  String p0DownloadedEverythingIsIn(String p0);

  /// No description provided for @p0Each.
  ///
  /// In en, this message translates to:
  /// **'{p0} each'**
  String p0Each(String p0);

  /// No description provided for @p0EachSide.
  ///
  /// In en, this message translates to:
  /// **'{p0} each side'**
  String p0EachSide(String p0);

  /// No description provided for @p0Earlier.
  ///
  /// In en, this message translates to:
  /// **'{p0} earlier'**
  String p0Earlier(String p0);

  /// No description provided for @p0Exercises.
  ///
  /// In en, this message translates to:
  /// **'{p0} exercises'**
  String p0Exercises(String p0);

  /// No description provided for @p0ExercisesTapToStart.
  ///
  /// In en, this message translates to:
  /// **'{p0} exercises. Tap to start.'**
  String p0ExercisesTapToStart(String p0);

  /// No description provided for @p0FewerThanTheP1WeeksBefore.
  ///
  /// In en, this message translates to:
  /// **'{p0} fewer than the {p1} weeks before'**
  String p0FewerThanTheP1WeeksBefore(String p0, String p1);

  /// No description provided for @p0ForTodaySLoad.
  ///
  /// In en, this message translates to:
  /// **'{p0} for today\'s Load'**
  String p0ForTodaySLoad(String p0);

  /// No description provided for @p0FreeNights.
  ///
  /// In en, this message translates to:
  /// **'{p0} free nights'**
  String p0FreeNights(String p0);

  /// No description provided for @p0FromNOOP.
  ///
  /// In en, this message translates to:
  /// **'{p0} from NOOP'**
  String p0FromNOOP(String p0);

  /// No description provided for @p0FromTraining.
  ///
  /// In en, this message translates to:
  /// **'{p0} from training'**
  String p0FromTraining(String p0);

  /// No description provided for @p0FromWHOOP.
  ///
  /// In en, this message translates to:
  /// **'{p0} from WHOOP'**
  String p0FromWHOOP(String p0);

  /// No description provided for @p0FromYourEarlierApp.
  ///
  /// In en, this message translates to:
  /// **'{p0} from your earlier app'**
  String p0FromYourEarlierApp(String p0);

  /// No description provided for @p0FromP1ToP2P3So.
  ///
  /// In en, this message translates to:
  /// **'{p0} from {p1} to {p2}{p3}, so {p4} no data. Your normals leave them out.'**
  String p0FromP1ToP2P3So(
    String p0,
    String p1,
    String p2,
    String p3,
    String p4,
  );

  /// No description provided for @p0G.
  ///
  /// In en, this message translates to:
  /// **'{p0} g'**
  String p0G(String p0);

  /// No description provided for @p0H.
  ///
  /// In en, this message translates to:
  /// **'{p0} h'**
  String p0H(String p0);

  /// No description provided for @p0HAgo.
  ///
  /// In en, this message translates to:
  /// **'{p0} h ago'**
  String p0HAgo(String p0);

  /// No description provided for @p0HLessThanBefore.
  ///
  /// In en, this message translates to:
  /// **'{p0} h less than before'**
  String p0HLessThanBefore(String p0);

  /// No description provided for @p0HP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} h {p1}'**
  String p0HP1(String p0, String p1);

  /// No description provided for @p0HP1M.
  ///
  /// In en, this message translates to:
  /// **'{p0} h {p1} m'**
  String p0HP1M(String p0, String p1);

  /// No description provided for @p0HP1Min.
  ///
  /// In en, this message translates to:
  /// **'{p0} h {p1} min'**
  String p0HP1Min(String p0, String p1);

  /// No description provided for @p0HardP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} hard {p1}'**
  String p0HardP1(String p0, String p1);

  /// No description provided for @p0HardP1PlannedUsualP2.
  ///
  /// In en, this message translates to:
  /// **'{p0} hard {p1} planned, usual {p2}'**
  String p0HardP1PlannedUsualP2(String p0, String p1, String p2);

  /// No description provided for @p0HasBeenStuckAtP1For.
  ///
  /// In en, this message translates to:
  /// **'{p0} has been stuck at {p1} for {p2} weeks.'**
  String p0HasBeenStuckAtP1For(String p0, String p1, String p2);

  /// No description provided for @p0HasBeenStuckAtP1Kg.
  ///
  /// In en, this message translates to:
  /// **'{p0} has been stuck at {p1} kg for {p2} weeks.'**
  String p0HasBeenStuckAtP1Kg(String p0, String p1, String p2);

  /// No description provided for @p0HRVRestingHeartRateAndSleep.
  ///
  /// In en, this message translates to:
  /// **'{p0} HRV, resting heart rate and sleep. Wear the strap each night.'**
  String p0HRVRestingHeartRateAndSleep(String p0);

  /// No description provided for @p0InBedByP1PutsTomorrow.
  ///
  /// In en, this message translates to:
  /// **'{p0} In bed by {p1} puts tomorrow back near your usual.'**
  String p0InBedByP1PutsTomorrow(String p0, String p1);

  /// No description provided for @p0InSession.
  ///
  /// In en, this message translates to:
  /// **'{p0} in session'**
  String p0InSession(String p0);

  /// No description provided for @p0KB.
  ///
  /// In en, this message translates to:
  /// **'{p0} KB'**
  String p0KB(String p0);

  /// No description provided for @p0Kcal.
  ///
  /// In en, this message translates to:
  /// **'{p0} kcal'**
  String p0Kcal(String p0);

  /// No description provided for @p0KcalBurned.
  ///
  /// In en, this message translates to:
  /// **'{p0} kcal burned'**
  String p0KcalBurned(String p0);

  /// No description provided for @p0KcalBurnedSoFarOfAbout.
  ///
  /// In en, this message translates to:
  /// **'{p0} kcal burned so far of about {p1}'**
  String p0KcalBurnedSoFarOfAbout(String p0, String p1);

  /// No description provided for @p0Kg.
  ///
  /// In en, this message translates to:
  /// **'{p0} kg'**
  String p0Kg(String p0);

  /// No description provided for @p0KgP1OnTheMonth.
  ///
  /// In en, this message translates to:
  /// **'{p0} kg {p1} on the month'**
  String p0KgP1OnTheMonth(String p0, String p1);

  /// No description provided for @p0KgP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} kg · {p1}'**
  String p0KgP1(String p0, String p1);

  /// No description provided for @p0KilometreP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} kilometre{p1}.'**
  String p0KilometreP1(String p0, String p1);

  /// No description provided for @p0Km2.
  ///
  /// In en, this message translates to:
  /// **'{p0} km'**
  String p0Km2(String p0);

  /// No description provided for @p0KmH.
  ///
  /// In en, this message translates to:
  /// **'{p0} km/h'**
  String p0KmH(String p0);

  /// No description provided for @p0LastNightSANDLearnsYourNormal.
  ///
  /// In en, this message translates to:
  /// **'{p0} last night. TANS learns your normal over your first 7 nights.'**
  String p0LastNightSANDLearnsYourNormal(String p0);

  /// No description provided for @p0LowerAsleepThanAwakeLastNight.
  ///
  /// In en, this message translates to:
  /// **'{p0} lower asleep than awake last night{p1}.'**
  String p0LowerAsleepThanAwakeLastNight(String p0, String p1);

  /// No description provided for @p0M.
  ///
  /// In en, this message translates to:
  /// **'{p0} m'**
  String p0M(String p0);

  /// No description provided for @p0MB.
  ///
  /// In en, this message translates to:
  /// **'{p0} MB'**
  String p0MB(String p0);

  /// No description provided for @p0Min2.
  ///
  /// In en, this message translates to:
  /// **'{p0} min'**
  String p0Min2(String p0);

  /// No description provided for @p0MinAgo.
  ///
  /// In en, this message translates to:
  /// **'{p0} min ago'**
  String p0MinAgo(String p0);

  /// No description provided for @p0MinAsleep.
  ///
  /// In en, this message translates to:
  /// **'{p0} min asleep'**
  String p0MinAsleep(String p0);

  /// No description provided for @p0MinDrillingThenP1P2P3.
  ///
  /// In en, this message translates to:
  /// **'{p0} min drilling, then {p1} {p2}{p3}'**
  String p0MinDrillingThenP1P2P3(String p0, String p1, String p2, String p3);

  /// No description provided for @p0MinFromP1P2SOf.
  ///
  /// In en, this message translates to:
  /// **'{p0} min from {p1}, {p2} s of motion ({p3}{p4})'**
  String p0MinFromP1P2SOf(
    String p0,
    String p1,
    String p2,
    String p3,
    String p4,
  );

  /// No description provided for @p0MinModerateOrHarder.
  ///
  /// In en, this message translates to:
  /// **'{p0} min moderate or harder'**
  String p0MinModerateOrHarder(String p0);

  /// No description provided for @p0MinOnTheMat.
  ///
  /// In en, this message translates to:
  /// **'{p0} min on the mat'**
  String p0MinOnTheMat(String p0);

  /// No description provided for @p0MinVigorousOrHarder.
  ///
  /// In en, this message translates to:
  /// **'{p0} min vigorous or harder'**
  String p0MinVigorousOrHarder(String p0);

  /// No description provided for @p0MinRaisedHeartRate.
  ///
  /// In en, this message translates to:
  /// **'{p0} min, raised heart rate'**
  String p0MinRaisedHeartRate(String p0);

  /// No description provided for @p0MinP1SSaved.
  ///
  /// In en, this message translates to:
  /// **'{p0} min, {p1} s saved'**
  String p0MinP1SSaved(String p0, String p1);

  /// No description provided for @p0Min3.
  ///
  /// In en, this message translates to:
  /// **'{p0} Min.'**
  String p0Min3(String p0);

  /// No description provided for @p0More.
  ///
  /// In en, this message translates to:
  /// **'{p0} more'**
  String p0More(String p0);

  /// No description provided for @p0MovingAtP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} moving at {p1}'**
  String p0MovingAtP1(String p0, String p1);

  /// No description provided for @p0Ms.
  ///
  /// In en, this message translates to:
  /// **'{p0} ms'**
  String p0Ms(String p0);

  /// No description provided for @p0Nights.
  ///
  /// In en, this message translates to:
  /// **'{p0} nights'**
  String p0Nights(String p0);

  /// No description provided for @p0NightsAgo.
  ///
  /// In en, this message translates to:
  /// **'{p0} nights ago'**
  String p0NightsAgo(String p0);

  /// No description provided for @p0NightsFromBeforeSAND.
  ///
  /// In en, this message translates to:
  /// **'{p0} nights from before TANS'**
  String p0NightsFromBeforeSAND(String p0);

  /// No description provided for @p0NightsFromP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} nights from {p1}'**
  String p0NightsFromP1(String p0, String p1);

  /// No description provided for @p0OfSleep.
  ///
  /// In en, this message translates to:
  /// **'{p0} of sleep'**
  String p0OfSleep(String p0);

  /// No description provided for @p0OfSleepNeeded.
  ///
  /// In en, this message translates to:
  /// **'{p0} of sleep needed.'**
  String p0OfSleepNeeded(String p0);

  /// No description provided for @p0OfSleepP1MinMoreThan.
  ///
  /// In en, this message translates to:
  /// **'{p0} of sleep, {p1} min more than usual'**
  String p0OfSleepP1MinMoreThan(String p0, String p1);

  /// No description provided for @p0OfSleepP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} of sleep. {p1}'**
  String p0OfSleepP1(String p0, String p1);

  /// No description provided for @p0OfTheLastP1NightsMet.
  ///
  /// In en, this message translates to:
  /// **'{p0} of the last {p1} nights met your need.'**
  String p0OfTheLastP1NightsMet(String p0, String p1);

  /// No description provided for @p0OfTheP1InBetween.
  ///
  /// In en, this message translates to:
  /// **'{p0} of the {p1} in between.'**
  String p0OfTheP1InBetween(String p0, String p1);

  /// No description provided for @p0OfP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} of {p1}'**
  String p0OfP1(String p0, String p1);

  /// No description provided for @p0OfP1Answers.
  ///
  /// In en, this message translates to:
  /// **'{p0} of {p1} answers'**
  String p0OfP1Answers(String p0, String p1);

  /// No description provided for @p0OfP1LabelledSilentlyTargetUnder.
  ///
  /// In en, this message translates to:
  /// **'{p0} of {p1} labelled silently; target under 5 %'**
  String p0OfP1LabelledSilentlyTargetUnder(String p0, String p1);

  /// No description provided for @p0OfP1MorningsShouldBeAbout.
  ///
  /// In en, this message translates to:
  /// **'{p0} of {p1} mornings; should be about 50 %'**
  String p0OfP1MorningsShouldBeAbout(String p0, String p1);

  /// No description provided for @p0OfP1RoundsDoneP2.
  ///
  /// In en, this message translates to:
  /// **'{p0} of {p1} rounds done{p2}'**
  String p0OfP1RoundsDoneP2(String p0, String p1, String p2);

  /// No description provided for @p0OfP1Seconds.
  ///
  /// In en, this message translates to:
  /// **'{p0} of {p1} seconds'**
  String p0OfP1Seconds(String p0, String p1);

  /// No description provided for @p0OfP1SessionsDone.
  ///
  /// In en, this message translates to:
  /// **'{p0} of {p1} sessions done.'**
  String p0OfP1SessionsDone(String p0, String p1);

  /// No description provided for @p0OfP1SetsDone.
  ///
  /// In en, this message translates to:
  /// **'{p0} of {p1} sets done'**
  String p0OfP1SetsDone(String p0, String p1);

  /// No description provided for @p0OfP1P2.
  ///
  /// In en, this message translates to:
  /// **'{p0} of {p1}–{p2} %'**
  String p0OfP1P2(String p0, String p1, String p2);

  /// No description provided for @p0OnThisPhoneEachFinishedDay.
  ///
  /// In en, this message translates to:
  /// **'{p0} on this phone. Each finished day goes to your Mac at full detail; '**
  String p0OnThisPhoneEachFinishedDay(String p0);

  /// No description provided for @p0OnQuietP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} on · quiet {p1}'**
  String p0OnQuietP1(String p0, String p1);

  /// No description provided for @p0Overnight.
  ///
  /// In en, this message translates to:
  /// **'{p0} overnight'**
  String p0Overnight(String p0);

  /// No description provided for @p0Planned.
  ///
  /// In en, this message translates to:
  /// **'{p0} planned'**
  String p0Planned(String p0);

  /// No description provided for @p0PlannedP1ToP2.
  ///
  /// In en, this message translates to:
  /// **'{p0} planned, {p1} to {p2}.'**
  String p0PlannedP1ToP2(String p0, String p1, String p2);

  /// No description provided for @p0Points.
  ///
  /// In en, this message translates to:
  /// **'{p0} points'**
  String p0Points(String p0);

  /// No description provided for @p0PointsSinceP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} points since {p1}: '**
  String p0PointsSinceP1(String p0, String p1);

  /// No description provided for @p0Pts.
  ///
  /// In en, this message translates to:
  /// **'{p0} pts'**
  String p0Pts(String p0);

  /// No description provided for @p0PtsSoFar.
  ///
  /// In en, this message translates to:
  /// **'{p0} pts so far'**
  String p0PtsSoFar(String p0);

  /// No description provided for @p0Reps.
  ///
  /// In en, this message translates to:
  /// **'{p0} reps'**
  String p0Reps(String p0);

  /// No description provided for @p0ReserveEndedTheDayAtP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} Reserve ended the day at {p1}.'**
  String p0ReserveEndedTheDayAtP1(String p0, String p1);

  /// No description provided for @p0RestUntilYouStop.
  ///
  /// In en, this message translates to:
  /// **'{p0} rest · until you stop'**
  String p0RestUntilYouStop(String p0);

  /// No description provided for @p0RestP1MinOfRounds.
  ///
  /// In en, this message translates to:
  /// **'{p0} rest · {p1} min of rounds'**
  String p0RestP1MinOfRounds(String p0, String p1);

  /// No description provided for @p0RolledP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} rolled{p1}'**
  String p0RolledP1(String p0, String p1);

  /// No description provided for @p0Rounds.
  ///
  /// In en, this message translates to:
  /// **'{p0} rounds'**
  String p0Rounds(String p0);

  /// No description provided for @p0RoundsOfP1P2RestP3.
  ///
  /// In en, this message translates to:
  /// **'{p0} rounds of {p1}, {p2} rest, {p3} minutes'**
  String p0RoundsOfP1P2RestP3(String p0, String p1, String p2, String p3);

  /// No description provided for @p0RoundsP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} rounds{p1}'**
  String p0RoundsP1(String p0, String p1);

  /// No description provided for @p0S.
  ///
  /// In en, this message translates to:
  /// **'{p0} s'**
  String p0S(String p0);

  /// No description provided for @p0SD.
  ///
  /// In en, this message translates to:
  /// **'{p0} SD'**
  String p0SD(String p0);

  /// No description provided for @p0Seconds.
  ///
  /// In en, this message translates to:
  /// **'{p0} seconds'**
  String p0Seconds(String p0);

  /// No description provided for @p0SessionsEverythingStaysEditableAfterAdding.
  ///
  /// In en, this message translates to:
  /// **'{p0} sessions. Everything stays editable after adding.'**
  String p0SessionsEverythingStaysEditableAfterAdding(String p0);

  /// No description provided for @p0SessionsP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} sessions{p1}'**
  String p0SessionsP1(String p0, String p1);

  /// No description provided for @p0SinceWaking.
  ///
  /// In en, this message translates to:
  /// **'{p0} since waking'**
  String p0SinceWaking(String p0);

  /// No description provided for @p0SinceP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} since {p1}'**
  String p0SinceP1(String p0, String p1);

  /// No description provided for @p0SoFar.
  ///
  /// In en, this message translates to:
  /// **'{p0} so far'**
  String p0SoFar(String p0);

  /// No description provided for @p0SpeedSamplesP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} speed samples ({p1})'**
  String p0SpeedSamplesP1(String p0, String p1);

  /// No description provided for @p0Started.
  ///
  /// In en, this message translates to:
  /// **'{p0} started.'**
  String p0Started(String p0);

  /// No description provided for @p0StdP1Min.
  ///
  /// In en, this message translates to:
  /// **'{p0} Std. {p1} Min.'**
  String p0StdP1Min(String p0, String p1);

  /// No description provided for @p0Steps.
  ///
  /// In en, this message translates to:
  /// **'{p0} steps'**
  String p0Steps(String p0);

  /// No description provided for @p0StressedAgainstYourOwnRangeCaffeine.
  ///
  /// In en, this message translates to:
  /// **'{p0} stressed, against your own range. Caffeine, heat, digestion and '**
  String p0StressedAgainstYourOwnRangeCaffeine(String p0);

  /// No description provided for @p0ThePlanSNextStepIs.
  ///
  /// In en, this message translates to:
  /// **'{p0} The plan\'s next step is {p1}.'**
  String p0ThePlanSNextStepIs(String p0, String p1);

  /// No description provided for @p0ThingsToCheck.
  ///
  /// In en, this message translates to:
  /// **'{p0} things to check'**
  String p0ThingsToCheck(String p0);

  /// No description provided for @p0ThisWeek.
  ///
  /// In en, this message translates to:
  /// **'{p0} this week'**
  String p0ThisWeek(String p0);

  /// No description provided for @p0To.
  ///
  /// In en, this message translates to:
  /// **'{p0} to '**
  String p0To(String p0);

  /// No description provided for @p0ToRepayThisWeek.
  ///
  /// In en, this message translates to:
  /// **'{p0} to repay this week'**
  String p0ToRepayThisWeek(String p0);

  /// No description provided for @p0ToP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} to {p1}'**
  String p0ToP1(String p0, String p1);

  /// No description provided for @p0ToP1P2MinAverageP3.
  ///
  /// In en, this message translates to:
  /// **'{p0} to {p1}, {p2} min, average {p3} bpm, peak {p4} bpm, '**
  String p0ToP1P2MinAverageP3(
    String p0,
    String p1,
    String p2,
    String p3,
    String p4,
  );

  /// No description provided for @p0ToP1P2.
  ///
  /// In en, this message translates to:
  /// **'{p0} to {p1}{p2}.'**
  String p0ToP1P2(String p0, String p1, String p2);

  /// No description provided for @p0Today.
  ///
  /// In en, this message translates to:
  /// **'{p0} today'**
  String p0Today(String p0);

  /// No description provided for @p0TrainingP1Other.
  ///
  /// In en, this message translates to:
  /// **'{p0} training, {p1} other'**
  String p0TrainingP1Other(String p0, String p1);

  /// No description provided for @p0UnderLastTime.
  ///
  /// In en, this message translates to:
  /// **'{p0} under last time'**
  String p0UnderLastTime(String p0);

  /// No description provided for @p0UsedMostOfTodaySRoom.
  ///
  /// In en, this message translates to:
  /// **'{p0} used most of today\'s room. Tonight\'s session would take you about {p1} past it.'**
  String p0UsedMostOfTodaySRoom(String p0, String p1);

  /// No description provided for @p0V.
  ///
  /// In en, this message translates to:
  /// **'{p0} V'**
  String p0V(String p0);

  /// No description provided for @p0VisitsP1HInAll.
  ///
  /// In en, this message translates to:
  /// **'{p0} visits, {p1} h in all'**
  String p0VisitsP1HInAll(String p0, String p1);

  /// No description provided for @p0WakeUps.
  ///
  /// In en, this message translates to:
  /// **'{p0} wake-ups'**
  String p0WakeUps(String p0);

  /// No description provided for @p0Weeks.
  ///
  /// In en, this message translates to:
  /// **'{p0} weeks'**
  String p0Weeks(String p0);

  /// No description provided for @p0WithP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} with {p1}'**
  String p0WithP1(String p0, String p1);

  /// No description provided for @p0Wk.
  ///
  /// In en, this message translates to:
  /// **'{p0} wk'**
  String p0Wk(String p0);

  /// No description provided for @p0WorkFellByAThirdIn.
  ///
  /// In en, this message translates to:
  /// **'{p0} work fell by a third in the weeks {p1} stalled.'**
  String p0WorkFellByAThirdIn(String p0, String p1);

  /// No description provided for @p0WorkingSets.
  ///
  /// In en, this message translates to:
  /// **'{p0} working sets'**
  String p0WorkingSets(String p0);

  /// No description provided for @p0Yesterday.
  ///
  /// In en, this message translates to:
  /// **'{p0} yesterday'**
  String p0Yesterday(String p0);

  /// No description provided for @p0YourNormalP1OfP2Nights.
  ///
  /// In en, this message translates to:
  /// **'{p0} your normal, {p1} of {p2} nights'**
  String p0YourNormalP1OfP2Nights(String p0, String p1, String p2);

  /// No description provided for @p0YourNormalP1Of7Nights.
  ///
  /// In en, this message translates to:
  /// **'{p0} your normal: {p1} of 7 nights.'**
  String p0YourNormalP1Of7Nights(String p0, String p1);

  /// No description provided for @p0P14.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1}'**
  String p0P14(String p0, String p1);

  /// No description provided for @p0P15.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1}\n'**
  String p0P15(String p0, String p1);

  /// No description provided for @p0P1P22.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1}  {p2}'**
  String p0P1P22(String p0, String p1, String p2);

  /// No description provided for @p0P16.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1} %'**
  String p0P16(String p0, String p1);

  /// No description provided for @p0P1AndP2P3InThe.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1} and {p2} {p3} in the last {p4}.'**
  String p0P1AndP2P3InThe(
    String p0,
    String p1,
    String p2,
    String p3,
    String p4,
  );

  /// No description provided for @p0P1AtFullDetailKeptUp.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1} at full detail; kept up to 14 days'**
  String p0P1AtFullDetailKeptUp(String p0, String p1);

  /// No description provided for @p0P1InP2Weeks.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1} in {p2} weeks'**
  String p0P1InP2Weeks(String p0, String p1, String p2);

  /// No description provided for @p0P1InP2.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1} in {p2}.'**
  String p0P1InP2(String p0, String p1, String p2);

  /// No description provided for @p0P1KgP2.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1} kg × {p2}'**
  String p0P1KgP2(String p0, String p1, String p2);

  /// No description provided for @p0P1NeverReachedYourMac.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1} never reached your Mac.'**
  String p0P1NeverReachedYourMac(String p0, String p1);

  /// No description provided for @p0P1NotMeasured.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1} not measured'**
  String p0P1NotMeasured(String p0, String p1);

  /// No description provided for @p0P1PartlyMeasured.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1} partly measured'**
  String p0P1PartlyMeasured(String p0, String p1);

  /// No description provided for @p0P1SP2SameHeart.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1} s {p2}, same heart'**
  String p0P1SP2SameHeart(String p0, String p1, String p2);

  /// No description provided for @p0P1StillClimbing.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1} still climbing.'**
  String p0P1StillClimbing(String p0, String p1);

  /// No description provided for @p0P1Usual.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1} usual'**
  String p0P1Usual(String p0, String p1);

  /// No description provided for @p0P1P23.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1} {p2}'**
  String p0P1P23(String p0, String p1, String p2);

  /// No description provided for @p0P1P2InARow.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1} {p2} in a row.'**
  String p0P1P2InARow(String p0, String p1, String p2);

  /// No description provided for @p0P1P2Usual.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1} {p2} usual'**
  String p0P1P2Usual(String p0, String p1, String p2);

  /// No description provided for @p0P1P2P3P4P5.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1} {p2} {p3} {p4} {p5}'**
  String p0P1P2P3P4P5(
    String p0,
    String p1,
    String p2,
    String p3,
    String p4,
    String p5,
  );

  /// No description provided for @p0P1P2P3.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1} {p2}, {p3}'**
  String p0P1P2P3(String p0, String p1, String p2, String p3);

  /// No description provided for @p0P1P2P3P4.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1} {p2}, {p3}:{p4}'**
  String p0P1P2P3P4(String p0, String p1, String p2, String p3, String p4);

  /// No description provided for @p0P1P2Pts.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1}, {p2} pts.'**
  String p0P1P2Pts(String p0, String p1, String p2);

  /// No description provided for @p0P1P24.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1}/{p2}'**
  String p0P1P24(String p0, String p1, String p2);

  /// No description provided for @p0P1P2P32.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1}/{p2}  {p3}'**
  String p0P1P2P32(String p0, String p1, String p2, String p3);

  /// No description provided for @p0P1P2P33.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1}/{p2}{p3}'**
  String p0P1P2P33(String p0, String p1, String p2, String p3);

  /// No description provided for @p0P1P25.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1}{p2}'**
  String p0P1P25(String p0, String p1, String p2);

  /// No description provided for @p0P1P2P3MinP4.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1}–{p2} · {p3} min · {p4}'**
  String p0P1P2P3MinP4(String p0, String p1, String p2, String p3, String p4);

  /// No description provided for @p0P1P26.
  ///
  /// In en, this message translates to:
  /// **'{p0} · +{p1} {p2}'**
  String p0P1P26(String p0, String p1, String p2);

  /// No description provided for @p0BeatP1.
  ///
  /// In en, this message translates to:
  /// **'{p0} · beat {p1}'**
  String p0BeatP1(String p0, String p1);

  /// No description provided for @p0Moved.
  ///
  /// In en, this message translates to:
  /// **'{p0} · moved'**
  String p0Moved(String p0);

  /// No description provided for @p0TargetFollowsWhatYouBurn.
  ///
  /// In en, this message translates to:
  /// **'{p0} · target follows what you burn'**
  String p0TargetFollowsWhatYouBurn(String p0);

  /// No description provided for @p0WhatThatDayBurned.
  ///
  /// In en, this message translates to:
  /// **'{p0} · what that day burned'**
  String p0WhatThatDayBurned(String p0);

  /// No description provided for @p0P17.
  ///
  /// In en, this message translates to:
  /// **'{p0} · {p1}'**
  String p0P17(String p0, String p1);

  /// No description provided for @p0P1CmP2Kg.
  ///
  /// In en, this message translates to:
  /// **'{p0} · {p1} cm · {p2} kg'**
  String p0P1CmP2Kg(String p0, String p1, String p2);

  /// No description provided for @p0P1Pts.
  ///
  /// In en, this message translates to:
  /// **'{p0} · {p1} pts'**
  String p0P1Pts(String p0, String p1);

  /// No description provided for @p0P1P2Plates.
  ///
  /// In en, this message translates to:
  /// **'{p0} · {p1} {p2} plates'**
  String p0P1P2Plates(String p0, String p1, String p2);

  /// No description provided for @p0P1P2Steps.
  ///
  /// In en, this message translates to:
  /// **'{p0} · {p1} {p2} steps'**
  String p0P1P2Steps(String p0, String p1, String p2);

  /// No description provided for @p0P18.
  ///
  /// In en, this message translates to:
  /// **'{p0} · {p1} ×'**
  String p0P18(String p0, String p1);

  /// No description provided for @p05.
  ///
  /// In en, this message translates to:
  /// **'{p0} ×'**
  String p05(String p0);

  /// No description provided for @p0P19.
  ///
  /// In en, this message translates to:
  /// **'{p0} × {p1}'**
  String p0P19(String p0, String p1);

  /// No description provided for @p0P1MP2.
  ///
  /// In en, this message translates to:
  /// **'{p0} × {p1} m{p2}'**
  String p0P1MP2(String p0, String p1, String p2);

  /// No description provided for @p0P1TopP2P3P4P5.
  ///
  /// In en, this message translates to:
  /// **'{p0} × {p1} top · {p2} {p3}, {p4} {p5}'**
  String p0P1TopP2P3P4P5(
    String p0,
    String p1,
    String p2,
    String p3,
    String p4,
    String p5,
  );

  /// No description provided for @p0P1P27.
  ///
  /// In en, this message translates to:
  /// **'{p0} × {p1} · {p2}'**
  String p0P1P27(String p0, String p1, String p2);

  /// No description provided for @p0P110.
  ///
  /// In en, this message translates to:
  /// **'{p0} ×{p1}'**
  String p0P110(String p0, String p1);

  /// No description provided for @p0P111.
  ///
  /// In en, this message translates to:
  /// **'{p0} – {p1}'**
  String p0P111(String p0, String p1);

  /// No description provided for @p0P1P28.
  ///
  /// In en, this message translates to:
  /// **'{p0} – {p1} · {p2}'**
  String p0P1P28(String p0, String p1, String p2);

  /// No description provided for @p0P1P2P34.
  ///
  /// In en, this message translates to:
  /// **'{p0} – {p1} · {p2} {p3}'**
  String p0P1P2P34(String p0, String p1, String p2, String p3);

  /// No description provided for @p0P112.
  ///
  /// In en, this message translates to:
  /// **'{p0} → {p1}'**
  String p0P112(String p0, String p1);

  /// No description provided for @p0P1Ms.
  ///
  /// In en, this message translates to:
  /// **'{p0} → {p1} ms'**
  String p0P1Ms(String p0, String p1);

  /// No description provided for @p0P1InBedP2P3.
  ///
  /// In en, this message translates to:
  /// **'{p0} → {p1} · in bed {p2} – {p3}'**
  String p0P1InBedP2P3(String p0, String p1, String p2, String p3);

  /// No description provided for @p0EffortP1.
  ///
  /// In en, this message translates to:
  /// **'{p0}, effort {p1}'**
  String p0EffortP1(String p0, String p1);

  /// No description provided for @p0Hard.
  ///
  /// In en, this message translates to:
  /// **'{p0}, hard'**
  String p0Hard(String p0);

  /// No description provided for @p0HasPicks.
  ///
  /// In en, this message translates to:
  /// **'{p0}, has picks'**
  String p0HasPicks(String p0);

  /// No description provided for @p0NotEnoughData.
  ///
  /// In en, this message translates to:
  /// **'{p0}, not enough data'**
  String p0NotEnoughData(String p0);

  /// No description provided for @p0PlusP1P2P3InAll.
  ///
  /// In en, this message translates to:
  /// **'{p0}, plus {p1}{p2}: {p3} in all.'**
  String p0PlusP1P2P3InAll(String p0, String p1, String p2, String p3);

  /// No description provided for @p0ReserveP1P2.
  ///
  /// In en, this message translates to:
  /// **'{p0}, Reserve {p1}{p2}'**
  String p0ReserveP1P2(String p0, String p1, String p2);

  /// No description provided for @p0ShowTheWeek.
  ///
  /// In en, this message translates to:
  /// **'{p0}, show the week'**
  String p0ShowTheWeek(String p0);

  /// No description provided for @p0VeryHard.
  ///
  /// In en, this message translates to:
  /// **'{p0}, very hard'**
  String p0VeryHard(String p0);

  /// No description provided for @p0WakingBy.
  ///
  /// In en, this message translates to:
  /// **'{p0}, waking by '**
  String p0WakingBy(String p0);

  /// No description provided for @p0P113.
  ///
  /// In en, this message translates to:
  /// **'{p0}, {p1}'**
  String p0P113(String p0, String p1);

  /// No description provided for @p0P114.
  ///
  /// In en, this message translates to:
  /// **'{p0}, {p1} %'**
  String p0P114(String p0, String p1);

  /// No description provided for @p0P1AndP2More.
  ///
  /// In en, this message translates to:
  /// **'{p0}, {p1} and {p2} more'**
  String p0P1AndP2More(String p0, String p1, String p2);

  /// No description provided for @p0P1AwakeLessBrokenThanUsual.
  ///
  /// In en, this message translates to:
  /// **'{p0}, {p1} awake: less broken than usual ({p2}).'**
  String p0P1AwakeLessBrokenThanUsual(String p0, String p1, String p2);

  /// No description provided for @p0P1AwakeMoreBrokenThanUsual.
  ///
  /// In en, this message translates to:
  /// **'{p0}, {p1} awake: more broken than usual ({p2}).'**
  String p0P1AwakeMoreBrokenThanUsual(String p0, String p1, String p2);

  /// No description provided for @p0P1Min.
  ///
  /// In en, this message translates to:
  /// **'{p0}, {p1} min'**
  String p0P1Min(String p0, String p1);

  /// No description provided for @p0P1ToP2P3.
  ///
  /// In en, this message translates to:
  /// **'{p0}, {p1} to {p2}.{p3}'**
  String p0P1ToP2P3(String p0, String p1, String p2, String p3);

  /// No description provided for @p0P1ToP2P32.
  ///
  /// In en, this message translates to:
  /// **'{p0}, {p1} to {p2}{p3}'**
  String p0P1ToP2P32(String p0, String p1, String p2, String p3);

  /// No description provided for @p0P1P29.
  ///
  /// In en, this message translates to:
  /// **'{p0}, {p1} {p2}'**
  String p0P1P29(String p0, String p1, String p2);

  /// No description provided for @p0P115.
  ///
  /// In en, this message translates to:
  /// **'{p0}, {p1}.'**
  String p0P115(String p0, String p1);

  /// No description provided for @p0P1P210.
  ///
  /// In en, this message translates to:
  /// **'{p0}, {p1}{p2}'**
  String p0P1P210(String p0, String p1, String p2);

  /// No description provided for @p0P1P2P35.
  ///
  /// In en, this message translates to:
  /// **'{p0}, {p1}{p2}{p3}'**
  String p0P1P2P35(String p0, String p1, String p2, String p3);

  /// No description provided for @p0P1P211.
  ///
  /// In en, this message translates to:
  /// **'{p0}, {p1}–{p2}'**
  String p0P1P211(String p0, String p1, String p2);

  /// No description provided for @p0TapToConfirm.
  ///
  /// In en, this message translates to:
  /// **'{p0}. Tap to confirm.'**
  String p0TapToConfirm(String p0);

  /// No description provided for @p0EveryNight.
  ///
  /// In en, this message translates to:
  /// **'{p0}: every night'**
  String p0EveryNight(String p0);

  /// No description provided for @p0P116.
  ///
  /// In en, this message translates to:
  /// **'{p0}: {p1}.'**
  String p0P116(String p0, String p1);

  /// No description provided for @p0P1P212.
  ///
  /// In en, this message translates to:
  /// **'{p0}: {p1}{p2}'**
  String p0P1P212(String p0, String p1, String p2);

  /// No description provided for @p0P1KmAtP2Bpm.
  ///
  /// In en, this message translates to:
  /// **'{p0}:{p1} /km at {p2} bpm'**
  String p0P1KmAtP2Bpm(String p0, String p1, String p2);

  /// No description provided for @p06.
  ///
  /// In en, this message translates to:
  /// **'{p0}?'**
  String p06(String p0);

  /// No description provided for @p0TheSessionCostP1.
  ///
  /// In en, this message translates to:
  /// **'{p0}The session cost {p1}'**
  String p0TheSessionCostP1(String p0, String p1);

  /// No description provided for @p0P1Pts2.
  ///
  /// In en, this message translates to:
  /// **'{p0}{p1} pts'**
  String p0P1Pts2(String p0, String p1);

  /// No description provided for @p0P1PtsSoFar.
  ///
  /// In en, this message translates to:
  /// **'{p0}{p1} pts so far'**
  String p0P1PtsSoFar(String p0, String p1);

  /// No description provided for @p0P1SD.
  ///
  /// In en, this message translates to:
  /// **'{p0}{p1} SD'**
  String p0P1SD(String p0, String p1);

  /// No description provided for @p0P1SetWeekByWeek.
  ///
  /// In en, this message translates to:
  /// **'{p0}{p1}, set week by week'**
  String p0P1SetWeekByWeek(String p0, String p1);

  /// No description provided for @p0P1WkP2.
  ///
  /// In en, this message translates to:
  /// **'{p0}{p1}/wk ± {p2}'**
  String p0P1WkP2(String p0, String p1, String p2);

  /// No description provided for @p0P1AboutP2OfRoom.
  ///
  /// In en, this message translates to:
  /// **'{p0}{p1}: about {p2} of room.'**
  String p0P1AboutP2OfRoom(String p0, String p1, String p2);

  /// No description provided for @p0P1P213.
  ///
  /// In en, this message translates to:
  /// **'{p0}–{p1}  {p2}'**
  String p0P1P213(String p0, String p1, String p2);

  /// No description provided for @p0P1AddWhatYouDid.
  ///
  /// In en, this message translates to:
  /// **'{p0}–{p1}. Add what you did.'**
  String p0P1AddWhatYouDid(String p0, String p1);

  /// No description provided for @p07.
  ///
  /// In en, this message translates to:
  /// **'{p0}…'**
  String p07(String p0);

  /// No description provided for @openstreetmapContributors.
  ///
  /// In en, this message translates to:
  /// **'© OpenStreetMap contributors'**
  String get openstreetmapContributors;

  /// No description provided for @p08.
  ///
  /// In en, this message translates to:
  /// **'± {p0}'**
  String p08(String p0);

  /// No description provided for @p0Min4.
  ///
  /// In en, this message translates to:
  /// **'± {p0} min'**
  String p0Min4(String p0);

  /// No description provided for @p09.
  ///
  /// In en, this message translates to:
  /// **'× {p0}'**
  String p09(String p0);

  /// No description provided for @msg2.
  ///
  /// In en, this message translates to:
  /// **'…'**
  String get msg2;

  /// No description provided for @aboveUsual.
  ///
  /// In en, this message translates to:
  /// **'↑ Above usual'**
  String get aboveUsual;

  /// No description provided for @aboveYourUsualP0.
  ///
  /// In en, this message translates to:
  /// **'↑ Above your usual {p0}'**
  String aboveYourUsualP0(String p0);

  /// No description provided for @fromP0InP1.
  ///
  /// In en, this message translates to:
  /// **'↑ from {p0} in {p1}'**
  String fromP0InP1(String p0, String p1);

  /// No description provided for @p0HOnTheP1Before.
  ///
  /// In en, this message translates to:
  /// **'↑ {p0} h on the {p1} before'**
  String p0HOnTheP1Before(String p0, String p1);

  /// No description provided for @p0MoreThanTheP1WeeksBefore.
  ///
  /// In en, this message translates to:
  /// **'↑ {p0} more than the {p1} weeks before'**
  String p0MoreThanTheP1WeeksBefore(String p0, String p1);

  /// No description provided for @p0RecoveringFaster.
  ///
  /// In en, this message translates to:
  /// **'↑ {p0}, recovering faster'**
  String p0RecoveringFaster(String p0);

  /// No description provided for @belowUsual.
  ///
  /// In en, this message translates to:
  /// **'↓ Below usual'**
  String get belowUsual;

  /// No description provided for @belowYourUsualP0.
  ///
  /// In en, this message translates to:
  /// **'↓ Below your usual {p0}'**
  String belowYourUsualP0(String p0);

  /// No description provided for @p0Fitter.
  ///
  /// In en, this message translates to:
  /// **'↓ {p0}, fitter'**
  String p0Fitter(String p0);

  /// No description provided for @p0P1BeatP2.
  ///
  /// In en, this message translates to:
  /// **'↓ {p0}{p1} · beat {p2}'**
  String p0P1BeatP2(String p0, String p1, String p2);

  /// No description provided for @p010.
  ///
  /// In en, this message translates to:
  /// **'− {p0}'**
  String p010(String p0);

  /// No description provided for @logged.
  ///
  /// In en, this message translates to:
  /// **'✓ logged'**
  String get logged;

  /// No description provided for @onTarget.
  ///
  /// In en, this message translates to:
  /// **'✓ On target'**
  String get onTarget;

  /// No description provided for @estShort.
  ///
  /// In en, this message translates to:
  /// **'est.'**
  String get estShort;

  /// No description provided for @labelEst.
  ///
  /// In en, this message translates to:
  /// **'{label} · est.'**
  String labelEst(String label);

  /// No description provided for @liveHeartRateStrapLink.
  ///
  /// In en, this message translates to:
  /// **'LIVE HEART RATE · STRAP LINK'**
  String get liveHeartRateStrapLink;

  /// No description provided for @traceIsAStylisedBeat.
  ///
  /// In en, this message translates to:
  /// **'The trace is a stylised beat, timed to your pulse. It is not an ECG.'**
  String get traceIsAStylisedBeat;

  /// No description provided for @aboutThisTrace.
  ///
  /// In en, this message translates to:
  /// **'About this trace'**
  String get aboutThisTrace;

  /// No description provided for @strapMotionMoving.
  ///
  /// In en, this message translates to:
  /// **'Strap motion: Moving'**
  String get strapMotionMoving;

  /// No description provided for @strapMotionStill.
  ///
  /// In en, this message translates to:
  /// **'Strap motion: Still'**
  String get strapMotionStill;

  /// No description provided for @pulsePattern.
  ///
  /// In en, this message translates to:
  /// **'Pulse pattern: {pattern}'**
  String pulsePattern(String pattern);

  /// No description provided for @pulseUsualEst.
  ///
  /// In en, this message translates to:
  /// **'usual (est.)'**
  String get pulseUsualEst;

  /// No description provided for @pulseLowerEst.
  ///
  /// In en, this message translates to:
  /// **'lower than usual (est.)'**
  String get pulseLowerEst;

  /// No description provided for @pulseHigherEst.
  ///
  /// In en, this message translates to:
  /// **'higher than usual (est.)'**
  String get pulseHigherEst;

  /// No description provided for @sandVersionRow.
  ///
  /// In en, this message translates to:
  /// **'TANS {version} (build {build}){sha} · open source'**
  String sandVersionRow(String version, String build, String sha);

  /// No description provided for @sandVersionAbout.
  ///
  /// In en, this message translates to:
  /// **'TANS {version} (build {build})'**
  String sandVersionAbout(String version, String build);

  /// No description provided for @sandOpenSource.
  ///
  /// In en, this message translates to:
  /// **'TANS · open source'**
  String get sandOpenSource;

  /// No description provided for @bloodOxygen.
  ///
  /// In en, this message translates to:
  /// **'Blood oxygen'**
  String get bloodOxygen;

  /// No description provided for @estimateNotMedical.
  ///
  /// In en, this message translates to:
  /// **'Estimate, not medical'**
  String get estimateNotMedical;

  /// No description provided for @relativeIndexLastNight.
  ///
  /// In en, this message translates to:
  /// **'Relative index, last night'**
  String get relativeIndexLastNight;

  /// No description provided for @strapSpo2LastNight.
  ///
  /// In en, this message translates to:
  /// **'Strap SpO₂, last night'**
  String get strapSpo2LastNight;

  /// No description provided for @noStrapSpo2Windows.
  ///
  /// In en, this message translates to:
  /// **'No valid strap SpO₂ windows last night'**
  String get noStrapSpo2Windows;

  /// No description provided for @strapSpo2Windows.
  ///
  /// In en, this message translates to:
  /// **'{n} valid windows · low {min} %'**
  String strapSpo2Windows(int n, String min);

  /// No description provided for @strapSpo2WindowsShort.
  ///
  /// In en, this message translates to:
  /// **'{n} strap windows'**
  String strapSpo2WindowsShort(int n);

  /// No description provided for @strapVsWhoopSpo2.
  ///
  /// In en, this message translates to:
  /// **'Strap minus WHOOP export: {delta} points.'**
  String strapVsWhoopSpo2(String delta);

  /// No description provided for @spo2MethodStrap.
  ///
  /// In en, this message translates to:
  /// **'WHOOP 5.0 layout 18 stores a byte at inner[74]. Values 70–100 are treated as SpO₂ percent from the strap; other values are status codes. TANS groups valid seconds into measurement windows, takes each window’s median when it has at least 5 valid seconds, and reports the mean of those medians inside the sleep window, with the lowest window and the window count. This encoding is not yet verified on firmware 50.38.1.0.'**
  String get spo2MethodStrap;

  /// No description provided for @spo2NightLine.
  ///
  /// In en, this message translates to:
  /// **'Low {low}  ·  {dips} dips/h{delta}'**
  String spo2NightLine(String low, String dips, String delta);

  /// No description provided for @spo2VsNormal.
  ///
  /// In en, this message translates to:
  /// **'  ·  {delta} vs your normal'**
  String spo2VsNormal(String delta);

  /// No description provided for @fromWhoopExportLastNight.
  ///
  /// In en, this message translates to:
  /// **'From your WHOOP export, last night'**
  String get fromWhoopExportLastNight;

  /// No description provided for @noOvernightOxygenYet.
  ///
  /// In en, this message translates to:
  /// **'No overnight oxygen yet'**
  String get noOvernightOxygenYet;

  /// No description provided for @noOvernightOxygenDetail.
  ///
  /// In en, this message translates to:
  /// **'No overnight oxygen yet. TANS needs a night of WHOOP 5.0 red and infrared optical windows, or a WHOOP export with Blood oxygen %.'**
  String get noOvernightOxygenDetail;

  /// No description provided for @last30Nights.
  ///
  /// In en, this message translates to:
  /// **'Last 30 nights'**
  String get last30Nights;

  /// No description provided for @trendAppearsSecondNight.
  ///
  /// In en, this message translates to:
  /// **'The trend appears with the second night.'**
  String get trendAppearsSecondNight;

  /// No description provided for @whoopExportReference.
  ///
  /// In en, this message translates to:
  /// **'WHOOP export for this night: {pct} %. That is WHOOP\'s own figure, used as a reference.'**
  String whoopExportReference(String pct);

  /// No description provided for @howThisIsWorkedOut.
  ///
  /// In en, this message translates to:
  /// **'How this is worked out'**
  String get howThisIsWorkedOut;

  /// No description provided for @spo2MethodRatio.
  ///
  /// In en, this message translates to:
  /// **'Pulse oximetry compares how much red and infrared light the blood absorbs. TANS reads those two channels from the WHOOP 5.0 optical windows and forms a relative ratio. A higher index tracks lower oxygenation. There is no calibration against blood samples, so the number is never shown as a percentage.'**
  String get spo2MethodRatio;

  /// No description provided for @spo2MethodNight.
  ///
  /// In en, this message translates to:
  /// **'Each night TANS reports the mean index, the night\'s high (the low-oxygen end), a desaturation index of dips at least 3 % above a 120-second baseline, and the change from your own earlier nights. WHOOP 4.0 only stores one red and one infrared count per second, and those two bytes drift together, so WHOOP 4.0 has no estimate.'**
  String get spo2MethodNight;

  /// No description provided for @spo2MethodByte.
  ///
  /// In en, this message translates to:
  /// **'Imported WHOOP Blood oxygen % values are history and a reference, not a TANS measurement. Estimate, not medical.'**
  String get spo2MethodByte;

  /// No description provided for @indexUnit.
  ///
  /// In en, this message translates to:
  /// **'index'**
  String get indexUnit;

  /// No description provided for @whoopExportEstimate.
  ///
  /// In en, this message translates to:
  /// **'WHOOP export · Estimate, not medical'**
  String get whoopExportEstimate;

  /// No description provided for @plusFood.
  ///
  /// In en, this message translates to:
  /// **'+ Food'**
  String get plusFood;

  /// No description provided for @eatenToday.
  ///
  /// In en, this message translates to:
  /// **'Eaten today'**
  String get eatenToday;

  /// No description provided for @eatenThatDay.
  ///
  /// In en, this message translates to:
  /// **'Eaten that day'**
  String get eatenThatDay;

  /// No description provided for @editFood.
  ///
  /// In en, this message translates to:
  /// **'Edit food'**
  String get editFood;

  /// No description provided for @food.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get food;

  /// No description provided for @scanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get scanBarcode;

  /// No description provided for @lookingUpBarcode.
  ///
  /// In en, this message translates to:
  /// **'Looking up the barcode…'**
  String get lookingUpBarcode;

  /// No description provided for @barcodeNotFound.
  ///
  /// In en, this message translates to:
  /// **'That barcode is not in Open Food Facts. Type the numbers from the pack.'**
  String get barcodeNotFound;

  /// No description provided for @barcodeOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Type the numbers from the pack.'**
  String get barcodeOffline;

  /// No description provided for @offAttribution.
  ///
  /// In en, this message translates to:
  /// **'Contains information from Open Food Facts, available under the Open Database License.'**
  String get offAttribution;

  /// No description provided for @grams.
  ///
  /// In en, this message translates to:
  /// **'grams'**
  String get grams;

  /// No description provided for @proteinG.
  ///
  /// In en, this message translates to:
  /// **'Protein g'**
  String get proteinG;

  /// No description provided for @carbsG.
  ///
  /// In en, this message translates to:
  /// **'Carbs g'**
  String get carbsG;

  /// No description provided for @fatG.
  ///
  /// In en, this message translates to:
  /// **'Fat g'**
  String get fatG;

  /// No description provided for @mealTime.
  ///
  /// In en, this message translates to:
  /// **'Meal time'**
  String get mealTime;

  /// No description provided for @favourites.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get favourites;

  /// No description provided for @scanTheBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan the barcode'**
  String get scanTheBarcode;

  /// No description provided for @scanNeedsCamera.
  ///
  /// In en, this message translates to:
  /// **'Scanning needs the camera. You can type the numbers instead.'**
  String get scanNeedsCamera;

  /// No description provided for @cameraDidNotStart.
  ///
  /// In en, this message translates to:
  /// **'The camera did not start. Type the numbers instead.'**
  String get cameraDidNotStart;

  /// No description provided for @holdBarcodeInFrame.
  ///
  /// In en, this message translates to:
  /// **'Hold the barcode inside the frame.'**
  String get holdBarcodeInFrame;

  /// No description provided for @eatenOfTarget.
  ///
  /// In en, this message translates to:
  /// **'{eaten} of {target} kcal'**
  String eatenOfTarget(String eaten, String target);

  /// No description provided for @kcalAmount.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal'**
  String kcalAmount(String kcal);

  /// No description provided for @proteinOf.
  ///
  /// In en, this message translates to:
  /// **'Protein {n}{of} g'**
  String proteinOf(String n, String of);

  /// No description provided for @carbsOf.
  ///
  /// In en, this message translates to:
  /// **'Carbs {n}{of} g'**
  String carbsOf(String n, String of);

  /// No description provided for @fatOf.
  ///
  /// In en, this message translates to:
  /// **'Fat {n}{of} g'**
  String fatOf(String n, String of);

  /// No description provided for @ofAmount.
  ///
  /// In en, this message translates to:
  /// **' of {n}'**
  String ofAmount(String n);

  /// No description provided for @eatingOnDay.
  ///
  /// In en, this message translates to:
  /// **'Eating on {day}'**
  String eatingOnDay(String day);

  /// No description provided for @whatThatDayBurned.
  ///
  /// In en, this message translates to:
  /// **'{date} · what that day burned'**
  String whatThatDayBurned(String date);

  /// No description provided for @targetFollowsBurn.
  ///
  /// In en, this message translates to:
  /// **'{date} · target follows what you burn'**
  String targetFollowsBurn(String date);

  /// No description provided for @noEnergyStored.
  ///
  /// In en, this message translates to:
  /// **'No energy was stored for this day.'**
  String get noEnergyStored;

  /// No description provided for @eatAbout.
  ///
  /// In en, this message translates to:
  /// **'Eat about {kcal} {when}. Protein first: {protein} g.'**
  String eatAbout(String kcal, String when, String protein);

  /// No description provided for @todayWord.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get todayWord;

  /// No description provided for @thatDayWord.
  ///
  /// In en, this message translates to:
  /// **'that day'**
  String get thatDayWord;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @sameAsIPhone.
  ///
  /// In en, this message translates to:
  /// **'Same as iPhone'**
  String get sameAsIPhone;

  /// No description provided for @deutsch.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get deutsch;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @scores.
  ///
  /// In en, this message translates to:
  /// **'Scores'**
  String get scores;

  /// No description provided for @closerToWhoop.
  ///
  /// In en, this message translates to:
  /// **'Score closer to WHOOP'**
  String get closerToWhoop;

  /// No description provided for @closerToWhoopNote.
  ///
  /// In en, this message translates to:
  /// **'Uses WHOOP-like formulas so the numbers sit nearer your WHOOP history. Off by default. Imported WHOOP days keep WHOOP\'s own scores.'**
  String get closerToWhoopNote;

  /// No description provided for @on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get on;

  /// No description provided for @working.
  ///
  /// In en, this message translates to:
  /// **'Working…'**
  String get working;

  /// No description provided for @whoopCompareTitle.
  ///
  /// In en, this message translates to:
  /// **'Closeness to WHOOP'**
  String get whoopCompareTitle;

  /// No description provided for @whoopCompareNote.
  ///
  /// In en, this message translates to:
  /// **'This measures closeness to WHOOP, not medical accuracy.'**
  String get whoopCompareNote;

  /// No description provided for @whoopCompareEmpty.
  ///
  /// In en, this message translates to:
  /// **'Turn the mode on, or import WHOOP history, to compare.'**
  String get whoopCompareEmpty;

  /// No description provided for @whoopHeldOutDays.
  ///
  /// In en, this message translates to:
  /// **'{n} held-out days'**
  String whoopHeldOutDays(int n);

  /// No description provided for @meanAbsoluteError.
  ///
  /// In en, this message translates to:
  /// **'Mean absolute error'**
  String get meanAbsoluteError;

  /// No description provided for @sandStandard.
  ///
  /// In en, this message translates to:
  /// **'TANS standard'**
  String get sandStandard;

  /// No description provided for @publishedWhoopFormulas.
  ///
  /// In en, this message translates to:
  /// **'Published whoop-formulas'**
  String get publishedWhoopFormulas;

  /// No description provided for @personallyCalibrated.
  ///
  /// In en, this message translates to:
  /// **'Personally calibrated'**
  String get personallyCalibrated;

  /// No description provided for @recalibrateWhoopLike.
  ///
  /// In en, this message translates to:
  /// **'Fit again'**
  String get recalibrateWhoopLike;

  /// No description provided for @whoopDeviation.
  ///
  /// In en, this message translates to:
  /// **'Deviation from WHOOP'**
  String get whoopDeviation;

  /// No description provided for @sleepPerformance.
  ///
  /// In en, this message translates to:
  /// **'Sleep performance'**
  String get sleepPerformance;

  /// No description provided for @sleepNeed.
  ///
  /// In en, this message translates to:
  /// **'Sleep need'**
  String get sleepNeed;

  /// No description provided for @respiratoryRate.
  ///
  /// In en, this message translates to:
  /// **'Respiratory rate'**
  String get respiratoryRate;

  /// No description provided for @whoopRespiratoryRate.
  ///
  /// In en, this message translates to:
  /// **'Respiratory Rate'**
  String get whoopRespiratoryRate;

  /// No description provided for @breathsPerMin.
  ///
  /// In en, this message translates to:
  /// **'breaths/min'**
  String get breathsPerMin;

  /// No description provided for @usualRangeP0P1.
  ///
  /// In en, this message translates to:
  /// **'usual {p0}–{p1}'**
  String usualRangeP0P1(String p0, String p1);

  /// No description provided for @noOvernightBreathingYet.
  ///
  /// In en, this message translates to:
  /// **'No overnight respiratory rate yet'**
  String get noOvernightBreathingYet;

  /// No description provided for @noSkinTemperatureYet.
  ///
  /// In en, this message translates to:
  /// **'No overnight skin temperature yet'**
  String get noSkinTemperatureYet;

  /// No description provided for @steady.
  ///
  /// In en, this message translates to:
  /// **'steady'**
  String get steady;

  /// No description provided for @andJoin.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get andJoin;

  /// No description provided for @minAgoP0.
  ///
  /// In en, this message translates to:
  /// **'{p0} min ago'**
  String minAgoP0(String p0);

  /// No description provided for @hAgoP0.
  ///
  /// In en, this message translates to:
  /// **'{p0} h ago'**
  String hAgoP0(String p0);

  /// No description provided for @syncedAgoStrapP0P1.
  ///
  /// In en, this message translates to:
  /// **'Synced {p0} · strap {p1} %'**
  String syncedAgoStrapP0P1(String p0, String p1);

  /// No description provided for @strapAtP0PutTheBatteryPackOn.
  ///
  /// In en, this message translates to:
  /// **'Strap at {p0} %, put the battery pack on'**
  String strapAtP0PutTheBatteryPackOn(String p0);

  /// No description provided for @pctDotP0.
  ///
  /// In en, this message translates to:
  /// **' · {p0} %'**
  String pctDotP0(String p0);

  /// No description provided for @strapPctDotP0.
  ///
  /// In en, this message translates to:
  /// **' · strap {p0} %'**
  String strapPctDotP0(String p0);

  /// No description provided for @forecast.
  ///
  /// In en, this message translates to:
  /// **'forecast'**
  String get forecast;

  /// No description provided for @nightWord.
  ///
  /// In en, this message translates to:
  /// **'night'**
  String get nightWord;

  /// No description provided for @nightsWord.
  ///
  /// In en, this message translates to:
  /// **'nights'**
  String get nightsWord;

  /// No description provided for @dayWord.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get dayWord;

  /// No description provided for @daysWord.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get daysWord;

  /// No description provided for @reLearningYourNormal.
  ///
  /// In en, this message translates to:
  /// **'Re-learning your normal'**
  String get reLearningYourNormal;

  /// No description provided for @tansIsLearningYourNormal.
  ///
  /// In en, this message translates to:
  /// **'TANS is learning your normal'**
  String get tansIsLearningYourNormal;

  /// No description provided for @worthWatching.
  ///
  /// In en, this message translates to:
  /// **'Worth watching'**
  String get worthWatching;

  /// No description provided for @anEasierDayAndAnEarlyNightWouldHelp.
  ///
  /// In en, this message translates to:
  /// **' An easier day and an early night would help.'**
  String get anEasierDayAndAnEarlyNightWouldHelp;

  /// No description provided for @hardP0P1.
  ///
  /// In en, this message translates to:
  /// **'{p0} hard {p1}'**
  String hardP0P1(String p0, String p1);

  /// No description provided for @reserveEndedTheDayAtP0.
  ///
  /// In en, this message translates to:
  /// **'Reserve ended the day at {p0}.'**
  String reserveEndedTheDayAtP0(String p0);

  /// No description provided for @loadTodayPtsP0.
  ///
  /// In en, this message translates to:
  /// **'Load today {p0} pts'**
  String loadTodayPtsP0(String p0);

  /// No description provided for @youStrapStateP0P1.
  ///
  /// In en, this message translates to:
  /// **'You. Strap {p0}{p1}'**
  String youStrapStateP0P1(String p0, String p1);

  /// No description provided for @connectedLower.
  ///
  /// In en, this message translates to:
  /// **'connected'**
  String get connectedLower;

  /// No description provided for @notConnectedLower.
  ///
  /// In en, this message translates to:
  /// **'not connected'**
  String get notConnectedLower;

  /// No description provided for @batteryP0Percent.
  ///
  /// In en, this message translates to:
  /// **', battery {p0} percent'**
  String batteryP0Percent(String p0);

  /// No description provided for @theSessionCostP0.
  ///
  /// In en, this message translates to:
  /// **'The session cost {p0}'**
  String theSessionCostP0(String p0);

  /// No description provided for @soTonightMovesP0MinEarlier.
  ///
  /// In en, this message translates to:
  /// **', so tonight moves {p0} min earlier.'**
  String soTonightMovesP0MinEarlier(String p0);

  /// No description provided for @p0UsedMostOfTodaysRoomTonightWouldTakeP1Past.
  ///
  /// In en, this message translates to:
  /// **'{p0} used most of today\'s room. Tonight\'s session would take you about {p1} past it.'**
  String p0UsedMostOfTodaysRoomTonightWouldTakeP1Past(String p0, String p1);

  /// No description provided for @strapWasOffWristLastNight.
  ///
  /// In en, this message translates to:
  /// **'Your strap was off your wrist last night, so there is no night to read.'**
  String get strapWasOffWristLastNight;

  /// No description provided for @strapBackAfterP0P1.
  ///
  /// In en, this message translates to:
  /// **'Your strap is back after {p0} {p1}. Wear it tonight and Reserve returns in the morning.'**
  String strapBackAfterP0P1(String p0, String p1);

  /// No description provided for @measuredUntilP0OffWrist.
  ///
  /// In en, this message translates to:
  /// **'Measured until {p0}, when the strap came off your wrist.'**
  String measuredUntilP0OffWrist(String p0);

  /// No description provided for @measuredUntilP0Flat.
  ///
  /// In en, this message translates to:
  /// **'Measured until {p0}, when the strap ran flat.'**
  String measuredUntilP0Flat(String p0);

  /// No description provided for @measuredUntilP0ProbablyFlat.
  ///
  /// In en, this message translates to:
  /// **'Measured until {p0}, when the strap probably ran flat.'**
  String measuredUntilP0ProbablyFlat(String p0);

  /// No description provided for @p0TodayLower.
  ///
  /// In en, this message translates to:
  /// **'{p0} today'**
  String p0TodayLower(String p0);

  /// No description provided for @itWasOffWristFromP0ToP1P2SoP3HasNoData.
  ///
  /// In en, this message translates to:
  /// **'It was off your wrist from {p0} to {p1}{p2}, so {p3} has no data.'**
  String itWasOffWristFromP0ToP1P2SoP3HasNoData(
    String p0,
    String p1,
    String p2,
    String p3,
  );

  /// No description provided for @itWasFlatFromP0ToP1P2SoP3HasNoDataNormals.
  ///
  /// In en, this message translates to:
  /// **'{p0} from {p1} to {p2}{p3}, so {p4} has no data. Your normals leave them out.'**
  String itWasFlatFromP0ToP1P2SoP3HasNoDataNormals(
    String p0,
    String p1,
    String p2,
    String p3,
    String p4,
  );

  /// No description provided for @andP0OffWrist.
  ///
  /// In en, this message translates to:
  /// **' and {p0} off your wrist'**
  String andP0OffWrist(String p0);

  /// No description provided for @andP0Flat.
  ///
  /// In en, this message translates to:
  /// **' and {p0} flat'**
  String andP0Flat(String p0);

  /// No description provided for @thoseP0Days.
  ///
  /// In en, this message translates to:
  /// **'those {p0} days'**
  String thoseP0Days(String p0);

  /// No description provided for @lastNightHas.
  ///
  /// In en, this message translates to:
  /// **'last night'**
  String get lastNightHas;

  /// No description provided for @thatDayHas.
  ///
  /// In en, this message translates to:
  /// **'that day'**
  String get thatDayHas;

  /// No description provided for @aBrokenNight.
  ///
  /// In en, this message translates to:
  /// **'A broken night.'**
  String get aBrokenNight;

  /// No description provided for @windDownFromP0InBedByP1ForP2.
  ///
  /// In en, this message translates to:
  /// **'Wind down from {p0}, in bed by {p1} for {p2} of sleep.'**
  String windDownFromP0InBedByP1ForP2(String p0, String p1, String p2);

  /// No description provided for @hrvMsP0.
  ///
  /// In en, this message translates to:
  /// **' · HRV {p0} ms'**
  String hrvMsP0(String p0);

  /// No description provided for @restingBpmP0.
  ///
  /// In en, this message translates to:
  /// **' · resting {p0} bpm'**
  String restingBpmP0(String p0);

  /// No description provided for @moreThanTheP0WeeksBefore.
  ///
  /// In en, this message translates to:
  /// **'↑ {p0} more than the {p1} weeks before'**
  String moreThanTheP0WeeksBefore(String p0, String p1);

  /// No description provided for @fewerThanTheP0WeeksBefore.
  ///
  /// In en, this message translates to:
  /// **'{p0} fewer than the {p1} weeks before'**
  String fewerThanTheP0WeeksBefore(String p0, String p1);

  /// No description provided for @sessionsWord.
  ///
  /// In en, this message translates to:
  /// **'sessions'**
  String get sessionsWord;

  /// No description provided for @sessionWord.
  ///
  /// In en, this message translates to:
  /// **'session'**
  String get sessionWord;

  /// No description provided for @nightsFromBeforeTansP0.
  ///
  /// In en, this message translates to:
  /// **'{p0} nights from before TANS'**
  String nightsFromBeforeTansP0(String p0);

  /// No description provided for @yourFirstNightAppearsHere.
  ///
  /// In en, this message translates to:
  /// **'Your first night appears here after the strap syncs it.'**
  String get yourFirstNightAppearsHere;

  /// No description provided for @thisWeekWord.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeekWord;

  /// No description provided for @nothingMeasuredThisWeekYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing measured this week yet.'**
  String get nothingMeasuredThisWeekYet;

  /// No description provided for @nothingMeasuredThatWeek.
  ///
  /// In en, this message translates to:
  /// **'Nothing measured that week.'**
  String get nothingMeasuredThatWeek;

  /// No description provided for @openStrapFallbackNote.
  ///
  /// In en, this message translates to:
  /// **'This value is an OpenStrap estimate, used only because TANS has no reading of its own yet.'**
  String get openStrapFallbackNote;

  /// No description provided for @soLastNightHasNoData.
  ///
  /// In en, this message translates to:
  /// **'so last night has no data.'**
  String get soLastNightHasNoData;

  /// No description provided for @soThoseP0DaysHaveNoData.
  ///
  /// In en, this message translates to:
  /// **'so those {p0} days have no data.'**
  String soThoseP0DaysHaveNoData(String p0);

  /// No description provided for @soThatDayHasNoDataNormals.
  ///
  /// In en, this message translates to:
  /// **'so that day has no data. Your normals leave them out.'**
  String get soThatDayHasNoDataNormals;

  /// No description provided for @soThoseP0DaysHaveNoDataNormals.
  ///
  /// In en, this message translates to:
  /// **'so those {p0} days have no data. Your normals leave them out.'**
  String soThoseP0DaysHaveNoDataNormals(String p0);

  /// No description provided for @itWasOffWristFromP0ToP1P2.
  ///
  /// In en, this message translates to:
  /// **'It was off your wrist from {p0} to {p1}{p2}, '**
  String itWasOffWristFromP0ToP1P2(String p0, String p1, String p2);

  /// No description provided for @p0FromP1ToP2P3.
  ///
  /// In en, this message translates to:
  /// **'{p0} from {p1} to {p2}{p3}, '**
  String p0FromP1ToP2P3(String p0, String p1, String p2, String p3);

  /// No description provided for @p0AtDayEnd.
  ///
  /// In en, this message translates to:
  /// **'{p0} at day end'**
  String p0AtDayEnd(String p0);

  /// No description provided for @ptUnit.
  ///
  /// In en, this message translates to:
  /// **'pt'**
  String get ptUnit;

  /// No description provided for @ptsUnit.
  ///
  /// In en, this message translates to:
  /// **'pts'**
  String get ptsUnit;

  /// No description provided for @wokeShort.
  ///
  /// In en, this message translates to:
  /// **'woke'**
  String get wokeShort;

  /// No description provided for @usualShort.
  ///
  /// In en, this message translates to:
  /// **'usual'**
  String get usualShort;

  /// No description provided for @bedShort.
  ///
  /// In en, this message translates to:
  /// **'bed'**
  String get bedShort;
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
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
