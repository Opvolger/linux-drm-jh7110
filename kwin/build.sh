#!/bin/bash
# Usage: kwin/build.sh                    (run on the x86_64 build machine)
#
# Cross-builds Debian trixie's kwin source package for riscv64 with our patches from
# kwin/patches/ (added to debian/patches/ as quilt patches) in the docker image
# kwin-cross-riscv64:trixie (kwin/Dockerfile). The debs land in debs/kwin/.
#
# The version gets a local suffix (+jh7110<rev>), so apt sees it as newer than Debian's
# package. Rollback on the board: `sudo apt install --reinstall --allow-downgrades
# kwin-wayland=<debian version> ...` (or `apt-get install kwin-wayland/trixie`).
#
# Only kwin-wayland and its libraries are needed on the board (the patch is in the DRM
# backend, libkwin.so.6). Install with: sudo apt install ./kwin-wayland_*.deb ./kwin-common_*.deb
# ./kwin-data_*.deb ./libkwin6_*.deb (whatever binary packages the source builds).
set -euo pipefail
REV=${PKGREV:-1}
ROOT=$(cd "$(dirname "$0")/.." && pwd)
IMAGE=kwin-cross-riscv64:trixie
OUT=$ROOT/debs/kwin
JOBS=${JOBS:-$(nproc)}

docker build -t "$IMAGE" "$ROOT/kwin"
mkdir -p "$OUT" "$ROOT/kwin/src"

docker run --rm -u "$(id -u):$(id -g)" -e HOME=/tmp -e REV="$REV" -e JOBS="$JOBS" \
	-v "$ROOT/kwin:/kwin" -v "$OUT:/out" -w /kwin/src "$IMAGE" bash -euc '
	rm -rf kwin-* kwin_*
	apt-get source --download-only kwin
	dpkg-source -x kwin_*.dsc
	cd kwin-*/
	for p in /kwin/patches/*.patch; do
		cp "$p" debian/patches/
		basename "$p" >> debian/patches/series
	done
	QUILT_PATCHES=debian/patches quilt push -a
	QUILT_PATCHES=debian/patches quilt pop -a
	# Native qtwaylandscanner_kde (kwin source, standalone project) for the cross build
	cmake -S src/wayland/tools -B /tmp/qtws -DCMAKE_PREFIX_PATH=/usr/lib/x86_64-linux-gnu/cmake >/dev/null
	cmake --build /tmp/qtws -j"$JOBS" >/dev/null
	cp /tmp/qtws/qtwaylandscanner_kde /kwin/src/qtwaylandscanner_kde
	sed -i "s|-DQTWAYLANDSCANNER_KDE_EXECUTABLE=[^ ]*|-DQTWAYLANDSCANNER_KDE_EXECUTABLE=/kwin/src/qtwaylandscanner_kde|" debian/rules
	grep -n QTWAYLANDSCANNER_KDE debian/rules
	ver=$(dpkg-parsechangelog -S Version)
	DEBEMAIL=build@localhost DEBFULLNAME=linux-drm-jh7110 \
		dch -b -v "${ver}+jh7110${REV}" -D trixie \
		"Backport f15d304e: check the supported pixel blend mode (JH7110 atomic modesetting)."
	DEB_BUILD_OPTIONS="nocheck parallel=$JOBS" DEB_BUILD_PROFILES="nocheck nodoc" \
		dpkg-buildpackage -a riscv64 -b -us -uc -d
	cp ../*.deb /out/
'
ls -l "$OUT"
