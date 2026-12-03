#!/bin/bash
# Build a OnePlus 7 Pro (guacamole) or OnePlus 7T Pro (hotdog) boot image:
# CI kernel + ADT + shim. Runs on macOS/Linux with python3 and gh; nothing is
# written to the phone.
#
#   BOARD=hotdog tools/guac-mkboot.sh RUN_ID STOCK_boot.img SHIM.Image OUT.img ["extra boot-args"]
#
# RUN_ID: the `xnu` Actions run of this fork (gh run list -w xnu), or the path
# of a kernel file (tools/xnu-local-build.sh builds one on this Mac).
# Default boot-args are the safe first-boot set: no touch/keys/USB drivers
# (their addresses are sweet's), no rd= and no ufsrw, so the kernel never
# touches userdata and stops at "waiting for root device".
# CPUS=N (default 1) sets cpus=; e.g. CPUS=8 tools/guac-mkboot.sh ...
# KEYS=0/1 (default 1, PM8150 keys from 0084), TOUCH=0/1 and USB=0/1/2
# (default 0: still sweet hardware) set sweetkeys/sweettouch/sweetusb.
set -euo pipefail
BOARD=${BOARD:-guacamole}
case "$BOARD" in
guacamole|hotdog) ;;
*) echo "BOARD must be guacamole or hotdog" >&2; exit 1 ;;
esac
[ $# -ge 4 ] || { sed -n '2,11p' "$0"; exit 1; }
# Resolve paths against the caller's directory BEFORE changing into the repo.
abs() { case "$1" in /*) echo "$1" ;; *) echo "$PWD/$1" ;; esac; }
RUN=$1 LOCALK=""
[ -f "$RUN" ] && LOCALK=$(abs "$RUN")
STOCK=$(abs "$2") SHIM=$(abs "$3") OUT=$(abs "$4") EXTRA=${5:-}
[ -f "$STOCK" ] || { echo "stock boot image not found: $STOCK"; exit 1; }
[ -f "$SHIM" ] || { echo "shim Image not found: $SHIM"; exit 1; }
cd "$(dirname "$0")/.."
K=${LOCALK:-xnu/out-$RUN/kernel.development.sweet}
if [ -z "$LOCALK" ] && [ ! -f "$K" ]; then
	gh run download "$RUN" -n xnu-kernel -D "xnu/out-$RUN"
fi
[ -f "$K" ] || { echo "no $K in the artifact"; ls "xnu/out-$RUN"; exit 1; }
mkdir -p shim/out
python3 tools/mkadt.py "shim/out/$BOARD-hi.adt" --highmem --"$BOARD"
# sweettime: this machine's clock now, for the PM8150 RTC's offset (xnu 0133)
ARGS="debug=0xc serial=3 cpus=${CPUS:-1} keepsyms=1 -enable_kprintf_spam -noprogress sweettouch=${TOUCH:-0} sweetkeys=${KEYS:-1} sweetusb=${USB:-0} wdt=-1 sweettime=$(date +%s) $EXTRA"
python3 tools/mkpayload.py "$K" "shim/out/$BOARD-hi.adt" "shim/out/payload-$BOARD.bin" --cmdline "$ARGS"
python3 tools/mkguacboot.py "$STOCK" "$SHIM" "$OUT" --ramdisk "shim/out/payload-$BOARD.bin"
echo "boot-args: $ARGS"
echo "next: fastboot boot $OUT"
