# Serverless Telegram Channel

A local-first Flutter reader for public Telegram channels. Channel lists, settings, read state, and cached posts stay on the device. There is no account, backend, or Telegram bot token.

Reading a channel still needs an internet connection. The app loads `https://t.me/s/{username}` directly, and can fall back to an isolated `t-me.translate.goog` proxy. TLS certificate checks stay enabled. Saved posts remain available offline when a refresh fails.

```
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Android application id: `com.navid.serverless.telegram`.
