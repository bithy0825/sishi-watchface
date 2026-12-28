#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

# Support both a system SDK and the optional local development sandbox.
if [[ -z "${CIQ_HOME:-}" && -x "$ROOT/sdk/current/bin/monkeyc" ]]; then
    export CIQ_HOME="$ROOT/sdk/current"
    if [[ -d "$ROOT/.home/.Garmin/ConnectIQ" ]]; then
        export HOME="$ROOT/.home" TMPDIR="$ROOT/.tmp"
        mkdir -p "$TMPDIR"
        export JAVA_TOOL_OPTIONS="${JAVA_TOOL_OPTIONS:-} -Duser.home=$HOME -Djava.io.tmpdir=$TMPDIR"
    fi
fi
if [[ -n "${CIQ_HOME:-}" ]]; then
    export CIQ_SDK_HOME="$CIQ_HOME" PATH="$CIQ_HOME/bin:$PATH"
fi
if [[ -d "$ROOT/tools/jdk-17/Contents/Home" ]]; then
    export JAVA_HOME="$ROOT/tools/jdk-17/Contents/Home"
fi
if [[ -n "${JAVA_HOME:-}" ]]; then export PATH="$JAVA_HOME/bin:$PATH"; fi
key="${CIQ_KEY:-$ROOT/developer_key.der}"
command -v monkeyc >/dev/null || { echo 'Set CIQ_HOME or add monkeyc to PATH.' >&2; exit 1; }
[[ -r "$key" ]] || { echo 'Set CIQ_KEY to your own Connect IQ .der signing key.' >&2; exit 1; }
mkdir -p build

name="${1:-sishi}"
case "${2:-release}" in
    release) flags=(-r -O 2p) ;;
    debug) flags=(-O 1) ;;
    test) flags=(-t -O 2p) ;;
    *) printf 'Mode must be release, debug or test.\n' >&2; exit 2 ;;
esac
if [[ "$name" == *[!A-Za-z0-9_.-]* ]]; then
    printf 'Output name may contain only letters, numbers, dot, underscore and dash.\n' >&2
    exit 2
fi
[[ "$name" == *.prg ]] || name="$name.prg"

monkeyc \
    -f monkey.jungle \
    -d venu441mm \
    -o "build/$name" \
    -w -l 3 "${flags[@]}" \
    -y "$key"
printf 'Built %s/build/%s for venu441mm.\n' "$ROOT" "$name"
