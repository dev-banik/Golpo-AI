# API setup

GolpoAI needs at least **one story-writing AI key**. Picture and voice providers are optional: without a picture AI the app makes text-card videos, and the phone's own voice works offline.

A family helper enters keys once in **সেটিংস → উন্নত (Advanced) → AI সেবা**.
Keys are stored encrypted with an Android Keystore-backed key. They are never shown again in plain text and are never written to the database or logs.

> Pricing and limits change often. The figures below were checked against official docs on **2026-12-23**. Re-check before relying on them.

## Recommended free starting setup

| Purpose | Provider | Cost | Key needed |
|---|---|---|---|
| Story writing | **Google Gemini API**, `gemini-3.5-flash-lite` | Free tier (per-project rate limits, shown in AI Studio) | Gemini API key |
| Pictures | **Cloudflare Workers AI**, FLUX.2 [klein] 4B (character references) | 10,000 free "neurons"/day ≈ 90 pictures/day | Account ID + API token |
| Voice | **Phone voice** (Android TTS) | Free, offline | none |
| Voice (optional) | Gemini TTS `gemini-3.8-flash-tts` | Free tier, lists Bangla | same Gemini key |

## 1. Google Gemini (story writing, and optionally voice and pictures)

1. Open <https://aistudio.google.com> and sign in with a Google account.
2. Click **Get API key → Create API key**.
3. In GolpoAI open **Advanced → গল্প লেখার AI → Google Gemini**, paste the key, then tap **পরীক্ষা করুন** (Test).

Notes:
- Free-tier rate limits apply per Google Cloud project, not per key. The exact numbers are shown in AI Studio.
- The app calls the documented `models/{model}:generateContent` REST endpoint. Google now labels it "legacy" in favour of the Interactions API, but it is still supported. You can change the model name in the provider settings.
- A **Google AI Pro/Ultra or Flow subscription does not give API access.** API usage is billed separately.
- Gemini **image** models are paid (about $0.034 per image). Gemini Omni Flash **video** is paid (about $0.07 per second at 720p). The Veo preview models were shut down in the Gemini API on 2026-10-22.

## 2. Cloudflare Workers AI (scene pictures, free daily quota)

1. Create a free account at <https://dash.cloudflare.com>.
2. Copy your **Account ID** (right sidebar on the Workers & Pages overview).
3. Go to **My Profile → API Tokens → Create Token** and use the **Workers AI** template (permission: Workers AI: Read/Edit).
4. In GolpoAI, under **ছবি আঁকার AI → Cloudflare**, enter the Account ID and token, then tap Test.

The default model is `@cf/black-forest-labs/flux-2-klein-4b`. It accepts up to four reference images, which GolpoAI uses for character portraits so faces and clothes stay the same across scenes.

Pricing per the Cloudflare docs (verified 2026-12-23): 26.05 neurons per 512×512 output tile plus 5.37 per reference-image tile. The free amount is 10,000 neurons per day, reset at 00:00 UTC (06:00 in Bangladesh). The app requests 576×1024 for 9:16 (4 tiles), so with references each picture costs about 110 neurons, about 90 pictures a day.

A 1-minute video uses roughly 15–25 pictures: 2–3 character portraits, one picture per scene, and up to two extra shots per scene. When the day's amount runs out, the remaining extra shots are made by cropping the scene's first picture. Scenes with no picture at all become text cards.

To spend less, set the model field to `@cf/black-forest-labs/flux-1-schnell`. It is cheaper, but it gives square pictures and no character references.

## 3. Pollinations (pictures, alternative)

`gen.pollinations.ai` now needs a free key from <https://enter.pollinations.ai>. The exact free limits are not officially documented (unverified).

## 4. OpenAI-compatible text providers (backup story writer)

Works with any `/chat/completions` API:

| Service | Base URL | Example model | Free tier |
|---|---|---|---|
| Groq | `https://api.groq.com/openai/v1` | `openai/gpt-oss-120b` | Yes, rate-limited |
| OpenRouter | `https://openrouter.ai/api/v1` | any `…:free` model | 50 req/day (1000 after $10 lifetime credit) |

## 5. Bangla voice on the phone

Android's Google Text-to-Speech engine usually includes Bangla (bn-BD / bn-IN), but the voice data may need downloading:
**Phone Settings → System → Languages → Text-to-speech output → Google → Install voice data → বাংলা**.
If no Bangla voice exists, the app says so. You can then use Gemini TTS or record your own voice per scene.

## 6. Speech recognition (voice input)

Voice input uses the phone's speech service (usually Google). Bangla recognition is available on most phones with the Google app installed. If it isn't available, the app shows a message and typing always works.

## 7. Social publishing (Phase 3, not yet active)

v1.0 does **not** upload directly. Use **শেয়ার করুন** (Share) to post through the YouTube, Facebook or Instagram apps, then mark the video as published. What direct publishing will need:

### YouTube (Data API v3)
- A Google Cloud project with **YouTube Data API v3** enabled.
- An OAuth consent screen. Add the user as a test user, or publish it "In production" to avoid refresh tokens expiring after 7 days.
- An **Android OAuth client** with package `com.golpoai.app` and this release certificate SHA-1:
  `DA:A0:84:44:E3:37:5E:B1:EA:D6:4C:70:9C:91:B7:7E:48:16:61:47`
- Scope `https://www.googleapis.com/auth/youtube.upload`. `videos.insert` uses the "Video Uploads" quota bucket (default 100 uploads per day).
- Since 2026-11-02, uploads from unverified projects are no longer forced to private. The app will always set `privacyStatus` explicitly, and will set `paidProductPlacementDetails.hasPaidProductPlacement` as required since 2026-11-16.
- No backend is needed.

### Facebook Page (Graph API)
- A Meta developer app. The user must be an app **admin, developer or tester**. In Development mode, role holders can grant permissions without App Review.
- Permissions: `pages_show_list`, `pages_read_engagement`, `pages_manage_posts`. Publishing uses the Reels Publishing API (`/{page-id}/video_reels`).

### Instagram (Professional accounts only)
- Requires an Instagram Business or Creator account.
- The Content Publishing API needs the video at a **public URL** (`video_url`), so it needs hosting.
  Alternative: resumable upload via `rupload.facebook.com`, which is only for **Facebook Login for Business** apps.
- Limit: about 100 API posts per 24 h. Check it at runtime with `content_publishing_limit`.
- This is the one integration that will likely need the small ASP.NET Core backend described in [ARCHITECTURE.md](ARCHITECTURE.md).

Personal Instagram accounts **cannot** be published to through the API.

## Which external services receive what

| Data | Sent to |
|---|---|
| Your idea text, options, story memory | The chosen story-writing AI |
| Scene picture descriptions (English) | The chosen picture AI |
| Narration text | Gemini TTS, only if selected (the phone voice is offline) |
| Voice input audio | The phone's speech recognition service |
| Videos, scripts, recordings, projects | **Nowhere.** They stay on the phone unless you share them |
