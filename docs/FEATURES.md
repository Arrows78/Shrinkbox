# ✨ Shrinkbox features

The full list of what Shrinkbox does. The [README](../README.md#-features) has the short version.

## 🖼️ Images

- **JPEG, HEIC, PNG, GIF, WebP, AVIF, TIFF, BMP, JXL** in, with a compression level from 5 (best quality) to 100 (smallest file), `adaptive` to let Shrinkbox choose, or `lossless`. The presets `fast` (30) and `smaller` (70) are shortcuts for a value.
- **PNG palettes** with error diffusion, written by Shrinkbox itself: no `pngquant` needed. Transparent images keep their transparency.
- **Adaptive format** (opt-in): photographs go to JPEG and flat graphics to PNG.
- **Animated GIFs** keep their frames. Above 80 % compression every 4th, 3rd or 2nd frame can be dropped, and the animation either plays faster or keeps its duration.
- **Crop and resize** to a size (`1200x630`), to a long edge (`1920`) or to a shape (`16:9`, `1:1`, `1.91:1`). A file already at that size is left alone.
- **Smart crop** centres the crop on what the eye goes to (Vision saliency) instead of the middle.
- **Downscale** by a factor, and **metadata removal** (EXIF, GPS, XMP) that keeps the pixels and, if you want, the colour profile.
- **WebP and AVIF output** with `cwebp` and `heif-enc` when they are installed.

## 🎞️ Videos

- **Smaller MP4 and MOV** through the media engine of your Mac (H.264, HEVC), with a bitrate worked out from the level and never above the source's.
- **Crop, downscale, remove the audio, change the speed** (2× keeping every frame or dropping frames back to the source rate), **cap the frame rate**.
- **Convert to GIF** from any video, or to MP4, HEVC, AV1 and WebM when `ffmpeg` is installed (it also reads MKV, AVI, MPG and the like).
- **Target size**: encode a clip to fit under 10 MB, 25 MB or any limit, retrying with a lower bitrate until it does.
- **Watermark** an image or a video, **strip metadata** without re-encoding.
- **HDR** videos are tone-mapped to standard colours, or kept as 10-bit HEVC when you turn that off. An optional **CPU-intensive encoder** (ffmpeg) gives smaller files.

## 🎧 Audio

- **WAV, AIFF, FLAC and CAF to AAC (M4A)** with a bitrate you choose or one derived from the level. A bitrate is never raised.
- **MP3 and Ogg** with `ffmpeg`. **Loudness normalisation**, **speed change**, cover art kept, optimised or removed.

## 📄 PDFs

- **Downsample and recompress the images** inside a PDF to 300, 250, 200, 150, 100, 72 or 48 dpi, or let Shrinkbox pick from the level. Text stays vector. Ghostscript is used instead when installed.
- **Automatic resolution**: at the adaptive level the dpi follows how densely the images of that file are drawn, instead of one fixed value.
- **Crop pages without losing content**: only the crop box changes, and **uncrop** brings the original size back.
- **Pages as images**: JPEG or PNG at 1×, 2× or 3×.

## 🪟 Floating results

- **A card per file**: a thumbnail with a ring in the colour of its kind, the saving in a coloured capsule with a gauge (a conversion that makes the file bigger says so, in orange), and round buttons for downscale, recompress, crop, share, restore the original, Quick Look, Save as…, Show in Finder, copy, **fit under a size**, aggressive optimisation, **AirDrop** and **compare**. You choose which buttons show.
- **Change the format** by clicking the extension on the card (HEIC → JPEG, MOV → MP4 or GIF, WAV → M4A…).
- **Compare before and after**: a draggable divider for images, two synchronised players for videos (one button pauses both), an A/B switch for audio and two pages side by side for PDFs.
- **Crop and resize window**: a size or an aspect ratio with a locked ratio, resizing over the long edge, a live preview (the frame of a video you choose, smart-crop centring) and **named sizes** you keep, with link previews, social formats, store screenshots, paper and devices to start from. *Bring back default sizes* resets them.
- **Playback speed** of a video or an audio file from the original (0.5× to 10×, and back to 1×), and **Extract cover art** from an audio file. Cover art is kept, recompressed or removed as you choose.
- **Ready-made pipelines** in the menu of a result, and as buttons: Convert to WebP, Sort screenshots, Half size, Watermark, 1080p, Video to GIF, 2× and silent, Pages as images, Convert to MP3. Your saved pipelines appear there too.
- **Shelf apps and uploads**: *Add to Yoink / Dropover / Dockside / Atoll* and *Upload with Dropshare* show up when those apps are installed, and the card goes away once sent.
- **From the keyboard**: hold the trigger keys (⌃⌘ by default, you can change them) and press a letter to act on the result under the pointer, or the latest one: `R` restore, `O` optimise again, `A` aggressive, `C` copy, `S` save as, `E` edit with your external app, `Q` Quick Look, `F` Finder, `K` compare, `D` dismiss, `X` stop, or a digit (1 to 9) to crop it to your n-th saved size. The keys exist only while results are on screen.
- **Drag a result out** into any app.
- **Compact layout** (one line each) automatically beyond five results, or always. Copy all, clear all.
- **Follow the cursor** across screens, any corner, auto-hide delays per kind. Off, Shrinkbox keeps working with no window at all.
- **Restore the original** of any file: Shrinkbox keeps a copy of what it replaced.

## 📥 Drop zone and clipboard

- **Drop zone**: drag files, folders, paths or links toward it and it appears in a corner. Dropped links are downloaded first. Hold ⌥ Option to show it only on demand.
- **Preset zones**: hold ⌃ Control while dragging and zones appear around it; dropping a file on one runs its pipeline ("Web ready", "Discord 10 MB", "Square avatar"…).
- **Batch mode** for large drops: one window with a table, a global progress bar, the failures listed, and **Restore originals** for the whole batch. Turn on *Review batches before they start* (or use `--review` on the command line) to adjust compression, downscale, crop, conversion, speed, bitrate and audio removal first, remove files from the list, and start when you are ready. Rows have a menu: Quick Look, Show in Finder, restore, compare.
- **Photos**: copy a photo in Photos and Shrinkbox asks it (through Apple events, with your permission) for the **original** instead of the small preview, up to a number of photos you set, with an optional limit on the longest side.
- **A link or a path copied as text** is downloaded or opened and optimised by *Optimise the clipboard*, and the Services menu does the same for selected text.
- **Clipboard optimiser**: a copied screenshot is optimised as you copy it and put back on the clipboard. Copied images accumulate into one file list so you can paste several at once. Copied files can be optimised too (image, video, audio and PDF each have a switch). Apps can be ignored.

## 📂 Watched folders

- **Auto-optimise** the images, videos, audio files and PDFs that appear in folders you choose, once they stop growing, with size and resolution bounds, a limit on how many arrive at once, and extensions to skip.
- **Loop protection**: a result is never optimised again just because it was written.
- **Where it goes**: replace the original, a new file in the same folder (`%f-optimised`), a specific folder (`%P/optimised/%f`) or a temporary folder, per kind and separately for automatic and manual conversions.

## 🔗 Pipelines

A pipeline chains steps with arrows: `crop(longEdge: 1600) -> convert(to: webp) -> move(to: "~/Sync/")`.

- **Steps**: `optimise`, `downscale`, `lowerBitrate`, `convert`, `crop`, `targetSize`, `extractPagesAsImages`, `stripExif`, `watermark`, `removeAudio`, `changeSpeed`, `capFps`, `normalize`, and file actions `copy`, `move`, `rename`, `delete`, `fork`, `copyToClipboard` (path, image or Markdown link), `openWith`, `shelveWith`, `uploadWith`, `runScript`, `runShortcut`.
- **Filters**: `if(...)` and `ifNot(...)` on the name (a regular expression with capture groups usable as `$1`), the type, the size, the resolution, the dpi, or the app a clipboard item came from.
- **Several steps, one encoding**: consecutive steps that change the content share a single pass, so a crop and a conversion cost one lossy encode.
- **Save, attach, drop**: save a pipeline by name, **attach** it to a folder, the clipboard or the drop zone, or turn it into a preset zone. Run it on files with `shrinkbox pipeline run`.
- `shrinkbox pipeline prompt` prints the whole language, written to be handed to an AI app.

## ⌨️ Command line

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

- Files, folders (`-r` to recurse) and web links, `--types` and `--exclude-types`, `-s` to skip errors, `-n` for no progress, `-j` for JSON, `-c` to copy the result, `--review` (with `optimise`) to open the batch review first.
- Subcommands: `optimise`, `crop`, `downscale`, `convert`, `crop-pdf` and `uncrop-pdf`, `strip-exif`, `clear`, `pipeline`, `settings`, `mcp`, `logs`.
- Output templates (`-o`) with `%f` name, `%e` extension, `%P` folder, `%F` full path, `%y %m %n %d %w %H %M %S %p` for the date and time, `%r` random letters, `%i` counter, `%z` crop size and `%s` scale.
- `shrinkbox settings` lists, reads and changes every setting the window has.

## 🧩 Shortcuts

The Shortcuts app gets Shrinkbox actions (App Intents, generated by `build.sh` and the release workflow; a build without the Xcode command-line tools has none): **Optimise files**, **Optimise a link**, **Convert images / videos / audio**, **Crop and resize**, **Downscale**, **Change the playback speed**, **Strip metadata** and **Run a pipeline**. They return new files and never change the ones a shortcut passes in. A pipeline with a script step needs the same switch as agents (**Allow agents to write script steps**).

## 🤖 For AI apps

- **MCP server**: `shrinkbox mcp` speaks the Model Context Protocol over stdio, with tools to optimise, crop, downscale and convert files, strip metadata, run, save and list pipelines, and read and change settings. **Settings › Agents › MCP configuration** copies the configuration.
- **Two switches keep control with you**: agents can always read, but need **Accept changes from agents** to change files or settings, and **Allow agents to write script steps** to run a script.

## 🔌 Everywhere in macOS

- **Services**: *Optimise with Shrinkbox* and *Strip EXIF Metadata* in the Services menu of the Finder and other apps.
- **Shortcuts** (global, remappable): optimise the clipboard (or aggressively), optimise the Finder selection, pause automations, **skip the next clipboard optimisation**, **stop everything**, clear the results, show the drop zone. A short message appears on screen when you pause or resume.
- **Menu bar icon** in three styles, or none.
- **Update check**: **Check for updates automatically** (Settings > General, on by default) asks GitHub once a day for the latest version number only, shows a message when a newer one is out and adds an item to the menu bar menu that opens the releases page. *Check for updates…* in Settings does it on demand. Nothing about you is sent, and installing stays manual.
- **`shrinkbox://` links**: `optimise`, `convert`, `review`, `pause`, `resume`, `clear`, `clipboard` and `settings`, for scripts and Shortcuts.
- **Open with**: images, videos, audio, PDFs and folders can be opened with Shrinkbox.
- **Pause** all automations from the menu bar in one click.
- **English, French, Spanish and German**, following the macOS language. The Spanish and German texts are machine translations that no native speaker has reviewed yet.

