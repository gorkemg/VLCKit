# VLCKit 4.0.0-a26, LGPL-2.1+ only build (macOS)

This branch (`lgpl/4.0.0-a26`, tag `4.0.0-a26.lgpl.1`) is VideoLAN's VLCKit tag `4.0.0-a26` plus one libvlc patch, `libvlc/patches/0012-apple-build-LGPL-2.1-only-VLCKit.patch`. With that patch the resulting binary contains no GPL-licensed code; everything left in it is LGPL-2.1-or-later or permissively licensed. It is built for and used by GridPlayer for macOS. VLCKit and libvlc remain under the GNU LGPL 2.1 or later; see `COPYING`.

`Package.swift` points to the macOS-only xcframework attached to the GitHub release of this tag. iOS, tvOS, visionOS and watchOS binaries were not rebuilt; use VideoLAN's official packages for those platforms, or build them with the same patch (`./compileAndBuildVLCKit.sh -f`, `-f -t`, `-i -f`, `-w -f`).

Built on 2026-12-08 with Xcode 27.2 (macOS SDK 27.2).

## Sources

| Item | Value |
|---|---|
| VLCKit | tag `4.0.0-a26` (https://github.com/videolan/VLCKit), no VLCKit source changes |
| VLC | `TESTEDHASH` `f7caf79224` (code.videolan.org/videolan/vlc) plus VLCKit's 11 patches in `libvlc/patches/` |
| Official binary | reports `4.0.0-dev-39728-g15e2c8be08` = same base + same 11 patches (commit hashes differ because `git am` was run at another time) |
| This build | reports `4.0.0-dev-39728-g6c81b07f9d` (same base + 11 patches; the LGPL patch was in the working tree during the build) |
| Build configuration | identical to the official package: `compileAndBuildVLCKit.sh -x -f` (Debug VLCKit configuration, libvlc without `--disable-debug`) |

## Patch

* `libvlc/patches/0012-apple-build-LGPL-2.1-only-VLCKit.patch`: one VLC commit in `git format-patch` form. The normal VLCKit build applies it together with VideoLAN's patches 0001 to 0011.

The patch changes the following:

1. **`extras/package/apple/build.conf`**: extends `VLC_MODULE_REMOVAL_LIST_BASE`, so the change applies to all Apple platforms.
2. **`modules/video_filter/deinterlace/*`, `Makefile.am`, `meson.build`**:
   * Stops compiling `algo_yadif.c`, which includes the GPL `yadif.h`, and `yadif_x86.asm`.
   * Removes the `yadif`/`yadif2x` entries from the mode table.
   * Maps requests for `yadif` to `x` and `yadif2x` to `linear`, with a warning. Nothing fails.
3. **`contrib/src/ffmpeg/rules.mak` and the new `vlckit-lgpl-drop-gpl-aarch64-asm.patch`**: stop FFmpeg 9.0 from building three GPL-headed aarch64 files that it compiles even with `CONFIG_GPL 0`:
   * `libavcodec/aarch64/ac3dsp_init_aarch64.c`
   * `libavcodec/aarch64/ac3dsp_neon.S`
   * `libavutil/aarch64/crc.S`

   The C fallbacks are used instead.

## Removed from the binary, with license evidence

| Module (`vlc_entry__…`) | Plugin | Evidence |
|---|---|---|
| control_dummy | dummy | `modules/control/dummy.c`: `#define VLC_MODULE_LICENSE VLC_LICENSE_GPL_2_PLUS`, GPL-2+ header |
| logger_file | file_logger | `modules/logger/file.c`: same |
| logger_syslog | syslog | `modules/logger/syslog.c`: same |
| services_discovery_libsap | sap | `modules/services_discovery/sap.c`: same |
| stream_out_cycle | stream_out_cycle | `modules/stream_out/cycle.c`: `VLC_LICENSE_GPL_2_PLUS` |
| stream_out_libstream_out_rtp | stream_out_rtp | `modules/stream_out/rtp.c`: `VLC_LICENSE_GPL_2_PLUS`, GPL-2+ header |
| video_filter_rotate | rotate | `modules/video_filter/rotate.c`: same |
| codec_libzvbi | zvbi | It links contrib libzvbi 0.2.46, and libzvbi's `packet.c` pulls in `src/packet-830.c`, which is **GPL-2 only** (zvbi `COPYING.md`). The symbols `vbi_decode_teletext_830x_*` were in the binary. |
| video_filter_libopencv_example | opencv_example | It links OpenCV 4.4 `features2d/src/mser.cpp`, whose header says the chi table comes from GPL code. It is a demo filter. |
| video_filter_libopencv_wrapper | opencv_wrapper | OpenCV glue. Without it, no OpenCV object is linked at all. |
| (inside deinterlace) | deinterlace | The Yadif code (`RenderYadif*`) from `yadif.h`, which is GPL-2+ (FFmpeg). The rest of the module is LGPL and stays. |
| (inside libavcodec/libavutil) | — | The FFmpeg aarch64 ac3dsp NEON and CRC assembly listed above (GPL-2+ headers) |

VideoLAN's own removal list already removes the other GPL modules in the tree: `stats`, `hotkeys`, `gestures`, `rc`/cli, `audioscrobbler`, `export` (m3u/xspf/html), `podcast`, `t140` and `hqdn3d`.

## How completeness was checked

* **VLC modules.** Every object linked into each of the 292 surviving static plugins was taken from the generated automake `am_*_OBJECTS` lists. For each object the compiler dependency file (`.deps/*.Plo`) was read, which covers every included header. That gave 1046 VLC source and header files. Each one was checked for GPL headers without "Lesser"/"Library", and for `VLC_LICENSE_GPL`. The result: 0 hits. `libvlccore`, `libvlc` and `compat` were checked the same way, also with 0 hits.
* **Contribs.**
  * The contrib build already runs with `--disable-gpl --disable-gnuv3` (`build.conf`).
  * FFmpeg's `config.h` has `CONFIG_GPL 0` and `FFMPEG_LICENSE "LGPL version 2.1 or later"`.
  * Every compiled FFmpeg object's source was scanned for GPL headers. The scan found exactly the three aarch64 files above, which are now patched out. On x86_64 it found none.
  * For every contrib archive, the objects that actually end up in the framework were determined by matching symbols the framework defines against symbols unique to each object. Those objects' sources were then checked.
  * What remains has no GPL obligation:
    * libgcrypt `rndjent.c`: BSD, with an optional GPL clause.
    * The mbedtls copy bundled with librist: Apache-2.0 OR GPL-2.0+.
    * LAME `fft.c` (see below).
* **libdsm 0.4.3:** LGPL-2.1 (`COPYING`), kept.
* **zvbi:** see above, removed.

## Result

`VLCKit-4.0.0-a26-lgpl.xcframework.zip`, attached to the GitHub release `4.0.0-a26.lgpl.1`

* xcframework `macos-arm64_x86_64`. The binary is fat (x86_64 + arm64), 110 MB, similar to the official 112 MB. The xcframework is 510 MB including dSYMs.
* Zip size: 167,905,315 bytes (≈160 MiB), including dSYMs, the same layout as the official package.
* SPM checksum (`swift package compute-checksum`): `7615aac11137ae5b9c2657de9054550057c100622e707ef0eaa3b68e64c529b9`
* Modules: the official build had 303 `vlc_entry__*` symbols, counting `core`. This build has 293 on arm64 (`core` included) and 291 on x86_64; x86_64 cannot contain the two `isa_aarch64_*` modules. The official count was taken from the arm64 slice. Exactly the 10 modules in the table are missing, and nothing was added.
* `strings`, looking for "General Public License" without "Lesser":
  * The module license string "Licensed under the terms of the GNU General Public License, version 2 or later." is gone.
  * Only two kinds of text remain:
    * the libvlccore version and help text ("You may redistribute it under the terms of the GNU General Public License; see the file named COPYING").
    * libgpg-error's argparse license *templates* (`gpgrt_strusage`).
  * Both are text inside LGPL code and do not link any GPL code.
* Smoke test: a small ObjC program created `VLCLibrary` and played an AIFF through `VLCMediaPlayer`. It worked for arm64 natively and for x86_64 under Rosetta.

## Functional impact

* **Deinterlacing:** `yadif` and `yadif2x` are no longer available. They fall back to `x` and `linear`. The default mode `auto` was already `x`, so nothing changes by default.
* **No longer available:**
  * `rotate`, the motion-sensor rotate filter. Fixed rotation via `transform` stays.
  * SAP stream discovery.
  * RTP/RTSP *streaming output* (`sout`). RTP/RTSP *playback* via live555 and `access_rtp_*` stays.
  * The `sout` cycle module.
  * The file and syslog loggers. The console and JSON loggers stay.
  * The dummy interface.
  * The zvbi teletext/VBI decoder. Teletext subtitles still work through the LGPL `telx` decoder, and CEA-608 through `cc`.
  * The OpenCV demo filters.
* GridPlayer does not use any of these: no deinterlace setting, no `--intf`, no sout and no logging options.

## Notes

* **LAME `fft.c`:** the comment says it is "a derivative of a routine I once authored and released under the GPL". LAME as a whole is LGPL, and distributions treat it as such. libmp3lame is only linked because FFmpeg is configured with `--enable-libmp3lame` (MP3 *encoding*). To remove even this, add `--disable-libmp3lame` to the FFmpeg flags in `contrib/src/ffmpeg/rules.mak`.
* **Scope:** this build is macOS only. The same patch applies unchanged to the other Apple platforms, but those builds were not run. The arm64 + x86_64 build needs about 19 GB of disk (sources, contribs, both build trees).
* **Build workaround:** `/usr/bin/make` 3.81 failed in parallel contrib builds with "read jobs pipe: Resource temporarily unavailable". Its jobserver pipe is set non-blocking by ninja ≥ 1.13. GNU make 4.4.1, checked against the known SHA-256 `dd16fb1d…fb3` and put first in PATH, fixes it.

## Build command

```sh
git clone --branch 4.0.0-a26.lgpl.1 https://github.com/gorkemg/VLCKit.git && cd VLCKit
export VLC_PATH=/path/to/gnu-make-4.4/bin MAKE=/path/to/gnu-make-4.4/bin/make
PATH=/path/to/gnu-make-4.4/bin:$PATH ./compileAndBuildVLCKit.sh -x -f
cd build/macOS && zip -qry VLCKit-4.0.0-a26-lgpl.xcframework.zip VLCKit.xcframework
```

(For the published binary, the first run used `-n -a aarch64`, after the VLC tree had been cloned and patched by hand. Then `-x -f -n` was run for both architectures.)

