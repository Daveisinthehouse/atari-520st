# Atari 520ST — self-contained Apple Silicon Mac app

The repository now includes a GitHub Actions workflow that builds a native Apple Silicon macOS application on a hosted Mac runner. No Xcode, Homebrew, Hatari, or developer tools need to be installed on your own Mac.

## Build and download

1. Open the **Actions** tab in this repository.
2. Select **Build Atari 520ST for Apple Silicon**.
3. Open the latest run. A push to `main` starts this workflow automatically.
4. When it finishes successfully, open the run's **Artifacts** section and download `Atari-520ST-Apple-Silicon`.
5. Unzip it and move `Atari 520ST.app` to Applications.

The build downloads Hatari and its dependencies on the temporary cloud runner, bundles them in the app, and includes the free EmuTOS firmware. These are not installed on your Mac.

## Included

- Native arm64 SwiftUI launcher with a classic Atari-inspired interface.
- Hatari Atari ST emulation engine bundled in the app.
- EmuTOS 512 KiB compatible firmware.
- Floppy image picker for Atari ST disk images.

## Compatibility and notes

- Apple Silicon (M1/M2/M3/M4); macOS 13 or later.
- Hatari opens its emulation display in a separate window.
- The build is ad-hoc signed, not notarised. macOS may show a first-open security warning. Notarisation requires an Apple Developer account.
- Hatari and EmuTOS are open-source projects; preserve their licences and notices when redistributing.
