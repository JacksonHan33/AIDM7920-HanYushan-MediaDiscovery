# Mood Harbour — actual phone evidence

Capture source: the student's supplied ZIP, screenshots on 2026-12-11; reviewed 2026-12-12 (Hong Kong). These are genuine phone captures, not generated design mockups. The eight screenshots are copied unchanged; manifest records the original names, dimensions and hashes.

- `01-launch.png`: native logo/wordmark opening screen (a still does not prove animation timing).
- `02-film-filter.png`: readable light filter sheet with applied draft controls.
- `03-filtered-films.png`: filtered results, source notes and a saved favorite.
- `04-cafe-empty.png` / `05-cafe-complete.png`: café at 0/23 and 23/23 placed items.
- `06-scene-gallery.png`: scene selection and readable scene descriptions.
- `07-seaside-complete.png`: seaside at 22/22 placed items.
- `08-flower-shop-complete.png`: flower shop at 18/18 placed items.

The original history screenshot includes personal self-reported mood/stress and remains local. The 132.50-second recording also includes personal check-in information and remains under ignored `raw/`, rather than being published in full without review. Neither the ZIP nor the original recording was modified.

Video inspection: software decoding succeeded. Twelve frames sampled at approximately 11-second intervals show home, a paused breathing activity, filter controls, film browsing/favorites, a TMDB watch page and seaside placement progress. This is sampled visual review, not a complete frame-by-frame task audit. It does not independently demonstrate every checklist item, a full 60-second breathing save, or background-reset behavior.

Audio: the video has one audio track, but full decoding to mono 8kHz PCM produced 1,060,000 zero-valued samples. Treat it as a **silent interface demonstration**. The student separately confirmed that BGM is audible in the running phone app. Record that as user-reported listening evidence, not as sound captured by this video.

`raw/` is ignored by Git and must not be force-added. The public excerpt documented below excludes the personal segments. Automated checks and developer/student use are not evidence of clinical effectiveness or a multi-participant user study.

## Public demonstration excerpt

`Mood-Harbour-Demo.mp4` is a 90-second silent contiguous excerpt of the real supplied recording (original 36–126s), resized to 590×1278 at 30 fps. Personal check-in/history screens at both ends are excluded; no replacement interaction, artificial sound or speed change is added. `demo-manifest.json` records the exact interval/hash. It shows film filters/favorites/details, the source-page transition and seaside placement, ending before the personal-history page. BGM is user-confirmed separately, not audible in this clip.
