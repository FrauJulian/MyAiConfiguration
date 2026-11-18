---
name: media
description: Use when integrating, optimizing, or reviewing images, screenshots, video, or audio in an app or site, including formats, responsive delivery, captions and transcripts, playback, social previews, and media SEO.
---

# Media Assets

Use the project's existing assets, components, players, and media pipeline. Ask only for missing information that affects the result.

When this work belongs to a UI design or build task, follow the roles in `plugin-workflow`'s UI section: prepare media inside Impeccable's visual world.

## Workflow

1. Inspect the source media and its placement: display size, responsive layout, duration, whether it carries meaning or is decorative, and the supported clients. Apply `technical-research` when format support, codec support, or framework behavior needs verification.
2. Choose the format for the media type and target clients (see the focused references). Avoid unnecessary conversions, new dependencies, and new hosting or streaming services without approval.
3. Resize, transcode, and compress for actual display sizes, pixel densities, and bitrates. Preserve originals, write outputs separately, and compare file size and quality before replacing references.
4. Deliver through the existing component, player, or pipeline. Reserve layout space, load only what the first view needs, and never delay critical visible content.
5. Make media accessible: meaningful alternative text for informative images and empty alternative text for decorative ones; captions for prerecorded video with speech; a transcript for audio-only content; audio description or a text alternative when video carries information the audio does not; and user controls for any audio that plays.
6. Protect people and rights: remove sensitive data from screenshots and recordings, strip location and device metadata from published files, use only media the project may use, and handle untrusted uploads, SVGs, and media files through the project's validation and sanitization boundary.
7. Verify paths, dimensions, aspect ratio, playback in the target clients, captions, and rendering at relevant viewport sizes. For link previews, check the metadata and that the preview URL is reachable by the intended consumer.

Report changed assets, measured size or bitrate savings, and any playback, accessibility, or compatibility checks not performed.

## Focused references

Load only the reference matching the task:

- [Image optimization](references/image-optimization.md): formats, responsive delivery, loading priority, and image SEO.
- [Video](references/video.md): containers and codecs, autoplay rules, loading, posters, captions, and streaming.
- [Audio](references/audio.md): formats, playback controls, transcripts, and desktop or mobile playback.
- [OG and social previews](references/og-social-preview-images.md): Open Graph metadata, image tags, and preview validation.
- [Marketing media workflows](references/marketing-media-workflows.md): product screenshots, demo videos, heroes, banners, and templates.
- [Design tools](references/design-tools.md): selecting existing design, screenshot, recording, and export tools.
- [Common mistakes](references/common-mistakes.md): final checks when delivering or reviewing media changes.
