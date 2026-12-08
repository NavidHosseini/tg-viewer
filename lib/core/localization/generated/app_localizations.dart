import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
    Locale('fa'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Serverless Telegram'**
  String get appTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchHint;

  /// No description provided for @emptyChannelsTitle.
  ///
  /// In en, this message translates to:
  /// **'No channels yet'**
  String get emptyChannelsTitle;

  /// No description provided for @emptyChannelsBody.
  ///
  /// In en, this message translates to:
  /// **'Add a public Telegram channel to start reading.'**
  String get emptyChannelsBody;

  /// No description provided for @searchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No channels match your search.'**
  String get searchEmpty;

  /// No description provided for @addChannel.
  ///
  /// In en, this message translates to:
  /// **'Add channel'**
  String get addChannel;

  /// No description provided for @editChannel.
  ///
  /// In en, this message translates to:
  /// **'Edit channel'**
  String get editChannel;

  /// No description provided for @deleteChannel.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteChannel;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username or link'**
  String get usernameLabel;

  /// No description provided for @usernameHint.
  ///
  /// In en, this message translates to:
  /// **'@telegram or https://t.me/telegram'**
  String get usernameHint;

  /// No description provided for @normalizedAs.
  ///
  /// In en, this message translates to:
  /// **'Saved as @{username}'**
  String normalizedAs(String username);

  /// No description provided for @invalidUsername.
  ///
  /// In en, this message translates to:
  /// **'Enter a public channel username or t.me link.'**
  String get invalidUsername;

  /// No description provided for @duplicateChannel.
  ///
  /// In en, this message translates to:
  /// **'This channel is already in your list.'**
  String get duplicateChannel;

  /// No description provided for @subscribersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} subscribers'**
  String subscribersCount(String count);

  /// No description provided for @noMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get noMessages;

  /// No description provided for @olderMessages.
  ///
  /// In en, this message translates to:
  /// **'Older messages'**
  String get olderMessages;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @refreshAll.
  ///
  /// In en, this message translates to:
  /// **'Refresh all'**
  String get refreshAll;

  /// No description provided for @markAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get markAsRead;

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pin;

  /// No description provided for @unpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpin;

  /// No description provided for @pinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pinned;

  /// No description provided for @allChannels.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allChannels;

  /// No description provided for @channelsSection.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get channelsSection;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languagePersian.
  ///
  /// In en, this message translates to:
  /// **'Persian'**
  String get languagePersian;

  /// No description provided for @clearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get clearCache;

  /// No description provided for @clearCacheTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear cached content?'**
  String get clearCacheTitle;

  /// No description provided for @clearCacheBody.
  ///
  /// In en, this message translates to:
  /// **'Saved messages and downloaded images will be removed. Your channel list stays on this device.'**
  String get clearCacheBody;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @storage.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get storage;

  /// No description provided for @storageSummary.
  ///
  /// In en, this message translates to:
  /// **'{channels} channels · {messages} messages · {cache} media'**
  String storageSummary(String channels, String messages, String cache);

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'A local reader for public Telegram channels. Channels, settings, and cached posts stay on this device. Reading posts needs an internet connection. No account and no bot token are required.'**
  String get aboutBody;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionLabel(String version);

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get licenses;

  /// No description provided for @connection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get connection;

  /// No description provided for @connectionAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get connectionAuto;

  /// No description provided for @connectionDirect.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get connectionDirect;

  /// No description provided for @connectionTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translate proxy'**
  String get connectionTranslate;

  /// No description provided for @connectionHelp.
  ///
  /// In en, this message translates to:
  /// **'Automatic opens the public preview directly, then uses an isolated translate proxy if that fails. Certificate checks stay on.'**
  String get connectionHelp;

  /// No description provided for @refreshInterval.
  ///
  /// In en, this message translates to:
  /// **'Refresh interval'**
  String get refreshInterval;

  /// No description provided for @refreshManual.
  ///
  /// In en, this message translates to:
  /// **'Manual only'**
  String get refreshManual;

  /// No description provided for @refresh15.
  ///
  /// In en, this message translates to:
  /// **'15 minutes'**
  String get refresh15;

  /// No description provided for @refresh30.
  ///
  /// In en, this message translates to:
  /// **'30 minutes'**
  String get refresh30;

  /// No description provided for @refresh60.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get refresh60;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @calendarAuto.
  ///
  /// In en, this message translates to:
  /// **'Match language'**
  String get calendarAuto;

  /// No description provided for @calendarJalali.
  ///
  /// In en, this message translates to:
  /// **'Jalali'**
  String get calendarJalali;

  /// No description provided for @calendarGregorian.
  ///
  /// In en, this message translates to:
  /// **'Gregorian'**
  String get calendarGregorian;

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this channel?'**
  String get deleteTitle;

  /// No description provided for @deleteBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will be removed from this device.'**
  String deleteBody(String name);

  /// No description provided for @deleteMessages.
  ///
  /// In en, this message translates to:
  /// **'Also delete saved messages and downloaded media'**
  String get deleteMessages;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Showing saved posts.'**
  String get offline;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'This channel could not be refreshed.'**
  String get networkError;

  /// No description provided for @channelUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This public channel is unavailable.'**
  String get channelUnavailable;

  /// No description provided for @malformedPage.
  ///
  /// In en, this message translates to:
  /// **'The channel page could not be read.'**
  String get malformedPage;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get genericError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @edited.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get edited;

  /// No description provided for @forwardedFrom.
  ///
  /// In en, this message translates to:
  /// **'Forwarded from {name}'**
  String forwardedFrom(String name);

  /// No description provided for @voiceMessage.
  ///
  /// In en, this message translates to:
  /// **'Voice message'**
  String get voiceMessage;

  /// No description provided for @documentLabel.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get documentLabel;

  /// No description provided for @pollLabel.
  ///
  /// In en, this message translates to:
  /// **'Poll'**
  String get pollLabel;

  /// No description provided for @unsupportedMedia.
  ///
  /// In en, this message translates to:
  /// **'This attachment is not available in the public preview.'**
  String get unsupportedMedia;

  /// No description provided for @videoLabel.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get videoLabel;

  /// No description provided for @photoLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photoLabel;

  /// No description provided for @copyText.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get copyText;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @videoFailed.
  ///
  /// In en, this message translates to:
  /// **'The video could not be played.'**
  String get videoFailed;

  /// No description provided for @albumLabel.
  ///
  /// In en, this message translates to:
  /// **'Album'**
  String get albumLabel;

  /// No description provided for @imageFailed.
  ///
  /// In en, this message translates to:
  /// **'Image unavailable'**
  String get imageFailed;

  /// No description provided for @noSelectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Select a channel'**
  String get noSelectionTitle;

  /// No description provided for @noSelectionBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a channel to read its public posts.'**
  String get noSelectionBody;

  /// No description provided for @startupFailed.
  ///
  /// In en, this message translates to:
  /// **'Serverless Telegram could not start. Restart the app and try again.'**
  String get startupFailed;

  /// No description provided for @replyLabel.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get replyLabel;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @previewFailed.
  ///
  /// In en, this message translates to:
  /// **'Preview is unavailable. You can still save the channel.'**
  String get previewFailed;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @fetchingPreview.
  ///
  /// In en, this message translates to:
  /// **'Looking up the channel…'**
  String get fetchingPreview;

  /// No description provided for @openExternal.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openExternal;

  /// No description provided for @cacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared'**
  String get cacheCleared;

  /// No description provided for @channelSaved.
  ///
  /// In en, this message translates to:
  /// **'Channel saved'**
  String get channelSaved;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @reading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get reading;

  /// No description provided for @data.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get data;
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
      <String>['en', 'fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
