# গল্পAI · GolpoAI

A personal Android app for creating AI stories and videos, made for a non-technical, Bangla-speaking user.
You speak or type an idea in Bangla or English. GolpoAI writes a story, a series episode or a Reels/Shorts script, then turns it into a narrated MP4 with subtitles, ready to share.

> This is a personal app. It is installed from APK files and is **not** published on any app store.

## What works in v1.0.0

| Feature | Status |
|---|---|
| Bangla (default) and English interface, or follow the device language | ✅ |
| Voice input (Android speech recognition) with editable text, or typing | ✅ (Bangla depends on the phone's speech service; typing always works) |
| New story, continue a story series (episodes with memory), Reels/Shorts | ✅ |
| Duration from 10 s to 10 min, with presets and a custom value, and a script fitted to the duration | ✅ (with estimate and "make longer") |
| Script editor: edit, reorder, add or delete scenes, read aloud | ✅ |
| Image-based animated video: AI scene pictures, Ken-Burns motion, voice, subtitles and music, rendered by FFmpeg to an MP4 (H.264/AAC) | ✅ |
| Same-looking characters in every scene (reference portraits), 1–3 camera shots per scene, karaoke subtitles (v1.1) | ✅ |
| Video type: animation with characters or text only; optional character pictures (v1.2) | ✅ |
| Text-card video when no picture AI is configured (clearly labelled) | ✅ |
| Timeline: preview, regenerate or replace pictures, record your own voice, reorder, delete | ✅ |
| AI title, description and hashtags; share sheet; SRT export; manual "published" history | ✅ |
| AI **motion** video providers (e.g. Gemini Omni Flash) | ⏳ Phase 2: interface ready, paid only |
| Direct publishing to YouTube, Facebook and Instagram | ⏳ Phase 3: use **Share** for now |

## Tech stack

Flutter 3.47 / Dart 3.13 · Riverpod 3 · Drift (SQLite) · flutter_secure_storage (Android Keystore) · Dio ·
speech_to_text · flutter_tts · `ffmpeg_kit_flutter_new_min_gpl` (FFmpeg 9.1 with x264) · video_player · flutter_local_notifications.

AI providers can be swapped. Gemini (free tier) or any OpenAI-compatible API (Groq, OpenRouter) writes the stories. Cloudflare Workers AI, Pollinations or Gemini Image draws the pictures. The phone's own voice or Gemini TTS reads the narration. See [API_SETUP.md](API_SETUP.md).

## Repository layout

```
app/            Flutter Android application
  lib/core/       config, DI, errors, networking, security, storage, localization, theme
  lib/data/       Drift database + repositories
  lib/domain/     script/story models, duration estimator, render settings
  lib/integrations/  provider contracts + adapters (llm, image, tts, stt, video)
  lib/features/   screens and services (story creation, series, editor, render, library, publishing, settings)
  tools/          generate_music.py (procedural, copyright-free music tracks)
tools/release.sh  versioned, signed release builder
releases/vX.Y.Z/  CHANGELOG.md + BUILD_INFO.md (APK attached to the GitHub Release)
```

## Installing on a phone

1. Download `app-release.apk` from the GitHub Release (or `releases/vX.Y.Z/`).
2. Open it on the phone. Android asks once to allow **Install unknown apps** for your browser or file manager.
3. Later versions install over the old one and keep all projects, because every release is signed with the same key.

Requires Android 7.0 (API 24) or newer.

## Development setup

```bash
# Flutter SDK at ~/development/flutter, JDK 17+ (Temurin 21 used)
export PATH="$HOME/development/flutter/bin:$PATH"
flutter config --jdk-dir "<path to JDK 21>"
cd app
flutter pub get
dart run build_runner build      # regenerate Drift code after schema changes
flutter test
flutter run                      # on a device/emulator
```

## Building a release APK

Releases are signed with a persistent keystore that lives **outside** the repo
(`~/.golpoai-signing/`, or the path in `$GOLPOAI_KEY_PROPERTIES`). Never regenerate it: phones could no longer update the app.

```bash
# 1. bump app/pubspec.yaml version: X.Y.Z+<versionCode+1>
# 2. add a "## [X.Y.Z]" section to CHANGELOG.md
tools/release.sh
# → app/build/app/outputs/flutter-apk/app-release.apk
# → releases/vX.Y.Z/{app-release.apk, CHANGELOG.md, BUILD_INFO.md}
```

The script refuses to overwrite an existing release or reuse a versionCode, and it rejects debug-signed APKs.

`key.properties` format:
```
storePassword=...
keyPassword=...
keyAlias=golpoai
storeFile=/absolute/path/golpoai-release.jks
```

## Licences

The app bundles FFmpeg (via ffmpeg_kit, a GPL-3.0 build with x264), so the APK as distributed is covered by GPL-3.0. That is fine for personal use and sharing the source.
UI and caption font: Hind Siliguri (SIL OFL 1.1). Bundled music tracks are generated procedurally by `app/tools/generate_music.py` and are original works.
