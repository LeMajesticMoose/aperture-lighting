# Aperture Lighting: quick start

Aperture Lighting is a small Windows program that runs RGB scenes across your PC (keyboard, mouse, fans, RAM, motherboard strips) and shows them in a window you open in your browser. It replaces SignalRGB for a simple job: pick a scene, place your devices on a canvas, done.

**Read this first**
- This is a test build signed with operator's own MooseNet test certificate, which Windows does not know. Windows may show a SmartScreen warning ("Unknown publisher"). Choose *More info > Run anyway* only if you got these files directly from operator.
- **Lighting starts OFF.** Nothing touches your devices until you press **Enable lighting** in the window and type the confirmation. You can undo it any time (Disable, or Quit).
- It works through **OpenRGB** for most hardware. It also talks directly to a few exact devices (Gigabyte RGB Fusion header board 048D:5711, Razer Tartarus 1532:0244, SteelSeries Apex/Rival/QcK) when it finds them.
- Only one program should control your lights at a time. Close SignalRGB, iCUE, Razer Synapse, RGB Fusion, Armoury Crate and similar before enabling Lighting.

## Option A: portable folder (recommended for the first try)
1. Unzip `Aperture-Lighting` anywhere you can write (for example `C:\Tools\Aperture-Lighting`). Do not run it from inside the zip.
2. Double-click **Start-Lighting.cmd**. A window opens in your browser at `http://127.0.0.1:54236/`. That address works only on your own PC.
3. Follow the welcome screen: (1) check hardware, (2) pick devices, (3) place them, (4) enable.
4. Settings, layouts and logs live in `%LOCALAPPDATA%\MooseNet\Aperture\lighting`, not in the program folder.

## Option B: the Aperture installer (MSI)
Use `Aperture-modular-friend.msi` from this folder. It installs the Aperture desktop shell; Lighting is an **optional feature that is off by default**.
- **Interactive (picks Lighting in the feature tree):** double-click the MSI. On the "Customize" page click **Aperture Lighting (optional)**, choose *Will be installed on local hard drive*, then Next and Install. To add or remove Lighting later use *Settings > Apps > Aperture > Modify*.
- **Silent, shell + Lighting:** `msiexec /i Aperture-modular-friend.msi INSTALLLEVEL=1000 /qn` or equivalently `msiexec /i Aperture-modular-friend.msi ADDLOCAL=ALL /qn`
- **Silent, shell only:** `msiexec /i Aperture-modular-friend.msi /qn`
- **With a log (send it if the install fails):** `msiexec /i Aperture-modular-friend.msi INSTALLLEVEL=1000 /qn /l*v install.log`
- **Unverified, do not rely on it:** `ADDLOCAL=LightingFeature` on its own (or `ADDLOCAL=MainProgram,LightingFeature`) has not been confirmed to give a working install. Use one of the lines above.
- Run silent installs from an elevated (Administrator) prompt. Use the MSI from this folder only; check it against `SHA256SUMS.txt` first (`Get-FileHash .\msi\Aperture-modular-friend.msi`).
## OpenRGB (needed for most devices)
Lighting reads your devices through the OpenRGB SDK server (port 6742) on your PC.
1. If this folder has an `addons\openrgb` folder: open the **Providers** tab in the Lighting window, press **Unpack OpenRGB add-on** (it checks the file's SHA-256 first), then **Start OpenRGB server**. Each button asks you first. Lighting never downloads or starts anything on its own.
2. Otherwise install OpenRGB yourself (openrgb.org, the portable zip), open it, go to the **SDK Server** tab and press **Start Server**.
3. In Lighting, Providers tab, press **Scan OpenRGB**. Some motherboards and RAM only appear when OpenRGB is run **as administrator** (right-click, Run as administrator).

## Enable lighting
1. Close other RGB programs (see above).
2. Place your devices (Placement tab: *Add device* detects through OpenRGB or lets you pick a type; drag to arrange; bind each device to a provider output; **Save layout**).
3. Press **Enable lighting** (top right), read the box, tick the checkbox, type `ENABLE LIGHTING`, confirm. Choose whether, when you disable or quit, devices go back to their vendor software ("Release to vendor", on by default).
4. Pick a scene on the Scenes tab and press Apply. Brightness is there too. **Identify** on a device flashes it so you know which is which.

## Scenes
Built-in scenes plus the ones in the `scenes` folder. On the Scenes tab, **Export scene** saves the selected scene as a small `.json` file and **Import scene...** adds one from a file (it must use an animation Lighting already has; built-in names cannot be overwritten).

## Start with Windows (optional)
Providers tab > Setup > **Start with Windows**. Off by default. It adds one entry for your user only; turn it off the same way. Lighting still starts disabled.

## Quit
Providers tab > Setup > **Quit**, or double-click **Quit-Lighting.cmd**. Devices go back to vendor software (unless you changed that).

## Troubleshooting
- **No devices found / OpenRGB not reachable:** start the OpenRGB SDK server (above), then Scan. Run `SELFCHECK.ps1` to see what Lighting sees.
- **Some lights stay on the old colour or flicker:** another program is controlling them. Quit it, or turn that provider off in Providers > Disable.
- **Window does not open:** Start-Lighting.cmd opens `http://127.0.0.1:54236/`. If another program uses that port, edit `ui_port=` in `%LOCALAPPDATA%\MooseNet\Aperture\lighting\state\light.txt` and start again.
- **Provider shows an error:** Providers tab > Retry (works while lighting is enabled) or Disable.
- **Antivirus complains:** the engine talks to USB devices and is unsigned. Ask operator for the signed build.
- RAM and GPU control are optional, off by default and unverified on other people's hardware. Do not turn them on unless operator asks.

## Self-check and bug reports
Right-click `SELFCHECK.ps1` > Run with PowerShell (or `powershell -NoProfile -ExecutionPolicy Bypass -File .\SELFCHECK.ps1`). It checks Windows, admin, OpenRGB, the port, your settings folder and which RGB programs are running, changes nothing, and leaves `AperturLighting-support-<date>.zip` on your Desktop with your user and PC name masked. Send that zip to operator with a sentence on what you did and what you expected.

## Uninstall
- **Portable:** run `Uninstall-Lighting.ps1` (right-click > Run with PowerShell), then delete the folder. Your settings are kept in `%LOCALAPPDATA%\MooseNet\Aperture\lighting` unless you run it with `-RemoveSettings`.
- **MSI:** Settings > Apps > Aperture > Uninstall. Settings are kept the same way.
- Either way, turn off *Start with Windows* first or run the portable uninstaller, which removes that entry.
