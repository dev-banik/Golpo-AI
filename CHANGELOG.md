# Changelog

All notable changes to GolpoAI. Versions follow semantic versioning (`MAJOR.MINOR.PATCH`). The Android versionCode increases with every release.

## [1.2.1] - 2026-12-23 (Fix: never fall back to a paid service)

### Fixes
- When the chosen picture service (Cloudflare) was not connected, the app quietly fell back to **Google Gemini Image**. That service shows as connected because it shares the Gemini key, but it is paid. On a free-tier key Google refuses it, and the app showed a misleading "today's free pictures are used up" message. On a key with billing it could have charged money without the user choosing it.
- Automatic fallback now only uses free services. A paid service is used only when the user selects it as active. If no free picture service is connected, animation mode shows "connect a picture service (Cloudflare)".

## [1.2.0] - 2026-12-23 (Video type: animation or text; character pictures)

### Features
- **Video type choice** on the create screen and in the timeline:
  - **চরিত্রসহ অ্যানিমেশন** (animation with characters, the default): AI-drawn characters and scenes with camera motion.
  - **শুধু লেখা** (text only): text cards and voice, no picture service.
  - A series keeps the type of its earlier episodes.
- **Animation never silently becomes text.**
  - With no picture service connected, rendering stops at once with a "connect Cloudflare" message and button.
  - If the day's free pictures run out, or a picture keeps failing, rendering stops with a specific message.
  - Pictures already drawn are kept, and the next render continues from there.
- **Optional character pictures.** On the create screen, or later in the timeline's new Characters panel, you can give a photo or drawing for a character. It is used as that character's reference instead of an AI portrait. Before a picture is added, the app says that it will be sent to the picture AI service.
  - Characters without a picture are designed by the AI.
  - Changing a character's picture redraws only the scenes that character appears in.
- In animation mode the script writer always creates at least one main character (a friendly host for informational reels), shows characters in nearly every scene, and uses one consistent animated art style. When a story sets no style, pictures use a colourful 3D-animation look.
- Switching text → animation reuses pictures drawn earlier, without spending quota again. Text cards are now saved separately from AI pictures.

### Verified for this release
- 87 unit and widget tests pass, and `flutter analyze` reports no issues.
- On-device integration test (Android 16 emulator), 4 tests:
  - Text-only videos in English and Bangla.
  - A Bangla animation with one user-supplied character picture: only the other character's portrait was drawn, and references were sent per scene.
  - Switching to text made no picture requests, and switching back reused the pictures.
  - Animation without a picture service stopped with `err_need_pictures`.
- Live Cloudflare calls are still untested by the developer.

## [1.1.0] - 2026-12-23 (Livelier picture videos)

### Features
- **Characters look the same in every scene.** Before drawing scenes, the app draws one reference portrait per main character (up to six) and sends the right portraits with every scene picture. Portraits are cached per project, or per series so they carry across episodes.
- **New default picture model: Cloudflare FLUX.2 [klein] 4B**, which accepts up to four reference images. FLUX.1 [schnell] stays available as a model option. Gemini Image also receives the reference portraits.
- **Several camera shots per scene.** The script writer now plans one to three shots per scene (wide, medium, close-up of the action) and lists which characters are in each scene. Clips cut between shots with soft crossfades. Shots are planned by scene length.
- Smoother camera motion: eased zoom and pans in six directions on a higher-resolution canvas, which reduces jitter.
- **Karaoke subtitles**: the word being spoken lights up in yellow. Can be turned off in the video settings.
- Optional cinematic look: soft vignette and a gentle colour grade.
- Stories, episodes and reels now pass their own characters and art style to picture prompts. Previously only series did.
- The timeline shows a "connect a picture service (free)" button when no picture AI is connected, so text-only videos are no longer a surprise.
- Scenes that became text cards in an earlier render are drawn again once a picture service is connected.

### Changes
- Render order is now voice → pictures → clips, so shot lengths follow the real narration. Pictures are drawn in two passes, shot 1 of every scene first and then extra shots, so a limited daily quota covers every scene first. Missing extra shots become close-up crops of the scene's first picture.
- Database schema v2 adds `shotsJson`, `charactersJson` and `shotImagesJson` to scenes. Migration is automatic and keeps all data.
- Scene fades shortened to 0.25 s.

### Not included (by choice)
- Real AI motion video (Gemini Omni Flash) is not built. It has no free tier and costs about $0.07 per second at 720p, verified 2026-12-23.

### Verified for this release
- 80 unit and widget tests pass, and `flutter analyze` reports no issues.
- The on-device integration test passes on an Android 16 (API 36) emulator. It covers English and Bangla text-card videos and a new Bangla picture video, which uses an offline fake picture service and checks character portraits, reference images per scene (1 or 2 characters), multi-shot clips and karaoke captions. Frames were checked visually.
- Live Cloudflare FLUX.2 calls were not tested (no account available to the developer). The request format follows Cloudflare's documentation (multipart form, `input_image_0..3`).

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
