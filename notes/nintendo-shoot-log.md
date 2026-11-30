# Nintendo Museum shoot log

Camera: iPhone 16 Pro, Blackmagic Camera 3.5.300023 (via REST API on port 4444)

## Locked settings (2026-11-21)
3840x2160 (UHD) record size, 60 fps, HEVC High, shutter 1/500, ISO 100, WB 5500 K, tint 0,
auto exposure off, one-shot autofocus then held, optical stabilization off, 2x lens (48 mm), f/1.78.
Audio: both channels set to input "None" (no sound recorded).
Set by hand in the app: lens correction on, stabilization mode Off.
Note: exposure can revert to auto after the remote server reconnects and after tapping the screen to autofocus (seen: 1/2105 and 1/1934, ISO 65-66). Re-check the HUD shows 1/500, ISO 100 after either.

## Pitch notes
Pitch = `camera/motionSensor/euler` pitch converted from radians to degrees. Read before each clip.
How pitch maps to camera elevation is unconfirmed; compare readings with each other, not with a true angle.

## Plan
- Round 1: ~30 deg, flat consoles (closed face up / closed face down / open face up), one 30 s orbit each.
- Round 2: ~0-15 deg, upright items (cartridges, pennies, slabs).

## Clips

| # | Item | State | Round | Pitch (deg) | Roll (deg) | Focus | Length | Notes |
|---|------|-------|-------|-------------|------------|-------|--------|-------|
| 1 | DS Lite (limited edition Dialga & Palkia) | closed, face up | 1 | 34.1 (pre-shot) | -92.7 | 0.549 at record time (one-shot AF on lid center, then locked; tripod/turntable taped) | 39.3 s (2358 frames) | Recorded 20:16 as `A001_11212016_C002.mov`, 3840x2160 60 fps H.265, 261 MB. Shutter 1/500 and ISO 100 held at every 6 s check. Tilt read failed at record time (last good 34.1). Not yet reviewed. Turntable battery died around this time; check the rotation completed and stayed even, re-shoot if not. |
| T1 | DS Lite (limited edition Dialga & Palkia) | closed, face up (test) | 1 | 34.1 (last read; tilt read failed at record time) | -92.7 | 0.569 | 7.75 s (465 frames) | Test clip `A001_11211958_C001.mov`, 3840x2160 60 fps H.265, 52 MB. Shutter 1/500 and ISO 100 held every second of the recording. Reviewed: sharp near and far at 1:1, no motion blur (test spin ~45 deg/s, full turn in ~8 s), no audio track, backdrop bright but unclipped (0.1% of pixels >=250), blacks not crushed. Minor: LED-strip glints along the lid bevel, small orange spot on front-left edge, static lightbox seams at top corners. |
