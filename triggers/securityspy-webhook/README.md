# Trigger: SecuritySpy webhook  — status: TESTED

SecuritySpy does the motion detection (so it works for cameras whose Home Assistant
integration only exposes a "motion detection on/off" switch, which is most of them).
On motion it runs `curl` against a Home Assistant webhook, which turns the camera's
motion helper on for 30 seconds.

## Setup
1. Add `securityspy_webhook.yaml` blocks to your package, one per camera. Use a long
   random `webhook_id` per camera.
2. In SecuritySpy: **Camera Settings → (camera) → Actions** → enable motion actions and
   put this in the **Run script** command field:
   ```
   /usr/bin/curl -s http://HA_HOST:8123/api/webhook/YOUR_WEBHOOK_ID
   ```
3. Test without waiting for motion — run the same curl from a terminal. The popup
   should appear on every TV that lists the camera.

## Gotcha that cost us an evening
If one camera never pops up while the others do, check that its **Run script field is
actually filled in**. A blank field fails silently — it is not a curl, path or
permission problem.

## Bonus: use SecuritySpy as the video source too
SecuritySpy re-serves every camera as RTSP:
`rtsp://USER:PASS@NVR_HOST:<web port>/++stream?cameraNum=<N>&codec=h264`
(HTTP/web server must stay enabled.) This fixed cameras whose own RTSP stream Fire TV
could not play, and means each camera is pulled once by the NVR instead of once per TV.
