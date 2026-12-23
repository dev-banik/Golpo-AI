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

