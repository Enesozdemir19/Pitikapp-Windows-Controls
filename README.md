# Pitikapp Windows Controls

A Windows plugin for Pitikapp 1.5.x with five configurable widgets:

- **Volume** controls the default Windows audio output level.
- **Brightness** displays supported monitors by name and controls them independently. Internal displays use Windows monitor brightness support; external monitors use DDC/CI through Twinkle Tray.
- **Wireless Battery** displays battery and connection details reported by the BatteryHub command line tool. Requires [Battery Hub](https://github.com/battery-hub/battery-hub) to be installed.
- **Now Playing** shows the active Windows media session, track metadata, album artwork, and playback controls.
- **Clock** offers eight layouts, 12/24-hour formatting, seconds, an optional date, custom colors, and several bundled typefaces.

The interface and documentation are in English. The plugin is intended to work across supported Windows PCs, monitors, and audio devices; it is **Windows-only**, not a cross-platform plugin.

## Installation

No build tools are needed.

1. Download `Pitikapp-Windows-Controls-v1.0.0.zip` from the [latest release](https://github.com/Enesozdemir19/Pitikapp-Windows-Controls/releases/latest).
2. Right-click the zip and choose **Extract All**.
3. Close Pitikapp.
4. Open the extracted folder and double-click `install.bat`.
5. When the window says the plugin was installed, press Enter to close it.
6. Start Pitikapp and add the widgets from the module picker.

> [!WARNING]
> ### Extract the zip first!
> Do not run `install.bat` from inside the zip. Right-click the zip, choose **Extract All**, then run it from the extracted folder.

The installer copies `plugin.dll` to `%LOCALAPPDATA%\Pitikapp Remote Dashboard\plugins\windows_controls`.

## Requirements

Hardware support depends on Windows, the connected device, and the relevant helper application:

- Pitikapp 1.5.x on Windows 10 or later (x64).
- **Brightness:** requires a compatible internal display or DDC/CI monitor. Install Twinkle Tray and enable DDC/CI on external monitors when required.
- **Wireless Battery:** requires [Battery Hub](https://github.com/battery-hub/battery-hub) to be installed, since the widget reads its data from the BatteryHub command line tool. The plugin looks for `BatteryHub.exe` under `%LOCALAPPDATA%\Programs\BatteryHub` and on `PATH`.
- **Now Playing:** playback controls depend on the media application exposing a Windows media session.

### Installing Battery Hub

Install Battery Hub before adding the Wireless Battery widget:

- Download the latest installer from the [Battery Hub releases page](https://github.com/battery-hub/battery-hub/releases/latest), or
- Install it with Windows Package Manager:

```powershell
winget install DORON177.BatteryHub
```

## Building from source

> [!IMPORTANT]
> ### ⚠️ Most users do NOT need this section.
> ### It is only for developers who want to build the plugin themselves.
> ### To install the plugin, use the [Installation](#installation) section above.

<details>
<summary>For developers only (click to expand)</summary>

Build requirements:

- Windows 10 or later, x64
- Pitikapp 1.5.x and its matching plugin ABI
- Qt 6.7.3 MSVC x64 kit compatible with the Pitikapp installation
- Visual Studio 2022 C++ build tools
- CMake 3.20 or later

Set `PITIKAPP_QT_DIR` to the Qt kit directory, or pass `-QtDir` directly. CMake must be on `PATH` or supplied through `-CMakeExe`.

```powershell
.\build.ps1 -QtDir "C:\Path\To\Qt\6.7.3\msvc_x64"
```

If CMake is not on `PATH`:

```powershell
.\build.ps1 `
  -QtDir "C:\Path\To\Qt\6.7.3\msvc_x64" `
  -CMakeExe "C:\Path\To\cmake.exe"
```

The output plugin is `build\pitikapp_windows_controls\plugin.dll`.

To install the built plugin, close Pitikapp and double-click `install.bat` (or run `.\install.ps1`), then restart Pitikapp.

</details>

## Third-party components

The Pitikapp Plugin Library files in `vendor/PitikappPluginLibrary` are distributed under the MIT License; see that directory's `LICENSE` file. Bundled typefaces and their respective SIL Open Font License notices are in `resources/fonts`.

Project code is licensed under the MIT License in `LICENSE`. Third-party components retain their own licenses and notices.
