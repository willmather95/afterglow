# Using Afterglow

## Reduce blue light on your Mac

Click **Turn on now**. Move **Blue-light reduction** to the right to reduce blue and make the screen warmer. Leave **Extra dimming** at zero to try the color change on its own. Choose **Restore original** to undo both changes.

## Follow your bedtime

Turn on **Bedtime schedule**, then choose your bedtime and wake-up time. **Start before bedtime** controls how early the screen begins gradually warming. For a 23:00 bedtime and 90 minutes, warming starts at 21:30 and reaches your chosen setting at 23:00.

**Turn on now** applies your chosen setting immediately, even during the day. With the schedule enabled, that setting stays on until your next wake time. Choose **Follow schedule** to return to automatic timing sooner. When the app is waiting for the evening start time, it says so.

With **Bedtime schedule** off, your selected setting stays on until you choose **Turn off** or **Restore original**.

## Next time you use your Mac

- Closing the window keeps Afterglow running. Click the Afterglow A at the top of your screen to reopen it.
- If comfort is on when your Mac sleeps, Afterglow resumes after waking with your current setting or bedtime schedule.
- After quitting Afterglow or restarting your Mac, open it from **Applications** and click **Turn on now** again. It does not start automatically.
- Look for the A in your menu bar. Open **Settings** there whenever you want to adjust it.

## Privacy and cost

Afterglow runs on your computer. It sends no data, has no account and has no subscription. It is free and open source under the MIT license.

The slider changes the color balance. It can’t measure how much blue light your display emits. Extra dimming adds a dark layer. Your brightness keys still work. Afterglow makes no medical or sleep-treatment claims.

## Menu bar controls

Look for the A in the menu bar at the top of your screen. A dot inside the A means Afterglow is enabled. Click it to turn your setting on or off, toggle your bedtime schedule, restore original colors, or open Settings. Closing Settings keeps Afterglow running. Quit restores your original colors and exits. Afterglow starts off; choose Turn on now or Bedtime schedule when you want it active.

In the Afterglow menu, **Bedtime schedule** is checked while Afterglow is following your schedule. Click it to restore your screen and stop the schedule; click it again to resume. Your saved bedtime and wake-up times stay the same.

## Build and verify

Requires the installed Apple Command Line Tools with Swift 6, macOS 14+ and Apple system frameworks. Tested on this Mac with Swift 6.1.2 and an internal M5 Liquid Retina XDR display. App is locally ad-hoc signed, not notarized or App Store distributed.

```
./scripts/build.sh
.build/release/AfterglowChecks
python3 scripts/verify-guardian.py build/Afterglow.app/Contents/MacOS/Afterglow
build/Afterglow.app/Contents/MacOS/Afterglow --probe
```

The Mac's Command Line Tools omit XCTest. The project uses a dependency-free executable assertion harness; `swift test` is not its test command.

Explicit hardware tests change the display briefly, require f.lux to be absent, and must run sequentially with no other Afterglow instance enabled:

```
build/Afterglow.app/Contents/MacOS/Afterglow --hardware-smoke
build/Afterglow.app/Contents/MacOS/Afterglow --exercise-app
python3 scripts/verify-hardware-crash.py build/Afterglow.app/Contents/MacOS/Afterglow
```

`--hardware-smoke` tests gamma apply/read-back/restore. `--exercise-app` tests the real app model, click-through dimming panels, re-enable, interrupted fade and restoration. It calls our own model, not mouse/keyboard events. The crash test deliberately SIGKILLs its owned test process and verifies the original table digest returns through the independent helper. Never run these while another controller is changing the display.

## Evidence boundaries

Automated evidence can establish calculations, native panel properties, API read-back and process recovery. It cannot establish calibrated physical color, reduced eye strain or sleep benefits. Real external monitors, actual sleep/wake and hotplug, concurrent Night Shift and full VoiceOver/navigation testing remain separate hands-on checks. Native inspection and clicks were verified after fixing an app startup error. Bedtime expansion, slider adjustment and Enable succeeded. The emergency keyboard test was interrupted by user interaction and is not claimed. Full VoiceOver and keyboard navigation remain unverified.

The app uses documented CoreGraphics APIs. REA informed the investigation approach; no f.lux code was copied or incorporated. No system preferences, protected infrastructure or existing apps were modified.


### Display restoration

The app captures original display color tables before enabling comfort and restores them when you turn it off, quit, or sleep. A separate helper attempts restoration if the app crashes. Failed restoration shows Retry Restore. Disconnected displays and other apps changing color settings can limit restoration; the app reports these conditions rather than claiming success.

The app uses documented CoreGraphics APIs. No f.lux code was copied or incorporated. No third-party packages are required. This project is independent of f.lux and Apple.
