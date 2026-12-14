---
name: tv-verify
description: Verify a change on an Android TV box over ADB with a screenshot and a screen recording pulled to the PC. Use when asked to check a TV launcher or app build on a real device, capture TV screenshots or video, or confirm a visual bug such as a flash, jank or focus problem is gone. A screenshot alone does not close a motion bug.
---

# TV verify

Real-device checks for Android TV builds (the Xiaomi TV Box work is the first user). Read-only on the device except for the install and the capture commands below.

## 1. Find the device

1. `adb devices -l`. If the box is listed, go to step 2.
2. If it is not listed, connect to the last known address: `adb connect <ip>:5555`. The box's IP changed once in Dec 2026 and broke ADB; reserve its address on the router (DHCP reservation) and record it here: `<ip>` (to fill in).
3. If the address is unknown, ask the owner. Do not scan the LAN.
4. Use one device serial for the whole session. Pass `-s <serial>` to every adb call.

## 2. Install the build

- Install only a build from a commit the owner or the coordinator named. Record the APK's package name and version code.
- `adb -s <serial> install -r <apk>`, then `adb -s <serial> shell am force-stop <package>` and start it: `adb -s <serial> shell monkey -p <package> -c android.intent.category.LAUNCHER 1`.

## 3. Screenshot

`adb -s <serial> exec-out screencap -p > <out>/<name>.png`

Save under the task's own scratch folder, never in the repo.

## 4. Screen recording (required for motion, focus or flash bugs)

1. Start: `adb -s <serial> shell screenrecord --time-limit 60 /sdcard/tv-verify.mp4 &`
2. Drive the UI with `adb shell input keyevent` (DPAD_UP/DOWN/LEFT/RIGHT, ENTER, BACK) in a fixed sequence written in the brief.
3. Wait for the recording to end (or stop it: `adb shell pkill -2 screenrecord`), then `adb -s <serial> pull /sdcard/tv-verify.mp4 <out>/`.
4. Extract frames for review with ffmpeg if it is installed: `ffmpeg -i <out>/tv-verify.mp4 -vf fps=5 <out>/f_%04d.png`.

A bug that shows as a flash, jank or a half-drawn frame is verified only by a recording that shows the frames around the event. A screenshot taken before or after it proves nothing.

## 5. Report

For each check: the build, the exact key sequence, the file names of the screenshot and recording, and what the frames show. Say what you could not check. Never mark a motion bug fixed from a still image.
