# Contributing

The most useful contribution is a **trigger adapter** for your camera brand, NVR or
motion source.

## The one rule
The core package pops a camera up whenever `input_boolean.motion_<camera>` turns on.
An adapter is anything that turns that helper on (and off again). It must not touch the
core package, so adapters stay independent of each other.

## Adding an adapter
1. Copy `triggers/_template/` to `triggers/<your-source>/` (lowercase, dashes).
2. Add your YAML (`<your_source>.yaml`) and fill in the README.
3. Mark the status honestly: `TESTED (brand/model, HA version)` or `UNTESTED`.
4. Add a row to the adapter table in the main README.
5. **No secrets**: no real IPs, passwords, tokens, webhook IDs or QuickBars app IDs.
   Use placeholders like `CAMERA_IP` and `!secret`.

## Other welcome PRs
- Fire TV models you've confirmed working (and whether they needed `software_decoder`)
- Cameras whose RTSP does / doesn't play in QuickBars, and the workaround
- Fixes to the docs
- Installer reports: Fire TV model + Fire OS version where `installer/install-quickbars-firetv.sh`
  worked (or didn't)
