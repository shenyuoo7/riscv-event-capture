#!/bin/sh
set -eu
here=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
root=$(CDPATH='' cd -- "$here/vendor/neorv32" && pwd)
build=$(mktemp -d)
trap 'rm -r -- "$build"' EXIT
# The GHDL library index accepts ASCII paths. Analyze local copies so the
# script works from source checkouts whose directory names contain Unicode.
cp "$root/rtl/core/neorv32_package.vhd" "$root/rtl/core/neorv32_cfs.vhd" \
   "$here/cfs_event_fifo.vhd" "$here/tb_cfs_event_fifo.vhd" "$build"
cd "$build"
ghdl -a --std=08 --work=neorv32 neorv32_package.vhd
ghdl -a --std=08 --work=neorv32 neorv32_cfs.vhd cfs_event_fifo.vhd
ghdl -a --std=08 tb_cfs_event_fifo.vhd
ghdl -r --std=08 tb_cfs_event_fifo --assert-level=error
