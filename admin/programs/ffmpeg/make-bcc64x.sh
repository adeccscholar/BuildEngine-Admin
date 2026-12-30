#!/bin/bash
# Native GNU Make must execute FFmpeg recipes with the managed POSIX shell.
set -eu
make_exe=$(cygpath -m "$1")
shell_exe=$(cygpath -m "$2")
dlltool_exe=$(cygpath -m "$3")
shift 3
# A non-default shell flag sequence prevents GNU Make's direct-exec fast
# path from bypassing the shell for commands such as printf and wrappers.
args=()
for arg in "$@"; do
    case "$arg" in
        *=*) key=${arg%%=*}; value=${arg#*=}; args+=("$key=$(cygpath -m "$value")") ;;
        *) args+=("$arg") ;;
    esac
done
exec "$make_exe" "SHELL=$shell_exe" ".SHELLFLAGS=-o pipefail -c" "DLLTOOL=$dlltool_exe" "${args[@]}"
