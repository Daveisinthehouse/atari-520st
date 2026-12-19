# Atari 520ST — cloud-built, self-contained Mac app

This project is designed to produce one `Atari 520ST.app` for an Apple Silicon Mac. The build runs on a hosted Apple Silicon macOS runner, so **you do not need to install Xcode, Homebrew, Hatari, or developer tools on your Mac**.

## One-time setup (using GitHub's website)

1. Create a new GitHub repository named `atari-520st`.
2. Upload the contents of this ZIP into the repository (keep the `.github/workflows/build-macos.yml` path).
3. Open the repository's **Actions** tab.
4. Select **Build Atari 520ST for Apple Silicon** and choose **Run workflow**. A push to `main` also starts a build.
5. When the run completes, open it and download the `Atari-520ST-Apple-Silicon` artifact.
6. Unzip it and move `Atari 520ST.app` into Applications. Open it.

The cloud build installs Hatari and its libraries on the temporary runner, bundles Hatari's dylib dependencies into the app, and includes the freely licensed EmuTOS 512 KiB ROM. Those tools are not installed on your Mac.

## Runtime

- Apple Silicon arm64; macOS 13 or later.
- Hatari provides accurate ST hardware emulation and opens its emulation display in its own window.
- EmuTOS firmware is bundled. No Atari proprietary TOS ROM is required.
- Floppy images: use **Insert floppy…** to select `.ST` or `.MSA` images.

## Important distribution note

The workflow creates an ad-hoc signed app, not an Apple-notarised app. macOS may warn that it cannot verify the developer. You can use Finder's Open command from the app's context menu if you trust the build you initiated. Notarisation requires an Apple Developer account and credentials, which are deliberately not included.

Hatari is GPL-licensed; EmuTOS is GPLv2. Their notices and source obligations should be retained when redistributing the resulting bundle. This is a personal-use build template, not an official Atari product.
