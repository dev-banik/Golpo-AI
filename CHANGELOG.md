# Changelog

All notable changes to GolpoAI. Versions follow semantic versioning (`MAJOR.MINOR.PATCH`). The Android versionCode increases with every release.

## [1.0.0] - 2026-12-23 (Phase 1 MVP)

### Features
- Bangla-first interface (English and "follow device" also available) with large buttons and text, and a warm high-contrast theme.
- Dashboard with seven large actions and a microphone button that understands simple spoken requests.
- Voice input in Bangla or English using the phone's speech recognition, with editable recognised text. Typing always works.
- **New story**, **Continue story** (episodes with story memory: characters, appearance, events, unresolved threads) and **Reels/Shorts** scripts (hook, captions, ending, call to action).
- Duration from 10 s to 10 min (presets or custom). The script is fitted to the duration, with an estimate panel and a "make longer" option.
- Script editor: edit narration, captions and visuals; reorder, add or delete scenes; read aloud; regenerate.
- Image-based animated video: AI scene pictures, Ken-Burns motion, narration, Bengali-safe subtitles, background music, intro and outro. FFmpeg renders an H.264/AAC MP4 at 9:16, 16:9 or 1:1 and 480p, 720p or 1080p.
- Text-card video when no picture AI is configured, clearly labelled.
- Timeline: per-scene preview, regenerate or replace the picture, record your own narration, reorder, delete; voice, speed, music, volume and subtitle settings.
- Resumable rendering that survives the app being closed, plus a notification when the video is ready.
- Content library with filters, AI-generated title, description and hashtags, share sheet, SRT export and a manual "published" history.
- Providers: Gemini (text, image, TTS), OpenAI-compatible text (Groq/OpenRouter), Cloudflare Workers AI and Pollinations images, and the phone's TTS. Keys are stored in Android Keystore-backed storage.

### Verified for this release
- 56 unit and widget tests pass, and `flutter analyze` reports no issues.
- The on-device integration test (`app/integration_test/render_pipeline_test.dart`) passes on an Android 16 (API 36) emulator in English (16:9) and Bangla (9:16). It also passes on an Android 7.0 (API 24) emulator in English; Bangla was skipped there because that emulator has no Bangla voice.
  The test covers phone TTS, text cards, Bengali caption PNGs, FFmpeg clips, concatenation, music, thumbnail, SRT and the probed duration. Bengali conjuncts were checked visually in the exported frames.
- Release APK installs on the emulator. A debug build cannot replace it, which confirms the release signing key is in effect.

### Fixes made during release testing
- FFmpeg and x264 are restricted to NEON SIMD. Devices or emulators that advertise SVE but cannot execute it crashed with SIGILL.
- Unselected choice chips (duration and filters) had very low text contrast.
- Text-card scenes no longer repeat the subtitle text in the centre of the frame.
- "API key missing/invalid" errors now offer a direct "Go to setup" button.

### Known limitations
- AI **motion** video (Gemini Omni Flash) is not included yet (Phase 2), and it is paid only.
- Direct publishing to YouTube, Facebook and Instagram is not included yet (Phase 3). Use Share and then "mark as published".
- Bangla speech recognition and Bangla TTS depend on the phone's installed Google services and voice data.
- Live AI providers (Gemini, Groq/OpenRouter, Cloudflare, Pollinations, Gemini TTS) need the user's own API keys. The request and response code is unit-tested, but live calls were **not** exercised during the build, because no keys were available in the build environment.
- Voice input (speech recognition) was not exercised on the emulator, which has no microphone.
- Long renders keep the screen awake and resume after the app restarts, but there is no Android foreground service yet. A very aggressive battery saver may pause a long render while the app is in the background.
- Uses `ffmpeg_kit_flutter_new_min_gpl` (GPL-3.0). The APK is about 116 MB because FFmpeg is bundled for two CPU types.
