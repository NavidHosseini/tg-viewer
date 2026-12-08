import '../localization/generated/app_localizations.dart';
import '../network/app_exceptions.dart';

enum UiError {
  none,
  invalidUsername,
  duplicateChannel,
  offline,
  network,
  unavailable,
  malformed,
  generic,
}

UiError mapError(Object error) {
  return switch (error) {
    InvalidUsernameException() => UiError.invalidUsername,
    DuplicateChannelException() => UiError.duplicateChannel,
    OfflineException() => UiError.offline,
    ChannelUnavailableException() => UiError.unavailable,
    MalformedPageException() => UiError.malformed,
    NetworkException() => UiError.network,
    DisallowedUrlException() => UiError.network,
    _ => UiError.generic,
  };
}

String describeError(AppLocalizations l10n, UiError error) {
  return switch (error) {
    UiError.none => '',
    UiError.invalidUsername => l10n.invalidUsername,
    UiError.duplicateChannel => l10n.duplicateChannel,
    UiError.offline => l10n.offline,
    UiError.network => l10n.networkError,
    UiError.unavailable => l10n.channelUnavailable,
    UiError.malformed => l10n.malformedPage,
    UiError.generic => l10n.genericError,
  };
}
