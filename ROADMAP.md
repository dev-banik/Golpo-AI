# Roadmap

## v1.2.0: video type and character pictures (current)
Choose animation with characters or text only. Optional user pictures for characters. Animation never silently falls back to text.

## v1.1.0: livelier picture videos
Character reference portraits (FLUX.2 klein), 1–3 camera shots per scene with crossfades, eased camera motion, karaoke subtitles and a cinematic look.

## v1.0.0: Phase 1 MVP
On-device story, episode and reel scripting. Image-based animated video with voice, subtitles and music, rendered by FFmpeg. Content library, metadata generation, share and manual publishing history.

## Later: Phase 2, AI motion video (paid, opt-in; postponed by the owner)
- `VideoGenerationProvider` adapter for **Gemini Omni Flash** (`gemini-omni-1.2-flash`, 3–15 s clips, 720p/1080p, about $0.07/s), with the cost shown and confirmed before every generation.
- Clip planning: split scenes into provider-sized clips. Persist jobs (`Jobs.type = 'ai_video'`), poll, download, and retry within limits.
- Timeline: per-clip preview, regenerate and approve, then merge with the existing FFmpeg pipeline (scale/pad to a common resolution and frame rate).
- Reuse the v1.1 character portraits as reference images (Omni accepts up to 3 per character).
- Quota and usage display, and switching between configured providers.
- Clear labelling: "AI motion video" vs "image-based animated video".

## v1.2.x: Phase 3, social publishing
- YouTube: Android OAuth (Credential Manager / AuthorizationClient), resumable upload with progress, privacy selection, thumbnail upload, and status confirmed from the API response.
- Facebook Page Reels: Facebook Login, page selection, `/video_reels` upload phases.
- Instagram Professional: Facebook Login for Business with resumable upload, or a small backend (`backend/GolpoAI.Api`, ASP.NET Core) that serves a short-lived public URL. Container status polling, `media_publish`, and limit checks.
- Platform-specific metadata, per-platform publish status and history, retry, and token refresh/reconnect.

## v1.3+: Phase 4
- Character library with reference portraits and better visual consistency.
- Cross-fade transitions, per-scene duration trimming, more music.
- Scheduling and analytics where official APIs allow.
- Backup and restore of projects (zip export/import).
- More providers (Anthropic Claude, other TTS with natural Bangla) and TikTok when official API access allows.
- An Android foreground service for long renders on aggressive battery-saver phones.
