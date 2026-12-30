"""FFmpeg 8.1.x native Windows GNU Make configuration bridge.

Keep the upstream Makefiles intact; apply the version-specific fence fix to the variant copy. The Windows-native GNU Make
provided by managed Strawberry Perl needs an in-tree, per-variant source copy
to avoid MSYS absolute source paths in GNU Make dependency files.
"""
# Copyright (c) 2026 adecc Systemhaus GmbH
# SPDX-License-Identifier: MIT

import argparse
import os
from pathlib import Path
import re
import shlex
import shutil
import subprocess
import sys


def require_file(path):
    if not path.is_file():
        raise RuntimeError(f"Required FFmpeg build input missing: {path}")
    return path


def require_dir(path):
    if not path.is_dir():
        raise RuntimeError(f"Required FFmpeg build directory missing: {path}")
    return path


def shell_path(path):
    # MSYS shells accept native drive paths with forward slashes.
    return shlex.quote(Path(path).as_posix())


def write_script(path, lines):
    path.write_text("#!/bin/sh\nset -eu\n" + "\n".join(lines) + "\n",
                    encoding="utf-8", newline="\n")


def write_pc(path, name, version, includes, libraries):
    # Configure's pkg-config probes classify -l* as linker inputs. Use exact
    # import-library names, then resolve them in the BCC64X link bridge.
    cflags = " ".join("-I" + p.as_posix() for p in includes)
    libs = " ".join("-l:" + p.name for p in libraries)
    path.write_text(
        f"includedir={includes[0].as_posix()}\n"
        f"Name: {name}\nDescription: BuildEngine managed {name}\n"
        f"Version: {version}\nCflags: {cflags}\nLibs: {libs}\n",
        encoding="utf-8", newline="\n")


def configure(args):
    if os.name != "nt":
        raise RuntimeError("FFmpeg producer requires native Windows Win64x")
    source = require_dir(args.source.resolve())
    build = args.build.resolve()
    package = args.package.resolve()
    if build == source or source in build.parents or build in source.parents:
        raise RuntimeError("FFmpeg source and variant build trees must be disjoint")
    # FFmpeg's configure splits pkg-config flags and Make paths on whitespace.
    # BDS and tool roots may contain spaces; wrappers quote those separately.
    for path in (source, build, package, *args.dep.values()):
        if any(c.isspace() for c in str(path)):
            raise RuntimeError(f"FFmpeg requires whitespace-free source/package paths: {path}")

    bcc = require_file(args.bcc64x.resolve())
    if bcc.name.lower() != "bcc64x.exe":
        raise RuntimeError(f"Unapproved FFmpeg compiler: {bcc}")
    bds = require_dir(args.bds.resolve())
    bash = require_file(args.bash.resolve())
    ar = require_file(args.ar.resolve())
    require_file(args.ranlib.resolve())
    require_file(args.nasm.resolve())
    require_file(args.windres.resolve())
    require_file(args.pkg_config.resolve())
    require_file(args.make.resolve())
    require_file(args.dlltool.resolve())
    require_file(args.nm.resolve())
    compat = require_file(args.ucrt.resolve())

    variant_source = build / "source"
    if variant_source.exists():
        shutil.rmtree(variant_source)
    shutil.copytree(source, variant_source, ignore=shutil.ignore_patterns(".buildengine"))
    support = variant_source / ".buildengine"
    support.mkdir()
    # FFmpeg 8.1.4 derives atomics_native from the Windows MemoryBarrier
    # link probe, even when native C11 stdatomic is available. Reuse the
    # established OpenSSL BCC64X fence compatibility, without faking a probe.
    fence = (
        "#if defined(__BORLANDC__) && defined(__clang__) && !defined(MemoryBarrier)\n"
        "# define MemoryBarrier() __atomic_thread_fence(__ATOMIC_SEQ_CST)\n"
        "#endif\n"
    )
    (support / "bcc64x-memory-barrier.h").write_text(
        "#include <windows.h>\n" + fence, encoding="utf-8", newline="\n")
    for path, original, replacement in (
        (variant_source / "configure",
         'check_builtin MemoryBarrier windows.h "MemoryBarrier()"',
         'check_builtin MemoryBarrier bcc64x-memory-barrier.h "MemoryBarrier()" -I.buildengine'),
        (variant_source / "compat/atomics/win32/stdatomic.h",
         "#include <windows.h>\n", "#include <windows.h>\n" + fence),
    ):
        contents = path.read_text(encoding="utf-8")
        if contents.count(original) != 1:
            raise RuntimeError(f"Unexpected FFmpeg 8.1.4 compatibility anchor: {path}")
        path.write_text(contents.replace(original, replacement, 1),
                        encoding="utf-8", newline="\n")

    pcdir = support / "pkgconfig"
    pcdir.mkdir()
    (support / "tmp").mkdir()

    suffix = "d" if args.configuration == "Debug" else ""
    deps = args.dep
    imports = {}
    include_dirs = []

    def dep(name, libnames, includes=("include",)):
        root = require_dir(deps[name].resolve())
        inc = [require_dir(root / p) for p in includes]
        files = [require_file(root / "lib" / "Win64x" / args.configuration / f)
                 for f in libnames]
        for file in files:
            if file.name in imports and imports[file.name] != file:
                raise RuntimeError(f"Ambiguous import-library name: {file.name}")
            imports[file.name] = file
        return inc, files

    for pcname, package_id, version, names, incs in (
        ("zlib", "zlib", "1.4", [f"libz{suffix}.lib"], ("include",)),
        ("openssl", "openssl", "3.5.10", ["libssl.lib", "libcrypto.lib"], ("include",)),
        ("srt", "srt", "1.5.4", ["libsrt.lib"], ("include",)),
        ("aom", "libaom", "3.15.3", ["libaom_dll.lib"], ("include",)),
        ("libwebp", "libwebp", "1.6.0", ["libwebp.lib"], ("include",)),
        ("libwebpmux", "libwebp", "1.6.0", ["libwebpmux.lib", "libwebp.lib"], ("include",)),
        ("libopenjp2", "openjpeg", "2.5.4", ["libopenjp2.lib"], ("include/openjpeg-2.5",)),
        ("libxml-2.0", "libxml2", "2.15.4", [f"libxml2{suffix}.lib"], ("include", "include/libxml2")),
    ):
        inc, libs = dep(package_id, names, incs)
        write_pc(pcdir / f"{pcname}.pc", pcname, version, inc, libs)

    # These two upstream configure probes use hardcoded -lbz2/-llzma
    # rather than pkg-config. Select the existing exact variant artifacts.
    bzinc, bzlibs = dep("bzip2", [f"libbzip2{suffix}.lib"])
    xzinc, xzlibs = dep("xz", ["liblzma.lib"])
    include_dirs += bzinc + xzinc

    # Mirror the established C and C++ BCC64X toolchain include contract.
    c_system = [
        bds / "include", bds / "lib/clang/20/include",
        bds / "include/x86_64-w64-mingw32", bds / "include/windows/sdk",
        bds / "include/windows/rtl",
    ]
    cxx_system = [c_system[0], bds / "include/x86_64-w64-mingw32/c++/v1", *c_system[1:]]
    for driver, dirs in (("cc", c_system), ("cxx", cxx_system)):
        flags = " ".join("-isystem " + shell_path(require_dir(p)) for p in dirs)
        flags += " " + " ".join("-I" + shell_path(p) for p in include_dirs)
        write_script(support / driver, [
            f'exec {shell_path(bcc)} {flags} "$@"',
        ])

    # All links, including configure probes and host generators, use BCC64X.
    # Translate upstream's -shared target to BCC64X -tD and force the dynamic
    # RTL for both forms. The compiler's normal runtime libraries follow the
    # managed UCRT compatibility archive, just as in bcc64x-rules.cmake.
    # Make the explicit import inputs immune to ambient library-search paths.
    link = [
        'mode=-tC',
        'for arg do if [ "$arg" = "-shared" ]; then mode=-tD; fi; done',
        'count=$#',
        'while [ "$count" -gt 0 ]; do',
        '  arg=$1; shift; count=$((count - 1))',
        '  case "$arg" in',
        '    -shared) continue ;;',
        '    -static|-tD|-tC|-tW|-tR) echo "Unexpected FFmpeg link mode: $arg" >&2; exit 1 ;;',
        f'    -lbz2) set -- "$@" {shell_path(bzlibs[0])} ;;',
        f'    -llzma) set -- "$@" {shell_path(xzlibs[0])} ;;',
        f'    -lz) set -- "$@" {shell_path(imports[f"libz{suffix}.lib"])} ;;',
        f'    -lssl) set -- "$@" {shell_path(imports["libssl.lib"])} ;;',
        f'    -lcrypto) set -- "$@" {shell_path(imports["libcrypto.lib"])} ;;',
        f'    -lopenjp2) set -- "$@" {shell_path(imports["libopenjp2.lib"])} ;;',
    ]
    for name, file in imports.items():
        link.append(f'    -l:{name}) set -- "$@" {shell_path(file)} ;;')
    # FFmpeg emits a plain @file containing object names. BCC64X must
    # consume a complete driver response, not forward a nested @file to LLD.
    # Use the established GNU tokenization and forward-slash path convention.
    shutil.copyfile(Path(__file__).with_name("link-bcc64x.py"),
                    support / "link-bcc64x.py")
    link += [
        '    *) set -- "$@" "$arg" ;;',
        '  esac',
        'done',
        f'exec {shell_path(Path(sys.executable))} .buildengine/link-bcc64x.py {shell_path(bcc)} "$mode" -tR "$@" {shell_path(compat)}',
    ]
    write_script(support / "link", link)

    # The upstream response-file probe supplies @/dev/null, which is not a
    # native Windows filename. Preserve its meaning for native llvm-ar.
    (support / "empty.rsp").touch()
    write_script(support / "ar", [
        'count=$#',
        'while [ "$count" -gt 0 ]; do',
        '  arg=$1; shift; count=$((count - 1))',
        '  case "$arg" in @/dev/null) arg=@.buildengine/empty.rsp ;; esac',
        '  set -- "$@" "$arg"',
        'done',
        f'exec {shell_path(ar)} "$@"',
    ])

    # Native pkg-config-lite uses Windows path-list semantics. Do not read
    # any host/ambient .pc files, including unrelated BuildEngine packages.
    write_script(support / "pkg-config", [
        f'export PKG_CONFIG_LIBDIR={shell_path(pcdir)}',
        'export PKG_CONFIG_PATH=',
        'export PKG_CONFIG_DIR=',
        'export PKG_CONFIG_SYSROOT_DIR=',
        f'exec {shell_path(args.pkg_config)} "$@"',
    ])

    for name, path in (("nm", args.nm), ("ranlib", args.ranlib),
                       ("nasm", args.nasm), ("windres", args.windres)):
        write_script(support / name, [f'exec {shell_path(path)} "$@"'])

    # BuildEngine centrally validates the managed tools; do not repeat banners.

    cfg = args.configuration
    libdir = package / "lib" / "Win64x" / cfg
    bindir = package / "bin" / "Win64x" / cfg
    options = [
        "--target-os=mingw32", "--arch=x86_64", "--enable-asm", "--enable-x86asm",
        "--cc=./.buildengine/cc", "--cxx=./.buildengine/cxx",
        "--host-cc=./.buildengine/cc", "--host-ld=./.buildengine/link",
        "--ld=./.buildengine/link", "--as=./.buildengine/cc",
        "--ar=./.buildengine/ar", "--nm=./.buildengine/nm -g",
        "--ranlib=./.buildengine/ranlib", "--windres=./.buildengine/windres",
        "--x86asmexe=./.buildengine/nasm",
        "--pkg-config=./.buildengine/pkg-config",
        "--ln_s=cp -a", "--enable-response-files",
        f"--prefix={package.as_posix()}",
        f"--bindir={bindir.as_posix()}", f"--shlibdir={bindir.as_posix()}",
        f"--libdir={libdir.as_posix()}", f"--incdir={(package / 'include').as_posix()}",
        f"--pkgconfigdir={(libdir / 'pkgconfig').as_posix()}",
        "--enable-shared", "--disable-static", "--disable-autodetect",
        "--disable-gpl", "--disable-version3", "--disable-nonfree",
        "--enable-network", "--enable-w32threads", "--disable-pthreads", "--disable-iconv",
        "--enable-openssl", "--enable-libsrt", "--enable-zlib",
        "--enable-bzlib", "--enable-lzma", "--enable-libaom",
        "--enable-libwebp", "--enable-libopenjpeg", "--enable-libxml2",
        "--disable-ffplay", "--disable-doc", "--disable-stripping",
    ]
    if cfg == "Debug":
        options += ["--enable-debug=3", "--disable-optimizations", "--extra-cflags=-O0"]
    else:
        options += ["--disable-debug", "--extra-cflags=-DNDEBUG"]

    # Invoke upstream configure with its own shell. A native make is then
    # invoked by BuildEngine (parallel budget controlled by its target action).
    subprocess.run([str(bash), "-c", "chmod +x .buildengine/cc .buildengine/cxx "
                    ".buildengine/link .buildengine/ar .buildengine/pkg-config "
                    ".buildengine/nm .buildengine/ranlib .buildengine/nasm "
                    ".buildengine/windres compat/windows/makedef ffbuild/*.sh"],
                   cwd=variant_source, check=True)
    env = os.environ.copy()
    env["TMPDIR"] = ".buildengine/tmp"
    result = subprocess.run([str(bash), "./configure", *options], cwd=variant_source,
                            env=env, check=False)
    if result.returncode:
        config_log = variant_source / "ffbuild/config.log"
        if config_log.is_file():
            print(config_log.read_text(encoding="utf-8", errors="replace"), flush=True)
        result.check_returncode()

    macros = (variant_source / "config.h").read_text(encoding="utf-8") + "\n"
    macros += (variant_source / "config_components.h").read_text(encoding="utf-8")
    required = (
        "CONFIG_SHARED", "CONFIG_OPENSSL", "CONFIG_LIBSRT", "CONFIG_ZLIB",
        "CONFIG_BZLIB", "CONFIG_LZMA", "CONFIG_LIBAOM", "CONFIG_LIBWEBP",
        "CONFIG_LIBOPENJPEG", "CONFIG_LIBXML2", "CONFIG_LIBSRT_PROTOCOL",
        "CONFIG_HTTPS_PROTOCOL", "CONFIG_LIBWEBP_ANIM_ENCODER",
        "CONFIG_FFMPEG", "CONFIG_FFPROBE",
    )
    disabled = ("CONFIG_STATIC", "CONFIG_GPL", "CONFIG_VERSION3", "CONFIG_NONFREE")
    # CONFIG_SHARED/STATIC and program flags are also emitted in config.mak;
    # upstream's configure headers omit non-exported make-only flags.
    mak = (variant_source / "ffbuild/config.mak").read_text(encoding="utf-8")
    for flag in required:
        if not re.search(rf"^#define {flag} 1$", macros, re.M) and not re.search(rf"^{flag}=yes$", mak, re.M):
            raise RuntimeError(f"FFmpeg required feature disabled: {flag}")
    for flag in disabled:
        if re.search(rf"^#define {flag} 1$", macros, re.M) or re.search(rf"^{flag}=yes$", mak, re.M):
            raise RuntimeError(f"FFmpeg forbidden feature enabled: {flag}")
    if not re.search(r'^#define FFMPEG_LICENSE "LGPL version 2\.1 or later"$', macros, re.M):
        raise RuntimeError("FFmpeg license profile is not LGPL-2.1-or-later")
    for flag in ("ARCH_X86_64", "HAVE_X86ASM", "HAVE_W32THREADS"):
        if not re.search(rf"^#define {flag} 1$", macros, re.M) and not re.search(rf"^{flag}=yes$", mak, re.M):
            raise RuntimeError(f"FFmpeg native architecture/thread feature disabled: {flag}")
    print(f"FFmpeg {cfg}: confirmed configure feature and license gates", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ("source", "build", "package", "bcc64x", "bds", "bash", "ar",
                "ranlib", "nasm", "windres", "pkg-config", "make", "dlltool", "nm", "ucrt"):
        parser.add_argument("--" + key, required=True, type=Path)
    parser.add_argument("--configuration", choices=("Release", "Debug"), required=True)
    parser.add_argument("--dependency", action="append", required=True, metavar="ID=PATH")
    args = parser.parse_args()
    args.dep = {key: Path(value) for key, value in (x.split("=", 1) for x in args.dependency)}
    configure(args)


if __name__ == "__main__":
    main()
