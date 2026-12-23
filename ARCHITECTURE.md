# GolpoAI architecture

## Overview

```
┌──────────────────────────── Presentation (Flutter, Riverpod) ───────────────────────────┐
│ Dashboard · Create (story/reel/video) · Series · Script editor · Timeline · Render ·     │
│ Library · Project · Publish · Settings · Provider setup                                 │
└───────────────┬───────────────────────────────┬─────────────────────────────────────────┘
                │                               │
┌───────────────▼────────────── Application services ───────────▼─────────────────────────┐
│ ScriptService (prompts, duration fitting, episode continuity, save)                      │
│ RenderService (resumable pipeline) · MetadataService · NotificationService · SpeechInput │
└───────┬───────────────────────────────┬───────────────────────────────┬─────────────────┘
        │                               │                               │
┌───────▼──────── Domain ───────┐ ┌─────▼──── Data (Drift/SQLite) ────┐ ┌▼── Integrations ─────────────┐
│ GeneratedScript, SceneSpec,   │ │ Stories, Episodes, Projects,      │ │ ProviderRegistry             │
│ StoryMemory, VideoMetadata,   │ │ Scenes, Jobs, PublishRecords      │ │  LLM: Gemini, OpenAI-compat  │
│ DurationEstimator,            │ │ Repositories                      │ │  Image: Cloudflare, Pollin., │
│ RenderSettings, VideoFormat   │ │ AppPaths (files)                  │ │         Gemini Image         │
└───────────────────────────────┘ └───────────────────────────────────┘ │  TTS: Device, Gemini TTS     │
                                                                        │  STT: Android speech         │
                                                                        │  Video: (Phase 2)            │
                                                                        │ FFmpeg (ffmpeg_kit min-gpl)  │
                                                                        └──────────────────────────────┘
```

Core cross-cutting code lives in `lib/core`:
- `config`: settings in SharedPreferences
- `security`: secrets via a Keystore-backed `flutter_secure_storage`
- `networking`: Dio with timeouts, exponential backoff with jitter, and HTTP status mapped to `AppException`
- `errors`: friendly error kinds, each mapped to an everyday-language string
- `localization`: the Bangla/English string table
- `storage`: the file layout
- `theme`: the warm, high-contrast, large-type theme

## Provider abstraction

`lib/integrations/provider_contracts.dart` defines one interface per category: `LlmProvider`, `ImageGenProvider`, `TtsProvider`, `VideoGenerationProvider` (`generateVideo / getJobStatus / downloadVideo / getDurationLimits / getQuotaInformation`), plus the STT wrapper.

Every provider exposes:
- `ProviderCapabilities`: languages, aspect ratios, max resolution, clip duration limits, free-tier status, cost note, known limitations
- `fields`: the setup form, with secret and non-secret fields
- `isConfigured()`
- `testConnection()`, which makes a real request

The UI reads capabilities instead of hard-coding provider facts. `ProviderRegistry` returns the active provider if it is configured, otherwise the first configured one. It only falls back to providers that are actually configured. Adding a provider means one adapter class plus one line in the registry.

## Story continuity

Each `Story` stores a `StoryMemory` with:
- characters (name, description, **appearance**, personality, relationships)
- setting
- important events
- unresolved threads
- writing style and visual style

When generating episode *N*, the prompt includes the memory, every earlier episode's number, title and summary, and the final narration of the latest episode. The model returns the script plus a memory update. `StoryMemory.merge` upserts characters by name and never renames or drops anyone. It also keeps the first recorded appearance, so pictures stay consistent; appends events; and replaces the list of unresolved threads.

Episodes start as `draft`. Once `approved`, they are immutable, and regenerating creates new content without overwriting them.

## Duration fitting

`DurationEstimator` estimates speech time from word count. It uses about 1.75 words/s for Bangla and 2.5 words/s for English, scaled by the TTS rate, plus 0.6 s padding per scene. It also plans the scene count: 5 s scenes for ≤30 s videos, rising to 12 s scenes for long ones, with at most 50 scenes. The prompt asks for exact scene and word counts. If the result is shorter than 80 % of the target, one automatic "expand" pass runs, and the editor shows the estimate with a "make longer" button.

The final duration comes from the measured TTS audio. Any difference from the request is shown before rendering.

## Video pipeline (fallback / image-based, Phase 1)

`RenderService` is resumable. State is stored per scene (`imageStatus`, `audioStatus`, `clipStatus`) and per job (`Jobs.step`, `progress`). Jobs that were running when the app died are marked `interrupted` on the next start and resumed.

1. **Voice**: TTS writes a WAV for each scene (Gemini TTS falls back to the device voice). Recordings the user makes are never overwritten. Durations are measured with FFprobe. Voice comes first so shot plans follow real scene lengths.
2. **Pictures**:
   - **Character portraits.** When the provider supports reference images (`maxReferenceImages > 0`), one portrait is drawn per main character. It is cached under `projects/<id>/images/characters/`, or `stories/<storyId>/characters/` for series, keyed by a stable hash of the name, appearance and style.
   - **Pass 1** draws shot 1 of every scene. **Pass 2** draws extra shots (`shotImagesJson`). Each request carries the reference portraits of the characters in the scene (`charactersJson`, plus name matching) and a prompt naming them ("image 0 is Mitu…").
   - Shot prompts come from the script's `shots`, or are derived as wide, medium and close-up framings.
   - `RenderSettings.visualMode` decides what happens:
     - **`text`** never calls a picture service. It writes text cards to `scene_<id>_card.png`, keeping any AI picture at `scene_<id>.png` for switching back.
     - **`animation`** requires a picture service. If none is configured it fails before the voice step (`err_need_pictures`). If shot 1 of a scene keeps failing it fails with `err_picture_quota`, `err_picture_auth` or `err_picture_failed`, and the work done so far is kept for a resumed render.
   - User character pictures (`RenderSettings.characterPhotos`, name → PNG) replace the AI portrait as that character's reference.
3. **Clips**: one H.264/AAC MP4 per scene.
   - The shot count depends on scene length: 1 shot under 5 s, 2 under 9 s, otherwise 3.
   - Each shot uses an eased zoompan on a 1.5–2× canvas. A missing extra shot becomes a "virtual close-up" crop of shot 1.
   - Shots are chained with `xfade`, with an optional vignette and grade, then the scene fades in and out and the narration is mixed.
   - Captions are karaoke style by default: one PNG per word, the line with that word highlighted, timed proportionally within the caption cue.
   Captions are rendered by Flutter's text engine, not by libass. The FFmpeg build has no HarfBuzz, so Bengali conjuncts would render incorrectly with libass.
4. **Merge**: the concat demuxer (all clips share codec parameters), then background music looped, faded and mixed under the narration.
5. **Finish**: thumbnail, an `.srt` sidecar, the probed final duration, a notification, and cleanup of the work directory.

Phase 2 AI motion clips plug into step 3: a scene's `aiClipPath` replaces the Ken-Burns clip after scaling and padding to the project resolution, while narration and captions are kept.

## Publishing architecture (Phase 3)

Each platform gets a `PublishingProvider`:
`connect()` (OAuth), `accounts()`, `publish(video, metadata, visibility) → PublishRecord updates` and `status(remoteId)`.

Tokens will live in `SecretStore`. Success is recorded only after the platform API confirms it. YouTube and Facebook can run fully on the device. Instagram needs either Facebook Login for Business (resumable upload) or a small **ASP.NET Core** backend (`GolpoAI.Api`: Authentication, Publishing, Jobs) that hosts a short-lived public video URL.

In v1.0, publishing is manual: the share sheet plus a `PublishRecords(status = 'manual')` history entry.

## Persistence and migrations

Drift `schemaVersion` starts at 1. Every schema change bumps the version and adds an `onUpgrade` step; user data is never dropped. Files live under the app documents directory (`golpo/projects/<id>/…`), which survives APK updates signed with the same key.
