# Common Mistakes

Check only issues relevant to the change:

- Oversized downloads or incorrect responsive candidates: inspect the resource actually selected at each target viewport.
- Lazy-loaded LCP image, excessive high-priority images, or late discovery: inspect the loading waterfall.
- Missing dimensions or wrong aspect ratio: check layout shifts and cropping.
- Blurry screenshot text, compression artifacts, or lost transparency: compare at final display size.
- Missing or keyword-stuffed alternative text; essential information available only inside an image: check accessibility.
- Broken, authenticated, blocked, or expired preview URLs; duplicate metadata or stale cached previews: inspect responses and the target preview.
- Sensitive data in screenshots, untrusted SVG markup, or overwritten originals: use sanitized inputs and preserve editable sources.
- Autoplay with sound, missing `playsinline`, missing controls, or no way to pause moving or playing media: check playback in each target client.
- Missing captions, transcripts, or audio description; a single proprietary format without fallback; one huge video file instead of adaptive streaming: check the media references.
- Location or device metadata left in published photos and recordings: strip it before publishing.
- Stale platform dimensions, unreadable banner text, or stretched variants: verify current requirements and inspect each export.
