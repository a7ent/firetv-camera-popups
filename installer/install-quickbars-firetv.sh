#!/usr/bin/env bash
# install-quickbars-firetv.sh — set up QuickBars for Home Assistant on an Amazon Fire TV
#
# Fire OS blocks two permissions QuickBars needs, and its Settings screens can't grant
# them for sideloaded apps:
#   1. "Display over other apps" (SYSTEM_ALERT_WINDOW) — needed to draw the camera popup.
#      Fire OS hides this toggle for apps not installed from the Amazon Appstore.
#   2. QuickBars' Accessibility service — needed for its remote-button features.
#      Fire OS's Accessibility screen often doesn't list sideloaded apps at all.
# This script grants both over ADB, verifies them, and launches the app.
#
# USAGE:
#   ./install-quickbars-firetv.sh <fire-tv-ip> <quickbars.apk>      install + set up
#   ./install-quickbars-firetv.sh <fire-tv-ip> --skip-install       already installed: permissions only
#   add --no-launch to either form to skip opening the app at the end
#
# RUNS ON: macOS or Linux with `adb` (Android platform-tools) in PATH, same network as the TV.
#          Windows: use WSL, or run the adb commands by hand (see docs/fire-tv-setup.md).
# BEFORE:  on the Fire TV — Settings → My Fire TV → About → click the device name 7 times
#          to unlock Developer options, then Developer options → ADB debugging ON.
#          The first connection shows an "Allow USB debugging?" prompt on the TV: accept it
#          (tick "Always allow from this computer").
#
# Does NOT modify or redistribute QuickBars. Bring your own APK from the official project:
#   https://github.com/Trooped/QuickBars
# Safe to re-run: every step checks before it changes anything.

set -uo pipefail

usage() { sed -n '12,16p' "$0" | sed 's/^# \{0,1\}//'; exit "${1:-1}"; }

IP=""; APK=""; SKIP_INSTALL=0; LAUNCH=1
for a in "$@"; do
  case "$a" in
    --skip-install) SKIP_INSTALL=1 ;;
    --no-launch)    LAUNCH=0 ;;
    -h|--help)      usage 0 ;;
    -*)             echo "[ERROR] unknown option: $a"; usage ;;
    *) if [[ -z "$IP" ]]; then IP="$a"; elif [[ -z "$APK" ]]; then APK="$a"; else echo "[ERROR] too many arguments"; usage; fi ;;
  esac
done
[[ -z "$IP" ]] && { echo "[ERROR] missing Fire TV IP"; usage; }
if (( ! SKIP_INSTALL )); then
  [[ -z "$APK" ]] && { echo "[ERROR] missing APK path (or use --skip-install)"; usage; }
  [[ -f "$APK" ]] || { echo "[ERROR] APK not found: $APK"; exit 1; }
fi
command -v adb >/dev/null 2>&1 || { echo "[ERROR] adb not found — install Android platform-tools and put adb in PATH"; exit 1; }

DEV="$IP"; [[ "$DEV" == *:* ]] || DEV="$DEV:5555"
sh_() { adb -s "$DEV" shell "$@" </dev/null 2>&1 | tr -d '\r'; }
FAIL=0

echo "[INFO] Connecting to $DEV ..."
adb connect "$DEV" >/dev/null 2>&1 </dev/null; sleep 1
if [[ "$(adb -s "$DEV" get-state 2>/dev/null </dev/null)" != "device" ]]; then
  echo "[ERROR] Can't use $DEV. Check: right IP, ADB debugging ON, and accept the prompt on the TV screen, then re-run."
  exit 1
fi
echo "[OK]   connected — $(sh_ getprop ro.product.model), $(sh_ getprop ro.build.version.name)"

if (( ! SKIP_INSTALL )); then
  echo "[INFO] Installing $APK ..."
  OUT=$(adb -s "$DEV" install -r "$APK" 2>&1 </dev/null); echo "$OUT" | tail -2
  echo "$OUT" | grep -q "Success" || { echo "[ERROR] install failed (see above). A 32-bit Fire TV Stick needs an APK that includes armeabi-v7a."; exit 1; }
fi

# release build = dev.trooped.tvquickbars, debug/self-built = dev.trooped.tvquickbars.debug
PKG=$(sh_ pm list packages | grep -o 'dev\.trooped\.tvquickbars[a-z.]*' | head -1)
[[ -z "$PKG" ]] && { echo "[ERROR] QuickBars is not installed on this TV"; exit 1; }
echo "[OK]   package: $PKG"

echo "[INFO] Granting 'Display over other apps' ..."
if sh_ appops get "$PKG" SYSTEM_ALERT_WINDOW | grep -q allow; then
  echo "[OK]   already allowed"
else
  sh_ appops set "$PKG" SYSTEM_ALERT_WINDOW allow >/dev/null
  if sh_ appops get "$PKG" SYSTEM_ALERT_WINDOW | grep -q allow; then echo "[OK]   allowed"
  else echo "[WARN] could not grant SYSTEM_ALERT_WINDOW — popups will not show"; FAIL=1; fi
fi

echo "[INFO] Enabling the QuickBars accessibility service ..."
SERVICE="$PKG/dev.trooped.tvquickbars.services.QuickBarService"
CUR=$(sh_ settings get secure enabled_accessibility_services)
if [[ "$CUR" == *"$SERVICE"* ]]; then
  echo "[OK]   already in the enabled list"
else
  # append, never replace: keep any other accessibility services the user has on
  if [[ -z "$CUR" || "$CUR" == "null" ]]; then NEW="$SERVICE"; else NEW="$CUR:$SERVICE"; fi
  sh_ settings put secure enabled_accessibility_services "$NEW" >/dev/null
fi
[[ "$(sh_ settings get secure accessibility_enabled)" == "1" ]] || sh_ settings put secure accessibility_enabled 1 >/dev/null
sleep 2
if sh_ dumpsys accessibility | grep -A3 -i "enabled services" | grep -q "$PKG"; then echo "[OK]   service enabled and bound"
else echo "[WARN] service not showing as bound yet — open QuickBars once, then check: adb shell dumpsys accessibility"; FAIL=1; fi

if (( LAUNCH )); then
  # TV-only app: it has a LEANBACK_LAUNCHER entry, so `monkey -c LAUNCHER` finds nothing. Start it directly.
  echo "[INFO] Launching QuickBars ..."
  sh_ am start -n "$PKG/dev.trooped.tvquickbars.ui.SplashActivity" | grep -qiE "error|exception" \
    && { echo "[WARN] launch failed — open QuickBars from the Fire TV apps row"; FAIL=1; } || echo "[OK]   launched"
fi

echo
if (( FAIL )); then echo "[WARN] Finished with warnings — see above."; else echo "[DONE] QuickBars is set up on $DEV."; fi
echo "[NEXT] On the TV: connect QuickBars to Home Assistant, then note this TV's App ID"
echo "       (QuickBars settings). It goes in the 'tvs' list of the core package."
exit "$FAIL"
