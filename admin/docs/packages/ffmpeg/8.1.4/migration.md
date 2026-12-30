# FFmpeg 8.1.4 — BCC64X Win64x integration

[TOC|Content]

**Contract status:** registered 30 December 2026. Native BCC64X producer builds,
PE evidence and consumer results are **[not verified]** until the first Windows
BuildEngine run. This guide describes the intended contract, not a PASS report.

## Upstream identity

- Official release: [FFmpeg 8.1.4](https://ffmpeg.org/releases/ffmpeg-8.1.4.tar.xz).
- SHA-256: `8155bdaf6640bfcec206d543a152832d1737a225eb64edf7d9e4f912f0f04bac`.
- Tag `n8.1.4`, commit `b591b1fc0f69af869a2462963b96ef8aeeb456b6`.
- The archive was downloaded and hashed. The configure script, main Makefile,
  shared-library make rules, Windows export script and original license notice
  were compared against the exact upstream tag.

## Build and configuration

FFmpeg does not use CMake as its upstream producer build system. The native
`configure` and GNU Make path is retained, using only existing BuildEngine
tool payloads:

- `bcc64x.exe` 20.1.7 for C, C++, inline assembly, host generators and all
  executable/DLL links; `-tC/-tD -tR` and the existing UCRT compatibility
  archive; the same Windows system include contract as the BCC64X CMake rules.
- The already provisioned PortableGit Bash and Unix command utilities.
- GNU Make, GNU nm and dlltool in the pinned Strawberry Perl 5.42.2.1
  `c/bin` tree; the actual managed ZIP and its checksum were checked for
  these entries. The auxiliary symbol/import-library tools are not alternative
  C or C++ compilers. GNU Make uses the existing BuildEngine parallel job budget.
- Managed NASM, llvm-ar, llvm-ranlib, bcc64x-windres and pkg-config-lite.

The version-specific bridge `programs/ffmpeg/configure-bcc64x.py` prepares
separate in-tree source copies inside Release and Debug build directories,
without modifying the extracted upstream source. This avoids native GNU Make
needing to interpret MSYS absolute source paths. It relies on whitespace-free
production source/build/package paths; the BDS and tool directories may contain
spaces because their paths are separately quoted in the generated driver
wrappers.

Both variants use `--target-os=mingw32 --arch=x86_64` because that upstream
branch models the relevant GNU-compatible Windows COFF/linking conventions,
not because the compiler is GCC or MinGW. All links use BCC64X with `-tR`.
Release uses upstream optimizations and NDEBUG; Debug disables optimizations
and retains debug information. Both disable stripping. The variant-local bridge applies a guarded BCC64X MemoryBarrier compatibility
fix to the upstream configure probe and Win32 atomic fallback, following the
existing OpenSSL fence implementation. The actual compile/link probe remains
mandatory; the downloaded source tree is unchanged. Tool banners are not
repeated and BuildEngine captures action output with showOutput=false. On
configure failure the internal ffbuild/config.log is included in the action log.

A full upstream FATE run is not claimed: its separately downloaded media
corpus is not part of this producer contract, and some upstream internal test
programs use statically linked implementation objects. The CLI version
invocations and the two installed consumer smokes provide the initial native
acceptance gates; more comprehensive multimedia scenarios belong in
BuildEngine-Tests.

## Explicit features and dependencies

The initial LGPL feature profile enables native FFmpeg codecs, formats and
filters, network protocols (including RTMP, HTTPS and SRT), native Win32
threading, NASM x64 assembly, and the following existing dynamic packages.
Automatic external-library discovery is disabled. Local pkg-config
descriptions point to the exact versioned import libraries, including
configuration-specific Debug postfixes. The two hard-coded upstream
`-lbz2` and `-llzma` probes are resolved to the existing BCC64X package
artifacts by the link wrapper.

| Direct managed package | Version | Purpose |
| --- | --- | --- |
| zlib | 1.4 | Deflate |
| bzip2 | 1.0.8 | BZip2 |
| xz | 5.8.5 | liblzma |
| openssl | 3.5.10 | HTTPS/TLS |
| srt | 1.5.4 | Secure Reliable Transport |
| libaom | 3.15.3 | AV1 |
| libwebp | 1.6.0 | WebP encoding and animated WebP |
| openjpeg | 2.5.4 | JPEG 2000 |
| libxml2 | 2.15.4 | XML-based formats |

```mermaid
flowchart TD
    FFmpeg["ffmpeg 8.1.4"] --> Z["zlib 1.4"]
    FFmpeg --> B["bzip2 1.0.8"]
    FFmpeg --> X["xz 5.8.5"]
    FFmpeg --> O["openssl 3.5.10"]
    FFmpeg --> S["srt 1.5.4"]
    FFmpeg --> A["libaom 3.15.3"]
    FFmpeg --> W["libwebp 1.6.0"]
    FFmpeg --> J["openjpeg 2.5.4"]
    FFmpeg --> XML["libxml2 2.15.4"]
    S --> O
    O --> Z
    O --> BR["brotli 1.2.1"]
    O --> ZS["zstd 1.6.0"]
    XML --> Z
```

OpenSSL's pinned transitive DLL paths are included for native loader
resolution. No existing library versions, dependency edges or timestamps are
modified. FFplay/SDL, optional external GPU codecs, additional rendering
libraries and other external dependencies are deliberately outside this
initial profile and require separate scope/compatibility decisions.

## License boundary

The upstream `LICENSE.md` and configure defaults define LGPL version 2.1 or
later as the default linked FFmpeg profile. `--disable-gpl`,
`--disable-version3` and `--disable-nonfree` make that decision explicit.
The generated configure macros and license string are gated before compilation.
No GPL-only or nonfree codec library (e.g. x264, x265, FDK AAC) is enabled.
The native H.264 decoder and native AAC decoder/encoder remain available; an
external H.264 software encoder is not promised.

Original upstream notices and COPYING texts are retained unmodified in
`licenses/ffmpeg`. Keeping the other original license texts does not enable
the optional licensing profiles. The effective license identity is declared
as LGPL-2.1-or-later; BuildEngine's cumulative license/SBOM mechanism records
the actual direct and transitive package coordinates.

## Artifact and consumer contract

The intended names come directly from the Windows shared branch of upstream
`configure`, `ffbuild/library.mak` and each version header. They remain
provisional until verified in the BCC64X producer build.

| Component | DLL | COFF import library |
| --- | --- | --- |
| libavutil | avutil-60.dll | avutil.lib |
| libavcodec | avcodec-62.dll | avcodec.lib |
| libavformat | avformat-62.dll | avformat.lib |
| libavdevice | avdevice-62.dll | avdevice.lib |
| libavfilter | avfilter-11.dll | avfilter.lib |
| libswresample | swresample-6.dll | swresample.lib |
| libswscale | swscale-9.dll | swscale.lib |

Producer package root: `install/packages/ffmpeg/8.1.4`. DLLs and
`ffmpeg.exe` / `ffprobe.exe` are installed under `bin/Win64x/<Configuration>`.
The corresponding `.lib` files, upstream GNU `.dll.a` import archives
(not static implementation libraries), export definition files and original
FFmpeg pkg-config records are under `lib/Win64x/<Configuration>`. The original
Windows Make install puts `.lib` files beside the DLLs; BuildEngine moves them
into the variant's library directory without renaming them. Shared installed
headers are taken from the Release stage only after comparing the generated
configuration/version headers with Debug. PE file-header and import evidence
is recorded with the existing llvm-readobj tool.

The Release consumer is built against the published Win64x include/lib/bin
tree. Debug is built against the exact Debug producer package. The C++23 smoke
links all seven DLLs and checks header/runtime versions, the LGPL license
string, live transport protocol registration, native and managed-codec
availability, MPEG-TS/WAV/filter registration, in-memory WAV demux/decode
with 48 kHz to 16 kHz sample-rate conversion, and RGB video scaling. It uses
no external media, GPU, network connection or model download.

For real-time translation, SRT/RTMP input, audio demuxing, decoding and
resampling establish the foundation for speech recognition and for later
muxing/streaming. Neither live latency nor end-to-end translation is claimed
by this small consumer test. The complete Wirecast integration is outside
this package registration.

## Verification

The source pin, archive, tag, dependency coordinates, isolated XML schema
record, unchanged pre-existing XML records and syntax of the Python bridge
are reviewable without Windows. BuildEngine must still execute the actual
Release and Debug build, test, install, metadata, publish and smoke phases
with BCC64X. In particular validate native GNU Make/MSYS command and response
file handling and the actual Windows COFF artifacts; do not treat these
contract declarations as completed native build evidence.

## Configure parameter reference

| Options | Purpose |
|---|---|
| `--target-os=mingw32 --arch=x86_64` | Upstream GNU-style Windows COFF rules; not GCC selection. MinGW-specific linker assumptions remain a validation gate. |
| `--enable-asm --enable-x86asm` | Optimized assembly and NASM routines. |
| `--cc --cxx --host-cc --host-ld --ld --as` | BCC64X wrappers for all compiler/linker roles. |
| `--ar --nm --ranlib --windres --x86asmexe --pkg-config` | Explicit managed tool wrappers. |
| `--ln_s=cp -a --enable-response-files` | Copy instead of symlink; response file support. |
| `--prefix --bindir --shlibdir --libdir --incdir --pkgconfigdir` | Exact package and variant installation paths. |
| `--enable-shared --disable-static --disable-autodetect` | DLL products and controlled dependency selection. |
| `--disable-gpl --disable-version3 --disable-nonfree` | Selected LGPL-2.1-or-later profile. |
| `--enable-network --enable-w32threads --disable-pthreads --disable-iconv` | Native Windows networking and threading; omit POSIX threads and iconv. |
| `--enable-openssl --enable-libsrt` | Managed TLS and SRT transport. |
| `--enable-zlib --enable-bzlib --enable-lzma` | Managed compression. |
| `--enable-libaom --enable-libwebp --enable-libopenjpeg --enable-libxml2` | AV1, WebP, JPEG 2000 and XML support. |
| `--disable-ffplay --disable-doc --disable-stripping` | Omit player and upstream docs; retain symbols. |
| `--enable-debug=3 --disable-optimizations --extra-cflags=-O0` | Debug variant. |
| `--disable-debug --extra-cflags=-DNDEBUG` | Release variant. |

Bridge arguments select source/build/package paths, configuration, exact tool executables, BDS root, UCRT compatibility archive and repeated ID=PATH dependency bindings. Native acceptance after the MemoryBarrier correction remains pending.

## Native Make recipe shell

Both build and install run through the managed Git Bash and `make-bcc64x.sh`, which invokes the exact managed Strawberry Perl GNU Make and DLLTool. The absolute Bash `SHELL` and `.SHELLFLAGS=-o pipefail -c` force POSIX recipe execution instead of the native direct-exec shortcut (which failed on `printf`). Installation directory overrides are normalized to forward-slash Windows paths. Build parallelism uses the existing `BuildJobs` variable; install remains serial. Output is retained in the action log, not streamed to the console. Native acceptance remains pending.

## BCC64X driver response files

FFmpeg 8.1.4 `ffbuild/library.mak` writes object lists to `$@.objs`. The native link failed when LLD received the literal nested `@libavcodec/avcodec-62.dll.objs`. The link bridge now validates and expands those object lists into one complete BCC64X driver response file, using GNU/Clang quoting and forward-slash object paths as in the existing OpenSSL integration. The driver receives only the outer response argument; dynamic RTL and explicit import library mapping remain unchanged. No response list is expanded onto the Windows process command line. Native validation is pending.

## GNU Make object-list creation

The subsequent native log established that the `.objs` file was missing before BCC64X was invoked. Replace the upstream shell `echo` redirection with GNU Make 4.4.1's built-in `file` function, retaining deferred expansion inside `RULES`. The XML contract checks and applies the version-local patch to each configured variant copy before Make starts. This avoids passing the complete object list through a Windows shell command line. No new script is introduced; the existing link bridge is retained pending native validation. The precise shell failure mechanism is not independently established.

The response list is now generated before Windows export definition creation and reused by upstream makedef and the DLL link. The existing makedef accepts an @response argument for its managed LLVM archiver; symbol extraction and filtering remain unchanged. No additional script is introduced. Native validation remains pending.
