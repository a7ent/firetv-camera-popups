# Fire TV setup

QuickBars is built for Android TV / Google TV. It runs fine on Amazon Fire TV, **but Fire OS
blocks the two permissions it needs, and the Fire TV Settings menus can't grant them** for
an app that didn't come from the Amazon Appstore. This was the hardest part of the whole
project to figure out. The installer in this repo does it for you over ADB.

## What Fire OS gets in the way of

| QuickBars needs | Why | What Fire OS does | Fix (what the installer runs) |
|---|---|---|---|
| **Display over other apps** (`SYSTEM_ALERT_WINDOW`) | To draw the camera popup on top of whatever is playing | Hides the toggle for sideloaded apps | `appops set <pkg> SYSTEM_ALERT_WINDOW allow` |
| **Accessibility service** | For QuickBars' remote-button features | Accessibility screen often doesn't list sideloaded apps | adds the service to `settings secure enabled_accessibility_services` + `accessibility_enabled 1` |
| Launching it from ADB | Testing / automation | It's a TV-only app (`LEANBACK_LAUNCHER`), so `monkey -c LAUNCHER` finds nothing | `am start -n <pkg>/dev.trooped.tvquickbars.ui.SplashActivity` |

On the Fire TV home screen the app shows up normally in **Your Apps**. Only the permissions
need the workaround.

## 1. Turn on ADB debugging on the Fire TV
1. **Settings → My Fire TV → About** → click the device name **7 times** until it says you're
   a developer (newer Fire OS hides Developer options until you do this).
2. **Settings → My Fire TV → Developer options → ADB debugging → ON**.
3. Find the TV's IP: **Settings → My Fire TV → About → Network**.

## 2. Get the QuickBars APK
Fire TV has no Google Play Store, so the app is sideloaded. Get it from the official
project: <https://github.com/Trooped/QuickBars>. This repo does not redistribute it.

> **32-bit sticks:** many Fire TV Sticks are 32-bit only (`armeabi-v7a`). An APK built only
> for 64-bit (`arm64-v8a`) installs and then crashes. Make sure the APK includes
> `armeabi-v7a`. Check your stick with `adb shell getprop ro.product.cpu.abilist`.

## 3. Run the installer
On a Mac or Linux machine on the same network, with `adb` installed
(Android platform-tools; on a Mac: `brew install --cask android-platform-tools`):

```bash
cd installer
./install-quickbars-firetv.sh 192.168.0.50 ~/Downloads/quickbars.apk
```

The first time, the TV shows **"Allow USB debugging?"**. Tick *Always allow from this
computer*, accept, and run the command again if it timed out.

Already have QuickBars installed? Just fix the permissions:
```bash
./install-quickbars-firetv.sh 192.168.0.50 --skip-install
```
Add `--no-launch` to either one so the app doesn't open on the TV at the end.

The installer is safe to re-run: it checks each permission first, only changes what's
missing, keeps any other accessibility services you have on, and finishes with `[DONE]`
or a `[WARN]` telling you what to look at.

### No Mac/Linux? Run the same commands by hand
Windows users can install platform-tools and run these from a command prompt (replace the IP;
use `dev.trooped.tvquickbars.debug` if you built the app yourself):
```
adb connect 192.168.0.50:5555
adb shell appops set dev.trooped.tvquickbars SYSTEM_ALERT_WINDOW allow
adb shell settings put secure enabled_accessibility_services dev.trooped.tvquickbars/dev.trooped.tvquickbars.services.QuickBarService
adb shell settings put secure accessibility_enabled 1
adb shell am start -n dev.trooped.tvquickbars/dev.trooped.tvquickbars.ui.SplashActivity
```
(The `enabled_accessibility_services` line **replaces** the list. If you already use another
accessibility app on that TV, run `adb shell settings get secure enabled_accessibility_services`
first and append QuickBars with a `:` separator. The installer does this for you.)

## 4. Connect QuickBars to Home Assistant
On the TV, open QuickBars and connect it to your Home Assistant instance (its onboarding
asks for your HA address and a **long-lived access token**: HA → your profile → Security →
Long-lived access tokens). Once connected, the app listens for `quickbars.open` events.
That's all this project needs. (A QuickBars HACS integration also exists. Our setup works
without it.)

## 5. Note the TV's App ID
Each QuickBars install has its own **App ID** (8 characters, shown in QuickBars' settings).
The `quickbars.open` event's `id` field picks which TV shows the popup. It's **per TV, not
per camera**. Put it in `secrets.yaml` and in that TV's entry in `tvs`.

## 6. Test
Turn a camera's motion helper on by hand in HA. The popup should appear within a couple of
seconds. If not, see [troubleshooting](troubleshooting.md).

## Notes from our fleet
- Running daily on several Fire TV Sticks on Fire OS 8, all 32-bit.
- One stick only played popups reliably with `software_decoder: true`; the others use
  `false`. It's per TV in `tvs`, so flip it for a TV that shows a black or failed popup.
- QuickBars Plus purchases are made through Google Play Billing, which doesn't exist on
  Fire TV, so *Restore purchases* can't find a subscription bought on a Google TV device.
- A Fire TV that's starved for RAM gets slow at everything, popups included. Disabling
  Amazon's background bloat helps a lot.
