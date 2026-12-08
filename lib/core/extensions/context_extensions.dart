import 'package:flutter/material.dart';

import '../localization/generated/app_localizations.dart';
import '../theme/app_palette.dart';

extension AppContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
