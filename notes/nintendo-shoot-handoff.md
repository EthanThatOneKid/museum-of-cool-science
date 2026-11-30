# Nintendo wing shoot: handoff

Written 2026-11-21, about 20:35 local. Read this first when resuming. The running log of clips is
[`nintendo-shoot-log.md`](nintendo-shoot-log.md).

## Where we left off

- **Clip 1 recorded, not yet reviewed.** DS Lite (limited edition Dialga & Palkia), closed, face up, Round 1.
  File `A001_11212016_C002.mov` is on the iPhone (3840x2160, 60 fps, H.265, 39.3 s, 261 MB). It has not been copied to
  this PC or inspected. The turntable battery died around this time, so the rotation may have slowed or stalled.
  **Check whether it completed a full, even 360° before trusting it.** If not, re-shoot clip 1.
- **Test clip reviewed and good:** `A001_11211958_C001.mov` (7.75 s). Sharp near and far at 1:1, no motion blur, no
  audio, backdrop bright but unclipped (0.1% of pixels >= 250), blacks not crushed. It was spun at ~45 deg/s; the real
  take should be ~12 deg/s.
- **The console is flipped face down on the turntable** for clip 2 (closed, face down). Not recorded yet.
- **Turntable out of battery.** Charge it, use a wall adapter, or fall back to turning by hand (uneven speed shows up in
  the splat).
- Frame extraction, COLMAP and splat training have not been started.

## Next steps, in order

1. Get the turntable working again.
2. Copy `A001_11212016_C002.mov` from the phone to this PC (Downloads). Review it: full turn? even speed? sharp?
   Record the result in the log. Re-shoot clip 1 if needed.
3. Clip 2, closed face down: re-center the console on the platter, tap the center of the lid **once** to autofocus,
   wait ~5 s, then record one slow 360° in ~30 s. Log it.
4. Clip 3, open face up. An open DS Lite is taller, so re-check framing at the 2x lens and refocus on the middle of the
   lid. The log row for it does not exist yet.
5. A ports still of the edge (card slot, charger, headphone jack). Not a video pass.
6. Round 2 (move the phone once, ~0-15 deg): upright items (cartridges, pennies, slabs).

## Shot plan (decided this session)

Batch by camera angle so the phone moves once, instead of the plans' single two-orbit clip.

- **Round 1, ~30 deg elevation, flat consoles:** closed face up, closed face down, open face up. One 30 s orbit each.
  The flip changes the console relative to the mat, so each pass is its own model; do not expect COLMAP to merge them.
- **Round 2, ~0-15 deg, upright items:** cartridges (clamp), pennies (rod, 45 s, cross-polarized), slabbed cards.
- Source plans (in Downloads, not in the repo): "Nintendo & Pressed Penny Archival Photography & 3D Gaussian Splatting
  Guide.md" and "Documenting the Nintendo Wing Museum.md".

## Physical setup (taped, do not move)

- iPhone 16 Pro on a tripod, **landscape**, as close to the lightbox as the tripod allows, on the **2x lens (48 mm)**
  because it could not get closer. Pitch read **34.1 deg**, roll **-92.7 deg** (motion sensor, radians converted).
- Tape marks on tripod feet, turntable position and center-column height. Lightbox LEDs at 100%.
- Console fills about half the frame height, centered on the platter. Plan distance was 10-14 in.
- Focus is set per item by tapping the center of the lid once (one-shot autofocus, then held). Values seen: 0.514 and
  0.569 (earlier), 0.549 at clip 1. Refocus for every new item and every new pose.

## Camera settings (all verified by reading them back)

| Setting | Value | How set |
|---|---|---|
| Lens | 2x, id `LensWASecondary`, 48 mm | API |
| Record size | 3840x2160, 60 fps, H.265 (HEVC High) | API reports it; with the 24 mm lens it had read 1214x2160 |
| Shutter | 1/500 | API |
| ISO | 100 (raise to 200 if the console is too dark; do not slow the shutter) | API |
| Auto exposure | Off | API |
| White balance / tint | 5500 K / 0 | API |
| Optical stabilization | Off | API |
| Audio | Both channels input `None`, no audio track recorded | API |
| Lens correction | On | **By hand in the app, not in the API** |
| Stabilization mode (Off/Standard/Cinematic/Extreme) | Off | **By hand in the app**. Not confirmed it maps to the API flag. |
| Dynamic range | Video (Rec.709) | already set |

## Gotchas learned

- **The remote HTTP server drops.** It accepts TCP and then goes silent when the app is backgrounded or the screen
  sleeps. Keep Blackmagic Camera in the foreground, set Auto-Lock to Never. Toggling Settings > Network Access >
  HTTP Server off/on recovers it. Port 4444, self-signed cert, so use `curl -k`.
- **Exposure reverts to auto** after the server reconnects and after tapping the screen to autofocus (seen shutter
  1/2105 and 1/1934, ISO 65-66). After either, wait ~5 s (the guard restores it) and check the HUD shows 1/500, ISO 100.
- **The tilt read (`/camera/motionSensor/euler`) is flaky.** It returned empty at record time on both recordings. Retry
  a few times before recording.
- **The API cannot show or download images or video.** No preview or snapshot route. `/clips` lists metadata only.
  Get footage to the PC by hand (iOS share sheet, Taildrop over Tailscale, iCloud, or USB). AirDrop does not work with
  Windows.
- **Livestream is not a preview.** Its default destination is Blackmagic Cloud; it would send video off the network.
  Do not start it.
- The phone's address (`<phone-ip>` below) comes from DHCP and may change. Tailscale is on both devices as a fallback.
- Fixed `f/1.78` on the iPhone, so depth of field is shallow. Focus on the **middle** of the lid, not the front.
- A dotted row of LED-strip glints along the lid bevel, a small orange spot on the console's front-left edge, and static
  lightbox seams at the top corners are normal and not worth fixing.

## API cheat sheet

Base `https://<phone-ip>:4444/control/api/v1`. OpenAPI specs are on the phone at
`/control/documentation.html` (re-download them; they are not stored here).

- Read: `video/iso`, `video/shutter`, `video/autoExposure`, `video/whiteBalance`, `video/whiteBalanceTint`,
  `lens/focus`, `lens/focus/autoFocus`, `lens/opticalImageStabilization`, `lens/cameras/active`,
  `system/format`, `audio/channel/{0,1}/input`, `transports/0/record`, `clips`, `camera/motionSensor/euler`.
- Write (PUT, JSON): `{"iso":100}`, `{"shutterSpeed":500}`, `{"mode":"Off"}` (autoExposure),
  `{"whiteBalance":5500}`, `{"whiteBalanceTint":0}`, `{"enabled":false}` (autoFocus and OIS),
  `{"input":"None"}` (audio), `{"id":"LensWASecondary"}` (lens/cameras/active), `{"normalised":0.55}` (lens/focus).
- Record: `POST transports/0/record` to start, `POST transports/0/stop` to stop. (PUT on record is deprecated.)
- Pitch in degrees = euler pitch (radians) x 57.29578.

## Helper scripts (this repo, `notes/tools/`)

Both need `HOST` set to the phone's address. They write their logs and snapshots to `~/.bm-camera/` (override with
`BM_STATE_DIR`), not into the repo.

- `bm-apply.sh`: waits for the camera, snapshots the current values, sets ISO 100, tint 0, autofocus off (and others
  if they differ), then prints a verification and the supported record sizes. Idempotent. Never records.
- `bm-guard.sh`: every 3 s restores shutter, ISO, WB, tint, auto exposure, OIS and audio if they drift. It only logs
  autofocus changes (restoring it can interrupt a tap-to-focus), never touches focus or `/transports`, and skips
  restoring while recording. Pause with a `bm-guard.pause` file in the state dir, stop with `bm-guard.stop`. Auto-exits
  after 4 h. Run it with `HOST=<phone-ip> nohup bash notes/tools/bm-guard.sh &`.
- **The guard that was running this session was started from a temp copy and will end by itself around 23:24 on
  2026-11-21. It does not survive a reboot.** Restart it when you resume.

## Recording routine used

1. Read ISO, shutter, auto exposure, WB, tint, lens and record state. Abort if anything is off.
2. `POST` record, tell the user to start turning, poll every ~6 s, `POST` stop at ~36 s (the polling overhead made it
   39 s). Then read `/clips` and log the new file.

## After shooting: frame extraction

Per the plan: `ffmpeg -i input.mov -r 2 -q:v 1 splat_frames/frame_%04d.png` (about 60 frames per 30 s orbit; trim the
extra seconds at each end). Then COLMAP (SIFT, sequential or exhaustive matching), then splat training (Postshot, Luma or
the reference `gaussian-splatting` pipeline; 7k iterations for preview, 30k for production, SH degree 3).
Footage is not copied into this repo.

## Open questions

- Is clip 1 usable after the turntable battery died?
- Does the app's stabilization mode really read Off? Is lens correction on? (Cannot be read from the API.)
- Open DS Lite framing at 2x: does it stay in frame, and is a 24 mm lens needed for it?
