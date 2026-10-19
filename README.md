# Goals App (Android)

App móvil de **Goals System** hecha en Flutter. Usa el mismo backend que la web ([goals-server](https://github.com/fernandofedora/goals-server)). El plan completo está en [PLAN.md](PLAN.md).

## Requisitos

- Flutter **3.47.7** (stable), la versión fijada en `pubspec.yaml`
- JDK 21
- Android SDK (platform 36, build-tools 36, emulator)

En la Mac de desarrollo todo vive en `~/opt` (sin Homebrew). Carga el entorno en cada terminal:

```bash
. ~/opt/flutter-env.sh   # define JAVA_HOME, ANDROID_HOME y el PATH
flutter doctor           # Android toolchain debe salir en verde
```

## Comandos

```bash
flutter pub get
flutter analyze
flutter test
dart format lib test

# Emulador: "goals_light" (Pixel 5 / Android 14) es el más fluido en esta Mac; "goals_pixel" usa Android 16
emulator -avd goals_light &
flutter run                                   # usa http://10.0.2.2:4000 (goals-server local)

# Otro servidor (sin el sufijo /api)
flutter run --dart-define=API_URL=http://192.168.1.50:4000      # teléfono físico en la misma red
flutter build apk --release --dart-define=API_URL=https://<dominio-prod>
```

## APK de prueba (producción, sin Google Play)

```bash
scripts/build_release.sh https://api.goalssis.org
adb install -r build/app/outputs/flutter-apk/app-release.apk   # teléfono por USB
```

El script exige `https` y una URL sin `/api`, y ofusca el código. Los símbolos para leer stack traces quedan en `build/symbols/`. El APK también se puede pasar al teléfono y abrirlo ahí; Android pide permitir "instalar apps desconocidas".

**Firma:** `android/key.properties` (git-ignored) apunta a la llave `~/.goals-keys/goals-upload.jks`. Es la misma que se usará en Google Play: **respalda ambos archivos fuera de la Mac**. Si se pierden, no se pueden publicar actualizaciones de la app con la misma identidad. Sin `key.properties` (p. ej. en CI), el build de release se firma con la llave debug.

## Textos (i18n)

Los textos viven en `lib/l10n/app_en.arb` (plantilla) y `lib/l10n/app_es.arb`; mantén ambos en sync. `flutter pub get` o `flutter run` regeneran `app_localizations*.dart`; también se puede correr `flutter gen-l10n`. En el código: `context.l10n.miClave`.

## Configuración del API

`API_URL` es la raíz del servidor, **sin** `/api`, igual que `VITE_API_URL` en la web. La app agrega `/api` (ver `lib/core/config/env.dart`).

El tráfico HTTP sin cifrar (cleartext) solo está permitido en los builds debug y profile. En release el servidor tiene que usar HTTPS.

## Estructura

```
lib/
  main.dart
  app/            # MaterialApp, router (go_router), barra inferior, tema, preferencias
  core/           # config, network (dio), storage, ui (componentes base), utils
  features/<feature>/
    data/         # modelos + repositorio (llamadas al API)
    presentation/ # pantallas, widgets, controllers (Riverpod)
  l10n/           # app_en.arb / app_es.arb + clases generadas
docs/             # wireframes y notas de diseño
```

## CI

`.github/workflows/ci.yml` corre en cada push a `main` y en cada PR. Ejecuta format, analyze, test y build del APK debug, y sube el APK como artefacto.
