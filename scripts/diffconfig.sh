#!/bin/sh
CONFIG="$1"
CONFIG="${CONFIG:=.config}"
make ./scripts/config/conf >/dev/null || { make ./scripts/config/conf; exit 1; }
grep \^CONFIG_TARGET_ "$CONFIG" | head -n3 > tmp/.diffconfig.head
grep \^CONFIG_TARGET_DEVICE_ "$CONFIG" >> tmp/.diffconfig.head
grep '^CONFIG_ALL=y' "$CONFIG" >> tmp/.diffconfig.head
grep '^CONFIG_ALL_KMODS=y' "$CONFIG" >> tmp/.diffconfig.head
grep '^CONFIG_ALL_NONSHARED=y' "$CONFIG" >> tmp/.diffconfig.head
grep '^CONFIG_DEVEL=y' "$CONFIG" >> tmp/.diffconfig.head
grep '^CONFIG_TOOLCHAINOPTS=y' "$CONFIG" >> tmp/.diffconfig.head
grep '^CONFIG_BUSYBOX_CUSTOM=y' "$CONFIG" >> tmp/.diffconfig.head
grep '^CONFIG_TARGET_PER_DEVICE_ROOTFS=y' "$CONFIG" >> tmp/.diffconfig.head
./scripts/config/conf --defconfig=tmp/.diffconfig.head -w tmp/.diffconfig.stage1 Config.in >/dev/null
./scripts/kconfig.pl '>+' tmp/.diffconfig.stage1 "$CONFIG" >> tmp/.diffconfig.head
./scripts/config/conf --defconfig=tmp/.diffconfig.head -w tmp/.diffconfig.stage2 Config.in >/dev/null
./scripts/kconfig.pl '>' tmp/.diffconfig.stage2 "$CONFIG" >> tmp/.diffconfig.head
cat tmp/.diffconfig.head
rm -f tmp/.diffconfig tmp/.diffconfig.head
