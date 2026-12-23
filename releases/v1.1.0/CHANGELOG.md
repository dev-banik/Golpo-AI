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

