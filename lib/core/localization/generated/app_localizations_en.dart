// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Serverless Telegram';

  @override
  String get searchHint => 'Search';

  @override
  String get emptyChannelsTitle => 'No channels yet';

  @override
  String get emptyChannelsBody =>
      'Add a public Telegram channel to start reading.';

  @override
  String get searchEmpty => 'No channels match your search.';

  @override
  String get addChannel => 'Add channel';

  @override
  String get editChannel => 'Edit channel';

  @override
  String get deleteChannel => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get usernameLabel => 'Username or link';

  @override
  String get usernameHint => '@telegram or https://t.me/telegram';

  @override
  String normalizedAs(String username) {
    return 'Saved as @$username';
  }

  @override
  String get invalidUsername => 'Enter a public channel username or t.me link.';

  @override
  String get duplicateChannel => 'This channel is already in your list.';

  @override
  String subscribersCount(String count) {
    return '$count subscribers';
  }

  @override
  String get noMessages => 'No messages yet';

  @override
  String get olderMessages => 'Older messages';

  @override
  String get refresh => 'Refresh';

  @override
  String get refreshAll => 'Refresh all';

  @override
  String get markAsRead => 'Mark as read';

  @override
  String get pin => 'Pin';

  @override
  String get unpin => 'Unpin';

  @override
  String get pinned => 'Pinned';

  @override
  String get allChannels => 'All';

  @override
  String get channelsSection => 'Channels';

  @override
  String get settings => 'Settings';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePersian => 'Persian';

  @override
  String get clearCache => 'Clear cache';

  @override
  String get clearCacheTitle => 'Clear cached content?';

  @override
  String get clearCacheBody =>
      'Saved messages and downloaded images will be removed. Your channel list stays on this device.';

  @override
  String get clear => 'Clear';

  @override
  String get storage => 'On this device';

  @override
  String storageSummary(String channels, String messages, String cache) {
    return '$channels channels · $messages messages · $cache media';
  }

  @override
  String get about => 'About';

  @override
  String get aboutBody =>
      'A local reader for public Telegram channels. Channels, settings, and cached posts stay on this device. Reading posts needs an internet connection. No account and no bot token are required.';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get licenses => 'Open-source licenses';

  @override
  String get connection => 'Connection';

  @override
  String get connectionAuto => 'Automatic';

  @override
  String get connectionDirect => 'Direct';

  @override
  String get connectionTranslate => 'Translate proxy';

  @override
  String get connectionHelp =>
      'Automatic opens the public preview directly, then uses an isolated translate proxy if that fails. Certificate checks stay on.';

  @override
  String get refreshInterval => 'Refresh interval';

  @override
  String get refreshManual => 'Manual only';

  @override
  String get refresh15 => '15 minutes';

  @override
  String get refresh30 => '30 minutes';

  @override
  String get refresh60 => '1 hour';

  @override
  String get calendar => 'Calendar';

  @override
  String get calendarAuto => 'Match language';

  @override
  String get calendarJalali => 'Jalali';

  @override
  String get calendarGregorian => 'Gregorian';

  @override
  String get deleteTitle => 'Remove this channel?';

  @override
  String deleteBody(String name) {
    return '$name will be removed from this device.';
  }

  @override
  String get deleteMessages =>
      'Also delete saved messages and downloaded media';

  @override
  String get offline => 'You are offline. Showing saved posts.';

  @override
  String get networkError => 'This channel could not be refreshed.';

  @override
  String get channelUnavailable => 'This public channel is unavailable.';

  @override
  String get malformedPage => 'The channel page could not be read.';

  @override
  String get genericError => 'Something went wrong.';

  @override
  String get retry => 'Try again';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get edited => 'edited';

  @override
  String forwardedFrom(String name) {
    return 'Forwarded from $name';
  }

  @override
  String get voiceMessage => 'Voice message';

  @override
  String get documentLabel => 'File';

  @override
  String get pollLabel => 'Poll';

  @override
  String get unsupportedMedia =>
      'This attachment is not available in the public preview.';

  @override
  String get videoLabel => 'Video';

  @override
  String get photoLabel => 'Photo';

  @override
  String get copyText => 'Copy text';

  @override
  String get copied => 'Copied';

  @override
  String get videoFailed => 'The video could not be played.';

  @override
  String get albumLabel => 'Album';

  @override
  String get imageFailed => 'Image unavailable';

  @override
  String get noSelectionTitle => 'Select a channel';

  @override
  String get noSelectionBody => 'Choose a channel to read its public posts.';

  @override
  String get startupFailed =>
      'Serverless Telegram could not start. Restart the app and try again.';

  @override
  String get replyLabel => 'Reply';

  @override
  String get preview => 'Preview';

  @override
  String get previewFailed =>
      'Preview is unavailable. You can still save the channel.';

  @override
  String get loading => 'Loading';

  @override
  String get fetchingPreview => 'Looking up the channel…';

  @override
  String get openExternal => 'Open';

  @override
  String get cacheCleared => 'Cache cleared';

  @override
  String get channelSaved => 'Channel saved';

  @override
  String get appearance => 'Appearance';

  @override
  String get reading => 'Reading';

  @override
  String get data => 'Data';
}
