![Aperture Lighting — Your room, in sync.](docs/img/hero.png)
![Preview build badges](docs/img/badges.svg)

# Aperture Lighting

Place your devices on a canvas, choose a scene and bring the room together. Aperture Lighting is a Windows lighting module for Aperture, an alternative to SignalRGB powered by OpenRGB and a small set of native drivers. **v0.1.1-friend is a preview / test build:** it has not been installed on another PC yet, and hardware compatibility remains unverified there.

**Download:** [v0.1.1-friend release](https://github.com/LeMajesticMoose/aperture-lighting-friend/releases/tag/v0.1.1-friend) — portable ZIP and MSI installer. Verify them against [`SHA256SUMS.txt`](SHA256SUMS.txt) first.

> **Not install-tested on a second PC.** No spare machine was available, so neither the ZIP nor the MSI has been installed on any PC other than the one that built them. Expect rough edges, and please report what you find.

![Features](docs/img/section-features.svg)

## Built around your setup

| Placement canvas | Scene catalog | Providers | Safe by default |
| --- | --- | --- | --- |
| Arrange device objects, bind provider outputs and save a room layout. | Pick an animation, adjust brightness, and import or export scene JSON. Imports must use an existing animation; built-in names cannot be overwritten. | Use OpenRGB or the exact native devices listed below. | Starts **off**. Enabling requires pressing **Enable lighting** and ticking a confirmation box. Disable or quit to release devices to vendor software; release is on by default. |

![Gallery](docs/img/section-gallery.svg)

## A look around

### Place devices
![Placement canvas](docs/img/01-placement.png)
Arrange devices, preview the effect field and save your layout. The supplied preview screenshot shows lighting off.

### Inspect devices
![Device objects](docs/img/02-devices.png)
Review device objects and their output bindings.

### Manage providers
![Providers](docs/img/03-providers.png)
Inspect providers before enabling control.

![Provider setup](docs/img/04-providers-setup.png)
Cropped setup view: optional startup behaviour and quitting. Starting with Windows is off by default; lighting still starts disabled.

### Choose a scene
![Scene catalog](docs/img/05-scenes.png)
Browse scenes and import or export their JSON definitions.

![Scene details](docs/img/06-scene-detail.png)
Review the selected scene and its settings.

### Confirm control
![Enable dialog](docs/img/07-enable-dialog.png)
Review device control and the release-to-vendor setting, then tick the confirmation box to enable the button.

![OpenRGB help](docs/img/08-openrgb-help.png)
Cropped provider-help instructions explain the OpenRGB SDK server connection.

![Welcome](docs/img/09-welcome.png)
The welcome flow guides device discovery, placement and enabling.

![Quick start](docs/img/section-start.svg)

## Quick start — portable ZIP

1. Download `Aperture-Lighting-friend-portable-signed.zip` from the [release](https://github.com/LeMajesticMoose/aperture-lighting-friend/releases/tag/v0.1.1-friend). Check it against [`SHA256SUMS.txt`](SHA256SUMS.txt) (`Get-FileHash .\Aperture-Lighting-friend-portable-signed.zip`), then unzip it into a writable folder. Do not run it inside the ZIP.
2. Double-click **Start-Lighting.cmd** to open the local browser interface.
3. Follow the welcome: check hardware, choose devices, place and bind them, then enable lighting. Close competing lighting applications first, read the confirmation, tick the box and choose whether devices are released to vendor software.

Nothing controls devices before you enable lighting. Keep **Release to vendor software** selected if you want vendor applications to regain control on disable or quit.

## Install options

### Portable

Use the ZIP above for a first try. Settings are stored separately at `%LOCALAPPDATA%\MooseNet\Aperture\lighting`.

### MSI — interactive feature tree

Download **Aperture-modular-friend.msi** from the [release](https://github.com/LeMajesticMoose/aperture-lighting-friend/releases/tag/v0.1.1-friend). Lighting is optional and off by default. On **Customize**, select **Aperture Lighting (optional)** → **Will be installed on local hard drive**, then continue. Later, use **Settings → Apps → Aperture → Modify** to add or remove the feature.

### MSI — silent

Run silent installs from an elevated Administrator prompt. Run them from the folder holding the downloaded MSI:

Shell plus Lighting:

```powershell
msiexec /i Aperture-modular-friend.msi INSTALLLEVEL=1000 /qn
```

Equivalent all-features selection:

```powershell
msiexec /i Aperture-modular-friend.msi ADDLOCAL=ALL /qn
```

Shell only:

```powershell
msiexec /i Aperture-modular-friend.msi /qn
```

With an installation log:

```powershell
msiexec /i Aperture-modular-friend.msi INSTALLLEVEL=1000 /qn /l*v install.log
```

**Unverified — do not rely on these:** `ADDLOCAL=LightingFeature` and `ADDLOCAL=MainProgram,LightingFeature`. Neither has been confirmed to produce a working install. Use the complete command lines above instead.

Check the MSI against [`SHA256SUMS.txt`](SHA256SUMS.txt) before installing:

```powershell
Get-FileHash .\Aperture-modular-friend.msi
```

## SmartScreen and the test certificate

This preview is signed with a **self-made test certificate** that Windows does not trust. Windows may show **Unknown publisher** or a SmartScreen warning. Proceed only when you trust the source and have verified the supplied files. A test signature is not a compatibility or security certification. If security software reports a problem, stop and report it with the build version.

![Hardware](docs/img/section-hardware.svg)

## Hardware support and limits

Aperture Lighting **works with hardware OpenRGB supports**; this preview has not established compatibility on other PCs. OpenRGB handles most device discovery through its local SDK server. Use **Providers → Unpack OpenRGB add-on** if the bundle is present, then **Start OpenRGB server**; both actions ask first. Otherwise obtain OpenRGB separately and start its SDK server. Scan again in Providers. OpenRGB may need Administrator privileges for some motherboard or RAM devices.

Native drivers are limited to these exact entries in the supplied build notes:

| Native entry | Identifier / scope |
| --- | --- |
| Gigabyte RGB Fusion header board | `048D:5711` |
| Razer Tartarus | `1532:0244` |
| SteelSeries | Apex / Rival / QcK entries listed by the build; other models are unverified |

RAM and GPU control are **optional, off by default and unverified on other hardware**. Leave them off unless you are specifically testing that support. Only one application should control the same lights at a time; close competing vendor lighting applications before enabling.

## Troubleshooting and self-check

| Symptom | Next step |
| --- | --- |
| No devices or no OpenRGB connection | Start the OpenRGB SDK server, then scan again. |
| Old colours or flicker | Check for another lighting application controlling the same device. Quit it or disable that provider. |
| Browser interface does not open | Run Start-Lighting.cmd again. Check for a local port conflict with SELFCHECK.ps1. |
| A provider reports an error | Use Providers → Retry while enabled, or Disable. |
| Installation fails | Use the logged MSI command above and include the resulting install log in a private report. |

Run the supplied **SELFCHECK.ps1** with PowerShell:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\SELFCHECK.ps1
```

It checks Windows and PowerShell, Administrator status, package checksums and engine signature, the local UI port, OpenRGB reachability, competing lighting applications, recognised USB vendor categories and settings-folder access. It writes a temporary settings-folder probe and creates a support ZIP; it is diagnostic, not a completely write-free operation.

The support ZIP contains a self-check report and, when present, lighting state/status, the layout and the lighting log. The script masks the user-profile path, user name and PC name. **Review the ZIP before sharing**: masking those fields does not guarantee every possible personal detail is removed. Share it privately with whoever sent you the link, not in a public issue.

## Uninstall

Turn off **Start with Windows** first. For the portable build, run the supplied **Uninstall-Lighting.ps1**, then remove the extracted program folder. Settings are kept unless you explicitly use `-RemoveSettings`. For MSI, use **Settings → Apps → Aperture → Uninstall**; settings are also retained separately.

## Bug reports

Include the preview version, Windows version, the device model, provider, steps, expected result and observed result. State whether lighting was enabled and whether another lighting application was running. Avoid posting serial numbers, personal paths or unreviewed logs. Send the reviewed support ZIP privately when requested.

![Licences](docs/img/section-licences.svg)

## Third-party licences

| Component | Licence | Distribution note |
| --- | --- | --- |
| OpenRGB | GPL-2.0 | Bundled as an unmodified portable ZIP. Its source code is published by the OpenRGB project at <https://gitlab.com/CalcProgrammer1/OpenRGB>. |
| HidSharp | Apache-2.0 | Retain its supplied licence and notices. |
| Inter | SIL Open Font License 1.1 | Local typeface used by the interface and design assets. |
| JetBrains Mono | SIL Open Font License 1.1 | Local monospace typeface used by the interface and design assets. |

Bundled OpenRGB archive: `OpenRGB_1.1_Windows_64.zip`.

```text
SHA-256 63291726c6fc84eb479ef2ee752e97e1187f6ce9c49fd27eee40ded588a8172a
```

This checksum identifies the supplied add-on archive. It is not a promise of hardware compatibility.
