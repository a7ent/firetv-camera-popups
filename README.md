# Fire TV Camera Popups

**Motion at the door → the camera pops up over whatever you're watching on your Fire TV.**

![A camera popup in the corner of a Fire TV while a movie plays](docs/images/firetv-popup-real.jpg)
<sub>A real Fire TV screenshot (<i>Big Buck Bunny</i> playing, © Blender Foundation,
<a href="https://peach.blender.org/">peach.blender.org</a>, CC BY 3.0) with an illustrated
camera feed; no real camera views are published. The popup's exact look comes from the QuickBars app.</sub>

Live RTSP picture-in-picture in the corner of the screen, on every Fire TV you choose,
for 30 seconds, then it gets out of the way. Netflix, Prime Video, YouTube, Kodi, the home
screen: it doesn't matter what's playing.

Built with [Home Assistant](https://www.home-assistant.io/) and the
[QuickBars for Home Assistant](https://github.com/Trooped/QuickBars) TV app by Trooped,
which does the actual on-screen popup. This repo is the glue: a tested, data-driven
setup for multiple cameras × multiple Fire TVs, plus everything we learned getting it to
work reliably on Fire TV Sticks.

## Yes, it works on Fire TV, with one fix
QuickBars is made for Android TV / Google TV. On Amazon Fire TV it runs fine, **but Fire OS
won't let you grant the two permissions it needs** ("Display over other apps" and its
Accessibility service): the Settings screens hide them for sideloaded apps. We worked out
how to grant them over ADB, and **[the installer](installer/install-quickbars-firetv.sh)
does it in one command**:

```bash
./installer/install-quickbars-firetv.sh <fire-tv-ip> quickbars.apk
```
Details and the manual commands: [docs/fire-tv-setup.md](docs/fire-tv-setup.md).

## How it works

![One motion event pops the camera up on every Fire TV that lists it](docs/images/multi-tv.svg)

```
 motion source ──(trigger adapter)──▶ input_boolean.motion_<camera> ──▶ core automation
 (NVR, camera,                          (on for 30 s)                    │
  HA sensor...)                                                          ▼
                                     quickbars.open event ──▶ QuickBars app on each Fire TV
                                     (one per TV that lists          plays the camera's RTSP
                                      this camera)                   stream as a PiP overlay
```

- **Core** (`packages/firetv_camera_popups.yaml`): one automation for all cameras and TVs.
  You describe cameras (`cams`: RTSP URL + title) and TVs (`tvs`: QuickBars app ID + which
  cameras it shows). Adding a camera or a TV means adding a few lines of data.
- **Trigger adapters** (`triggers/`): anything that turns on `input_boolean.motion_<camera>`.
  Use the one that matches your gear, or write one for your brand.

| Adapter | Motion source | Status |
|---|---|---|
| [securityspy-webhook](triggers/securityspy-webhook/) | SecuritySpy NVR motion → HA webhook | ✅ Tested (Foscam, Tapo, Amcrest cameras) |
| [ha-motion-sensor](triggers/ha-motion-sensor/) | Any HA motion `binary_sensor` (Frigate, UniFi Protect, Reolink...) | ⚠️ Untested: please report |
| *yours?* | Blue Iris, Synology, Scrypted, doorbell press... | [Contribute an adapter](CONTRIBUTING.md) |

## Quick start
1. **Fire TV:** run the [installer](installer/) on each TV, connect QuickBars to Home
   Assistant, note each TV's app ID → [docs/fire-tv-setup.md](docs/fire-tv-setup.md)
2. **Home Assistant:** enable packages in `configuration.yaml`:
   ```yaml
   homeassistant:
     packages: !include_dir_named packages
   ```
3. Copy `packages/firetv_camera_popups.yaml` into `<config>/packages/` and edit the
   `input_boolean`, `triggers`, `cams` and `tvs` sections for your cameras and TVs.
4. Add your RTSP URLs and app IDs to `secrets.yaml` (template: `secrets.example.yaml`).
5. Add a trigger adapter from `triggers/` for each camera.
6. Restart HA, then test by turning a motion helper on by hand (Developer tools → States,
   or the helper's toggle). The camera should pop up on every TV that lists it.

Prefer the automation UI editor? See [examples/ui-automation.yaml](examples/ui-automation.yaml).

## Popup settings
Set per event in the core automation: `position: top_right`, `size_px: 640×360`,
`auto_hide: 30` seconds, title on, no toast, audio muted, RTSP over TCP with `balanced`
latency. Change them to taste.

## Read this before you debug for hours
[docs/troubleshooting.md](docs/troubleshooting.md) has every problem we hit and the fix:
passwords with `@` in them, cameras whose RTSP the TV refuses, popups that time out on
weak Wi-Fi, and the silent SecuritySpy setting.

## Credits
- [QuickBars for Home Assistant](https://github.com/Trooped/QuickBars) by Trooped: the TV
  app that makes this possible. Go star it. This project started from his
  [camera blueprint](https://github.com/Trooped/quickbars-blueprints) and grew into a
  multi-camera, multi-TV setup.
- Not affiliated with Amazon, SecuritySpy, or any camera brand.

## License
MIT
