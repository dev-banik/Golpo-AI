## [1.2.1] - 2026-12-23 (Fix: never fall back to a paid service)

### Fixes
- When the chosen picture service (Cloudflare) was not connected, the app quietly fell back to **Google Gemini Image**. That service shows as connected because it shares the Gemini key, but it is paid. On a free-tier key Google refuses it, and the app showed a misleading "today's free pictures are used up" message. On a key with billing it could have charged money without the user choosing it.
- Automatic fallback now only uses free services. A paid service is used only when the user selects it as active. If no free picture service is connected, animation mode shows "connect a picture service (Cloudflare)".

