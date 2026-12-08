// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'تلگرام بدون سرور';

  @override
  String get searchHint => 'جستجو';

  @override
  String get emptyChannelsTitle => 'هنوز کانالی نیست';

  @override
  String get emptyChannelsBody =>
      'یک کانال عمومی تلگرام اضافه کنید تا خواندن را شروع کنید.';

  @override
  String get searchEmpty => 'کانالی با این جستجو پیدا نشد.';

  @override
  String get addChannel => 'افزودن کانال';

  @override
  String get editChannel => 'ویرایش کانال';

  @override
  String get deleteChannel => 'حذف';

  @override
  String get cancel => 'انصراف';

  @override
  String get save => 'ذخیره';

  @override
  String get close => 'بستن';

  @override
  String get usernameLabel => 'نام کاربری یا پیوند';

  @override
  String get usernameHint => '@telegram یا https://t.me/telegram';

  @override
  String normalizedAs(String username) {
    return 'با نام @$username ذخیره می‌شود';
  }

  @override
  String get invalidUsername =>
      'نام کاربری کانال عمومی یا پیوند t.me را وارد کنید.';

  @override
  String get duplicateChannel => 'این کانال از قبل در فهرست شماست.';

  @override
  String subscribersCount(String count) {
    return '$count مشترک';
  }

  @override
  String get noMessages => 'هنوز پیامی نیست';

  @override
  String get olderMessages => 'پیام‌های قدیمی‌تر';

  @override
  String get refresh => 'به‌روزرسانی';

  @override
  String get refreshAll => 'به‌روزرسانی همه';

  @override
  String get markAsRead => 'علامت به‌عنوان خوانده‌شده';

  @override
  String get pin => 'سنجاق';

  @override
  String get unpin => 'برداشتن سنجاق';

  @override
  String get pinned => 'سنجاق‌شده';

  @override
  String get allChannels => 'همه';

  @override
  String get channelsSection => 'کانال‌ها';

  @override
  String get settings => 'تنظیمات';

  @override
  String get theme => 'پوسته';

  @override
  String get themeSystem => 'سیستم';

  @override
  String get themeLight => 'روشن';

  @override
  String get themeDark => 'تیره';

  @override
  String get language => 'زبان';

  @override
  String get languageEnglish => 'انگلیسی';

  @override
  String get languagePersian => 'فارسی';

  @override
  String get clearCache => 'پاک کردن حافظهٔ موقت';

  @override
  String get clearCacheTitle => 'محتوای ذخیره‌شده پاک شود؟';

  @override
  String get clearCacheBody =>
      'پیام‌های ذخیره‌شده و تصویرهای دانلودشده حذف می‌شوند. فهرست کانال‌ها روی همین دستگاه می‌ماند.';

  @override
  String get clear => 'پاک کردن';

  @override
  String get storage => 'روی این دستگاه';

  @override
  String storageSummary(String channels, String messages, String cache) {
    return '$channels کانال · $messages پیام · $cache رسانه';
  }

  @override
  String get about => 'درباره';

  @override
  String get aboutBody =>
      'خوانندهٔ محلی کانال‌های عمومی تلگرام. کانال‌ها، تنظیمات و پست‌های ذخیره‌شده روی همین دستگاه می‌مانند. خواندن پست‌ها به اینترنت نیاز دارد. حساب کاربری و توکن ربات لازم نیست.';

  @override
  String versionLabel(String version) {
    return 'نسخه $version';
  }

  @override
  String get licenses => 'مجوزهای متن‌باز';

  @override
  String get connection => 'اتصال';

  @override
  String get connectionAuto => 'خودکار';

  @override
  String get connectionDirect => 'مستقیم';

  @override
  String get connectionTranslate => 'پروکسی ترجمه';

  @override
  String get connectionHelp =>
      'حالت خودکار ابتدا صفحهٔ عمومی را مستقیم باز می‌کند و اگر نشد از پروکسی ترجمهٔ جداگانه استفاده می‌کند. بررسی گواهی روشن می‌ماند.';

  @override
  String get refreshInterval => 'بازهٔ به‌روزرسانی';

  @override
  String get refreshManual => 'فقط دستی';

  @override
  String get refresh15 => '۱۵ دقیقه';

  @override
  String get refresh30 => '۳۰ دقیقه';

  @override
  String get refresh60 => '۱ ساعت';

  @override
  String get calendar => 'تقویم';

  @override
  String get calendarAuto => 'مطابق زبان';

  @override
  String get calendarJalali => 'جلالی';

  @override
  String get calendarGregorian => 'میلادی';

  @override
  String get deleteTitle => 'این کانال حذف شود؟';

  @override
  String deleteBody(String name) {
    return '$name از این دستگاه حذف می‌شود.';
  }

  @override
  String get deleteMessages =>
      'پیام‌های ذخیره‌شده و رسانه‌های دانلودشده هم حذف شوند';

  @override
  String get offline => 'آفلاین هستید. پست‌های ذخیره‌شده نمایش داده می‌شوند.';

  @override
  String get networkError => 'این کانال به‌روزرسانی نشد.';

  @override
  String get channelUnavailable => 'این کانال عمومی در دسترس نیست.';

  @override
  String get malformedPage => 'صفحهٔ کانال خوانده نشد.';

  @override
  String get genericError => 'مشکلی پیش آمد.';

  @override
  String get retry => 'تلاش دوباره';

  @override
  String get today => 'امروز';

  @override
  String get yesterday => 'دیروز';

  @override
  String get edited => 'ویرایش‌شده';

  @override
  String forwardedFrom(String name) {
    return 'بازنشر از $name';
  }

  @override
  String get voiceMessage => 'پیام صوتی';

  @override
  String get documentLabel => 'فایل';

  @override
  String get pollLabel => 'نظرسنجی';

  @override
  String get unsupportedMedia => 'این پیوست در پیش‌نمایش عمومی در دسترس نیست.';

  @override
  String get videoLabel => 'ویدیو';

  @override
  String get photoLabel => 'عکس';

  @override
  String get copyText => 'کپی متن';

  @override
  String get copied => 'کپی شد';

  @override
  String get videoFailed => 'ویدیو پخش نشد.';

  @override
  String get albumLabel => 'آلبوم';

  @override
  String get imageFailed => 'تصویر در دسترس نیست';

  @override
  String get noSelectionTitle => 'یک کانال را انتخاب کنید';

  @override
  String get noSelectionBody =>
      'برای خواندن پست‌های عمومی، یک کانال را انتخاب کنید.';

  @override
  String get startupFailed =>
      'تلگرام بدون سرور شروع نشد. برنامه را دوباره باز کنید.';

  @override
  String get replyLabel => 'پاسخ';

  @override
  String get preview => 'پیش‌نمایش';

  @override
  String get previewFailed =>
      'پیش‌نمایش در دسترس نیست. هنوز می‌توانید کانال را ذخیره کنید.';

  @override
  String get loading => 'در حال بارگذاری';

  @override
  String get fetchingPreview => 'در حال یافتن کانال…';

  @override
  String get openExternal => 'باز کردن';

  @override
  String get cacheCleared => 'حافظهٔ موقت پاک شد';

  @override
  String get channelSaved => 'کانال ذخیره شد';

  @override
  String get appearance => 'ظاهر';

  @override
  String get reading => 'خواندن';

  @override
  String get data => 'داده‌ها';
}
