# Troubleshooting: everything we hit, and the fix

### A camera never pops up, the others do (SecuritySpy)
The camera's **Actions → Run script** field in SecuritySpy was empty. It fails silently.
Fill it in (see the SecuritySpy adapter README). It was not curl, the path or permissions.

### "PLAYBACK FAILED / ERROR_CODE_UNSPECIFIED" with a correct-looking URL
The RTSP password contained `@`. Percent-encoding it (`%40`) does **not** help: the TV
player passes the encoded text to the camera literally, so authentication fails. Use a
camera password without `@` (and ideally without other URL-special characters).

### The stream plays in VLC but not in the popup
The QuickBars player (Android Media3) needs the camera's RTSP SDP to include an
`a=fmtp` line. Some cameras (we hit it on Foscam) leave it out, so the stream never
starts on the TV. Fix: let your NVR re-serve the camera and point the popup at that.
For SecuritySpy:
`rtsp://USER:PASS@NVR_HOST:<web port>/++stream?cameraNum=<N>&codec=h264`

### Popups time out or stutter, HA logs "Error handling request" from the TVs
Showing an HA `camera.*` entity makes HA proxy/transcode the feed for **every TV, every
popup**. On weak Wi-Fi cameras and a small HA box that timed out. Fix: give every camera
an `rtsp_url` (direct or via the NVR) so the TV pulls the stream itself. That's why the
core package is RTSP-only.

### One camera, many TVs, and the camera chokes
Cheap cameras (Tapo, for example) struggle serving several RTSP clients at once. Use the
NVR restream: the camera serves one stream to the NVR, the NVR fans it out to the TVs.

### Doorbell substream suddenly "Invalid data found when processing input"
Seen on an Amcrest AD110: the substream config was silently corrupted (its
`Video.Profile` field was missing). Setting the field and power-cycling did not fix it;
a factory reset did. If a stream that used to work breaks, probe it with ffmpeg before
blaming the popup.

### Popup appears on the wrong TV / every TV
Check the app IDs: one per TV, set in that TV's `tvs` entry.

### The video I'm watching pauses when the popup appears
Some apps pause when another window takes focus. That's app behavior, not this project.
Reported by other QuickBars users for apps like SmartTube and TiviMate.
