# PinkGreenGradientSaver

Pink/green animated gradient as a macOS Screen Saver module (`.saver`), designed to work in lock-screen screen saver mode.

## Structure

- `Sources/PinkGreenGradientSaverView.swift`: ScreenSaverView implementation.
- `Info.plist`: bundle metadata and principal class.
- `Scripts/build.sh`: builds `build/PinkGreenGradientSaver.saver`.
- `Scripts/install-user.sh`: builds and installs to `~/Library/Screen Savers`.

## Build

```bash
cd PinkGreenGradientSaver
chmod +x Scripts/build.sh Scripts/install-user.sh
./Scripts/build.sh
```

Output bundle:

`build/PinkGreenGradientSaver.saver`

## Install (current user)

```bash
cd PinkGreenGradientSaver
chmod +x Scripts/build.sh Scripts/install-user.sh
./Scripts/install-user.sh
```

Then open:

`System Settings -> Screen Saver`

and select `PinkGreenGradientSaver`.

## GitHub upload

Upload this entire folder as its own repository root:

`PinkGreenGradientSaver/`
