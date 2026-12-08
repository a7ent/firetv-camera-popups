# Fire TV setup

## 1. Install QuickBars
Fire TV has no Google Play Store, so the QuickBars app is sideloaded. Use the download
link from the official [QuickBars repo / docs](https://github.com/Trooped/QuickBars) and
install it with an app like Downloader (Settings → My Fire TV → Developer options →
allow installs from that app).

## 2. Permissions
QuickBars needs **Display over other apps** (to draw the popup on top of whatever is
playing) and **Accessibility** (for its remote-button features). Grant both when it asks.

## 3. Connect it to Home Assistant
Follow the QuickBars app's own setup to connect it to your Home Assistant instance.
Once connected, the app listens for `quickbars.open` events. That's all this project
needs. (A QuickBars HACS integration also exists. Our setup works without it.)

## 4. Note the app ID of each TV
Each QuickBars install has its own **app ID** (8 characters). The `quickbars.open` event's
`id` field picks which TV shows the popup. It's **per TV, not per camera**: every camera
sent to the same TV uses the same ID. Put each TV's ID in `secrets.yaml` and in that TV's
entry in `tvs`.

## 5. Test
Turn a motion helper on by hand. If nothing appears, see [troubleshooting](troubleshooting.md).

## Notes from our fleet
- We run this on several Fire TV Sticks on Fire OS 8 (32-bit sticks included).
- One of our sticks only played popups reliably with `software_decoder: true`; the others
  use `false`. It's a per-TV setting in `tvs`, so try flipping it for a TV that misbehaves.
- Low-memory sticks: if the Fire TV is starved for RAM (lots of background apps), popups
  get slow along with everything else. Freeing memory helps.
