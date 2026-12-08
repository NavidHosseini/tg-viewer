import 'package:envied/envied.dart';

part 'env.g.dart';

@Envied(path: '.env')
abstract class Env {
  @EnviedField(varName: 'TELEGRAM_DIRECT_HOST')
  static const String telegramDirectHost = _Env.telegramDirectHost;

  @EnviedField(varName: 'TELEGRAM_TRANSLATE_HOST')
  static const String telegramTranslateHost = _Env.telegramTranslateHost;
}
