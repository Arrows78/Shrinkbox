<div align="center">

<img src="docs/icon.png" alt="Shrinkbox app icon" width="128">

# 📦 Shrinkbox

**Make images, videos, audio files and PDFs smaller on macOS: drop them, copy them, or let a folder do it.**

![GitHub last commit](https://img.shields.io/github/last-commit/Arrows78/Shrinkbox?style=for-the-badge&color=FD8494&logoColor=D9E0EE&logo=github)
![GitHub commit activity](https://img.shields.io/github/commit-activity/m/Arrows78/Shrinkbox?style=for-the-badge&color=FF6022&logoColor=D9E0EE&logo=git)
![GitHub repo size](https://img.shields.io/github/repo-size/Arrows78/Shrinkbox?style=for-the-badge&color=FECB02&logoColor=D9E0EE&logo=databricks)
![Github open issues](https://img.shields.io/github/issues/Arrows78/Shrinkbox?style=for-the-badge&color=D9E0EE&logoColor=D9E0EE&logo=jira)

[![Swift](https://img.shields.io/badge/Swift-F05138?style=for-the-badge&logo=swift&logoColor=D9E0EE)](https://www.swift.org/)
[![macOS](https://img.shields.io/badge/macOS-14%2B-000000?style=for-the-badge&logo=apple&logoColor=D9E0EE)](https://www.apple.com/macos/)
[![SwiftUI](https://img.shields.io/badge/SwiftUI-AppKit-0D96F6?style=for-the-badge&logo=swift&logoColor=D9E0EE)](https://developer.apple.com/xcode/swiftui/)
[![CI](https://img.shields.io/github/actions/workflow/status/Arrows78/Shrinkbox/ci.yml?branch=main&style=for-the-badge&label=CI&logo=githubactions&logoColor=D9E0EE)](https://github.com/Arrows78/Shrinkbox/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-CBA6F7?style=for-the-badge&logo=opensourceinitiative&logoColor=D9E0EE)](LICENSE)

</div>

**Shrinkbox** lives in the menu bar and makes your files lighter without changing how you work. Drag files onto a drop zone, copy a screenshot, or point it at a folder: each file comes back smaller in a small floating card that shows the saving and lets you undo it, crop it, convert it or fit it under a size. It works with the frameworks of macOS alone, and uses a few well-known command-line tools when you have them. Drag a HEIC onto it and get a JPEG, drop a screen recording and get a GIF or a lighter MP4.

> [!NOTE]
> Shrinkbox has no account and no analytics. Files are processed on your Mac. The only network use is downloading a link you give it, and asking GitHub for the latest version number once a day (you can switch this off in Settings) or when you click *Check for updates…*: see [What leaves your Mac](#-what-leaves-your-mac).

## ✨ Features

The highlights. [`docs/FEATURES.md`](docs/FEATURES.md) has the full list.

### 🖼️ Images

- **JPEG, HEIC, PNG, GIF, WebP, AVIF, TIFF, BMP, JXL** in; levels from 5 (best quality) to 100 (smallest), `adaptive` or `lossless`.
- **PNG palettes** written by Shrinkbox itself, with transparency kept.
- **Animated GIFs** keep their frames, with optional frame dropping at high compression.
- **Crop and resize** to a size, a long edge or a shape, with a smart crop that follows what the eye goes to.
- **Metadata removal** (EXIF, GPS, XMP) and **downscale** by a factor.

### 🎞️ Videos

- **Smaller MP4 and MOV** through the media engine of your Mac (H.264, HEVC).
- **Crop, downscale, change the speed, remove the audio, cap the frame rate.**
- **Convert to GIF**, or to MP4, HEVC, AV1 and WebM with `ffmpeg`.
- **Target size**: fit a clip under 10 MB, 25 MB or any limit.
- **Watermark**, **HDR tone mapping** and metadata stripping without re-encoding.

### 🎧 Audio

- **WAV, AIFF, FLAC and CAF to AAC (M4A)**, with a bitrate that is never raised.
- **MP3 and Ogg** with `ffmpeg`, plus loudness normalisation and speed change.
- **Cover art** kept, recompressed or removed.

### 📄 PDFs

- **Downsample the images** inside a PDF (300 to 48 dpi, or automatic); text stays vector.
- **Crop pages without losing content**, and uncrop them later.
- **Pages as images**: JPEG or PNG at 1×, 2× or 3×.

### 🪟 Floating results

- **A card per file** with the saving, and buttons to restore, recompress, crop, convert, fit under a size, share or compare.
- **Compare before and after** for images, videos, audio and PDFs.
- **Restore the original** of any file: Shrinkbox keeps a copy of what it replaced.
- **Keyboard keys** act on the result under the pointer, and results can be dragged out into any app.

### 📥 Drop zone and clipboard

- **Drop zone** for files, folders, paths and links, with **preset zones** that run a pipeline.
- **Batch mode** for large drops, with an optional review before anything starts.
- **Clipboard optimiser** for copied screenshots, images and files, and for originals copied from Photos.

### 📂 Watched folders

- **Auto-optimise** what appears in the folders you choose, with size, resolution and count limits.
- **Loop protection**: a result is never optimised again just because it was written.
- **Where it goes**: replace the original, a new file, a specific folder or a temporary one.

### 🔗 Pipelines

Chain steps with arrows: `crop(longEdge: 1600) -> convert(to: webp) -> move(to: "~/Sync/")`.

- **Steps** to optimise, convert, crop, fit a size, watermark and more, and **file actions** (copy, move, rename, run a script or a shortcut).
- **Filters** with `if(...)` and `ifNot(...)` on the name, type, size, resolution, dpi or source app.
- **One encoding**: consecutive steps share a single pass, so a crop and a conversion cost one lossy encode.
- **Save and attach** a pipeline to a folder, the clipboard or the drop zone. `shrinkbox pipeline prompt` prints the language for an AI app.

### ⌨️ Command line

```bash
shrinkbox optimise photo.png                       # in place
shrinkbox optimise video --compression 60 clip.mov
shrinkbox convert image --to jpeg *.heic           # HEIC to JPEG
shrinkbox crop --size 1200x630 -o "~/Desktop/%f-%z.jpg" cover.png
shrinkbox downscale --factor 0.5 screenshots/ -r
shrinkbox convert video --to gif demo.mov
shrinkbox strip-exif holiday/ -r
shrinkbox pipeline run 'targetSize(size: 10MB)' big.mov
shrinkbox settings set imageCompression 60
```

- Files, folders (`-r`) and web links, JSON output (`-j`), and output templates such as `%f`, `%e` and `%P`.
- `shrinkbox settings` lists, reads and changes every setting the window has.

### 🧩 Shortcuts

- **Nine actions** in the Shortcuts app: optimise files or a link, convert, crop, downscale, change the speed, strip metadata, run a pipeline.
- They return new files and never change the ones a shortcut passes in.

### 🤖 For AI apps

- **MCP server**: `shrinkbox mcp` speaks the Model Context Protocol over stdio, with tools to optimise, crop, downscale and convert files, run and save pipelines, and read and change settings.
- **Two switches keep control with you**: **Accept changes from agents**, and **Allow agents to write script steps**.

### 🔌 Everywhere in macOS

- **Services** in the Finder and other apps, and **Open with** for images, videos, audio, PDFs and folders.
- **Global shortcuts** (remappable) and a **menu bar icon** in three styles, or none.
- **`shrinkbox://` links** for scripts and Shortcuts.
- **Update check**: once a day Shrinkbox asks GitHub for the latest version number and tells you when one is out (**Check for updates automatically**, on by default, off in Settings). Installing stays manual.
- **English, French, Spanish and German**, following the macOS language (the Spanish and German texts are machine translations, not yet reviewed by a native speaker).

## ⌨️ Default shortcuts

| Shortcut | Action |
| --- | --- |
| `⌃⌥⇧O` | Optimise the clipboard |
| `⌃⌥⇧A` | Optimise the clipboard aggressively |
| `⌃⌥⇧S` | Skip the next clipboard optimisation |
| `⌃⌥⇧X` | Stop everything and clear the results |
| `⌃⌥⇧F` | Optimise the Finder selection |
| `⌃⌥⇧P` | Pause or resume automatic optimisations |
| `⌃⌥⇧C` | Clear the floating results |
| `⌃⌥⇧D` | Show the drop zone |

Every one can be changed, or cleared, in **Settings › Shortcuts**.

## 🛠️ Scripts

<details>
<summary>Build, check and release commands</summary>

| Command | Description |
| --- | --- |
| `./build.sh` | Builds `build/Shrinkbox.app` (and the Shortcuts actions), then **installs it into `/Applications`** and relaunches it. `SHRINKBOX_NO_INSTALL=1` skips the install (CI does too), `SHRINKBOX_UNIVERSAL=1` builds for Apple Silicon and Intel, `SHRINKBOX_SIGN_IDENTITY` picks the signing identity. |
| `./install.sh` | Builds, installs into `/Applications` and relaunches. `--no-launch` skips the relaunch, `--no-build` installs the existing build. |
| `swift test` | The Swift Testing suite (`Tests/ShrinkboxTests`): pipeline parsing, levels, crops, templates, the quantizer, the settings catalogue, shortcuts, the command-line parser, the update check. |
| `./scripts/ci.sh` | Runs the release tool tests, the release files check, the translations check, `swift test`, the build and the self-test in English, French, Spanish and German: the same checks as CI. |
| `python3 scripts/check_l10n.py` | Fails when an English text has no French, Spanish or German translation. |
| `python3 scripts/gen_lproj.py` | Rebuilds the Spanish and German strings from `scripts/data/translations.tsv`, refusing missing keys and changed placeholders. |
| `scripts/make_signing_identity.sh` | Creates a self-signed `Shrinkbox Local Signing` certificate in your login keychain so rebuilds keep their permissions (asks for your password; not a Developer ID). |
| `build/Shrinkbox.app/Contents/MacOS/Shrinkbox --selftest` | Non-interactive checks: parsers, geometry, pipelines, placements, the library, the MCP tools, and every engine on files made on the fly (HEIC to JPEG, PNG palettes, GIFs, PDFs, audio, video). |
| `build/Shrinkbox.app/Contents/MacOS/Shrinkbox --open-settings <pane>` | Opens the settings on a pane. |
| `build/Shrinkbox.app/Contents/MacOS/Shrinkbox --optimise-demo <files…>` | Runs files through the app and shows the floating results. |
| `build/Shrinkbox.app/Contents/MacOS/Shrinkbox --open-batch <files…>` / `--open-crop <file>` / `--open-dropzone [--presets]` | Opens the batch review, the crop window or the drop zone. |
| `swift Resources/make_icon.swift <out.png>` | Renders the 1024 px app icon. |
| `scripts/render_cask.sh VERSION SHA256` | Prints the Homebrew cask of a release (used by the release workflow). |
| `python3 scripts/release.py prepare` | Next version, version bump and changelog from the commit messages ([`docs/RELEASING.md`](docs/RELEASING.md)). |

To publish a release, see [`docs/RELEASING.md`](docs/RELEASING.md).

</details>

## 🔐 Permissions

Shrinkbox asks for nothing at launch.

| Permission | Used by | Why |
| --- | --- | --- |
| Files and folders (Downloads, Desktop, Documents) | Watched folders | Notice and optimise the files that appear there. macOS asks the first time you watch one. |
| Automation (Finder) | *Optimise the Finder selection* | Ask the Finder which files are selected. |
| Automation (Photos) | Photos integration | Ask Photos for the originals of the photos you copy. |

Everything else (drop zone, clipboard, services, shortcuts, the command line) needs no permission.

## 🧰 Optional tools

Shrinkbox works without any of them. It uses them when they are installed, from Homebrew or from `~/Library/Application Support/Shrinkbox/bin`. **Settings › Tools** shows what is found and copies the install command.

| Tool | Adds |
| --- | --- |
| `ffmpeg` | Software video encoders (HEVC, AV1, WebM), MP3 and Ogg audio, and formats macOS cannot read |
| `ghostscript` (`gs`) | Stronger PDF compression |
| `pngquant`, `oxipng` | Lossy and lossless PNG compression |
| `gifsicle`, `gifski` | Smaller animated GIFs, higher quality video to GIF |
| `exiftool` | Complete metadata removal |
| `jpegoptim` | Lossless JPEG optimisation |
| `webp` (`cwebp`), `libheif` (`heif-enc`) | WebP and AVIF output |

## 🧱 Technology stack

| Area | Technologies |
| --- | --- |
| Language | Swift 6 (language mode 6, strict concurrency; Swift Package, no Xcode project), no third-party dependency |
| Tests | Swift Testing for the pure logic, plus the `--selftest` run for the engines |
| User interface | SwiftUI (cards, settings, batch window), AppKit (borderless non-activating panels, drag monitors) |
| Images | ImageIO, Core Graphics, Vision (smart crop), a median-cut palette quantiser |
| Video and audio | AVFoundation (asset reader and writer, composition for speed changes), AudioToolbox |
| PDF | PDFKit, Quartz filters |
| Watching | FSEvents for folders, a pasteboard poll for the clipboard, Carbon hotkeys |
| Integration | Services, `shrinkbox://` links, Apple events (Finder), the Model Context Protocol |
| Persistence | A JSON library file in Application Support, `UserDefaults` for settings |

## 📦 Installation

### Homebrew

```bash
brew install arrows78/shrinkbox/shrinkbox
```

Use the full name: Homebrew 7 only loads casks from third-party taps you trust, and naming the tap in the command trusts that cask. If you ran `brew tap arrows78/shrinkbox` first, run `brew trust --tap arrows78/shrinkbox` before installing. Update with `brew upgrade --cask shrinkbox`; `brew uninstall --zap --cask shrinkbox` also removes its settings. The tap is [`Arrows78/homebrew-shrinkbox`](https://github.com/Arrows78/homebrew-shrinkbox).

### Download

Grab `Shrinkbox-<version>.zip` from the [latest release](https://github.com/Arrows78/Shrinkbox/releases/latest), unzip it and move **Shrinkbox.app** to `/Applications`. Releases are universal (Apple Silicon and Intel) and need macOS 14 or later.

> [!WARNING]
> Releases are signed ad hoc, not notarised, so macOS blocks the first launch. Open **System Settings › Privacy & Security** and click **Open Anyway**, or run `xattr -dr com.apple.quarantine /Applications/Shrinkbox.app`.

The command line is the same executable: `/Applications/Shrinkbox.app/Contents/MacOS/Shrinkbox`. Homebrew links it as `shrinkbox`; otherwise **Settings › Agents › Install the command** does it in one click (it asks for your password when the folder needs it).

### Build from source

You need macOS 14 or later and [Xcode](https://developer.apple.com/xcode/) with its command-line tools.

```bash
git clone git@github.com:Arrows78/Shrinkbox.git
cd Shrinkbox
./build.sh        # builds build/Shrinkbox.app, installs it into /Applications and launches it
```

A local build always ends with the app in `/Applications`, replacing the previous copy (the running one is quit first). Use `SHRINKBOX_NO_INSTALL=1 ./build.sh` to only build `build/Shrinkbox.app`.

> [!TIP]
> `build.sh` signs with a local identity named `Shrinkbox Local Signing` when your keychain has one, and falls back to an ad-hoc signature otherwise. An ad-hoc signature changes on every build, so macOS asks for the permissions again after each rebuild. Run `scripts/make_signing_identity.sh` once to create the identity.

## 📂 Project structure

<details>
<summary>Source tree</summary>

```text
Shrinkbox/
├── Package.swift          # Swift Package (tools 6.0, Swift 6 mode), the app target and its test target, no dependency
├── Tests/ShrinkboxTests/  # Swift Testing suites (`swift test`)
├── build.sh               # Builds and signs build/Shrinkbox.app, installs it into /Applications
├── install.sh             # Builds, installs into /Applications, relaunches
├── Resources/             # Info.plist (services, URL scheme), app icon and its generator, en, fr, es and de .lproj
├── scripts/               # ci.sh, release.py and its tests, l10n tools and table, signing helpers, cask renderer
├── packaging/             # Homebrew cask template, App Intents protocol list
├── docs/                  # Features, releasing guide, release notes, app icon
├── .github/workflows/     # CI, release, prepare release
└── Sources/Shrinkbox/
    ├── main.swift, AppDelegate.swift      # Entry point, menu bar, drag monitors, services, links
    ├── Core.swift, Tools.swift            # Kinds, levels, placements, templates; optional tools and process runner
    ├── ImageEngine, Quantizer             # Images, GIFs, smart crop, PNG palettes
    ├── VideoEngine, AudioEngine, PDFEngine  # AVFoundation and PDFKit pipelines
    ├── Pipeline.swift, Runner.swift       # The pipeline language and the code that runs it in one pass
    ├── Library.swift, Optimiser.swift     # Saved pipelines, automations, preset zones; scheduling and loop protection
    ├── Settings.swift                     # The settings catalogue behind the window, the CLI and the agents
    ├── Results, ResultsView, Panels       # Floating results, cards, drop zone
    ├── Tooltip.swift, MediaInfo.swift     # Tooltips; media details shown on the cards
    ├── PDFDensity.swift                   # Automatic PDF resolution
    ├── Intents.swift                      # Shortcuts actions (App Intents)
    ├── ResultKeys.swift, Compare.swift    # Keys of the results and on-screen messages; before and after
    ├── CropWindow.swift, Builtins.swift   # Crop window and saved sizes; ready-made pipelines, shelf apps, AirDrop
    ├── Photos.swift, CLIInstaller.swift   # Originals from Photos; the command on the PATH
    ├── Batch.swift, Watchers.swift        # Batch window and its review; folder and clipboard watchers
    ├── SettingsKit, SettingsWindow        # Settings window, rows generated from the catalogue
    ├── SettingsExtras.swift               # Permissions, update check, diagnostics
    ├── CLI.swift, MCP.swift, Reference    # Command line, MCP server, pipeline guide
    ├── Hotkeys.swift, Clipboard.swift     # Global shortcuts and their recorder; pasteboard helpers
    ├── L10n.swift, DesignSystem.swift     # L() helper for text built in code; design tokens (radii, type, spacing)
    ├── QueueBound.swift                   # The one wrapper that hands AVFoundation objects to their queue
    └── SelfTest.swift                     # Behind --selftest
```

</details>

## 🌐 What leaves your Mac

Nothing is sent to the author, there is no telemetry, and no feature needs an account. Two network calls:

| Feature | Sent to | What is sent |
| --- | --- | --- |
| A link dropped on the drop zone, or given to the command line, a shortcut or the clipboard | The address of the link | A plain download request for that file. |
| The daily update check (*Check for updates automatically*, on by default, switch it off in Settings > General) and *Check for updates…* | `api.github.com` | A request for the latest release of Shrinkbox, so only its version number comes back. Nothing about you or your files is sent. Installing stays manual. |

Everything else (compression, conversion, the clipboard, the library) stays on the Mac. The MCP server speaks over standard input and output only.

## 💾 Local data

| What | Where |
| --- | --- |
| Settings | `UserDefaults` (bundle identifier `dev.labs.shrinkbox`) |
| Saved pipelines, automations, preset zones | `~/Library/Application Support/Shrinkbox/library.json` |
| Working files and backups of replaced originals | `~/Library/Caches/Shrinkbox` (changeable, cleaned after a number of days) |
| Log | `~/Library/Logs/Shrinkbox/shrinkbox.log` |

Deleting those and the preferences resets the app.

## 🗺️ Roadmap

Not done yet, or not verifiable without hardware or accounts:

- **Sending**: sharing a file securely and peer to peer from a result (it needs a signalling service), and dragging all selected results at once.
- **Sync**: settings sync through iCloud (it needs an iCloud entitlement, so a Developer ID).
- **Distribution**: installing updates in place (the daily check only tells you a version is out), notarised releases, and a native review of the Spanish and German texts.
- **Formats**: animated WebP output, JPEG XL through a system encoder, OCR-based PDF text layers, and cropping PDF pages by their longest edge.

## 🙌 Contributing

Issues and pull requests are welcome.

1. Fork the repository and create a branch.
2. Make your change; add a Swift Testing test in `Tests/ShrinkboxTests` for pure logic (and extend `Sources/Shrinkbox/SelfTest.swift` for what needs files), keep the build free of Swift 6 concurrency warnings, and add French strings for new texts (then Spanish and German in `scripts/data/translations.tsv`, and run `scripts/gen_lproj.py`).
3. Run the checks:

   ```bash
   ./scripts/ci.sh
   ```

4. Commit using [Conventional Commits](https://www.conventionalcommits.org/): the type decides the version bump and the changelog entry ([`docs/RELEASING.md`](docs/RELEASING.md)), and CI checks it on pull requests.
5. Push the branch and open a pull request. Keep pull requests focused and describe user-facing behaviour changes.

See the [changelog](CHANGELOG.md) for what changed in each version.

## ©️ License

Shrinkbox is released under the [MIT License](LICENSE).

Copyright © Thomas Jost.
