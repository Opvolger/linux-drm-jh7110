# Cross-build environment for Debian's kwin (riscv64, Debian 13 trixie) on an x86_64 host.
# The riscv64 build dependencies are installed via multiarch (apt-get build-dep -a riscv64).
FROM debian:trixie
ENV DEBIAN_FRONTEND=noninteractive
RUN sed -i 's/^Types: deb$/Types: deb deb-src/' /etc/apt/sources.list.d/debian.sources && \
	dpkg --add-architecture riscv64 && apt-get update && \
	apt-get install -y --no-install-recommends build-essential crossbuild-essential-riscv64 \
		dpkg-dev devscripts fakeroot quilt ca-certificates && \
	apt-get build-dep -y -a riscv64 kwin && \
	rm -rf /var/lib/apt/lists/*
# build.sh runs `apt-get source` as a normal user: keep the (deb-src) package lists.
# Native Qt6 Core: build.sh builds kwin's own host tool qtwaylandscanner_kde with it
# (Debian's debian/rules passes Qt's qtwaylandscanner instead, which only matters when
# cross-compiling and generates the wrong include names).
RUN apt-get update && apt-get install -y --no-install-recommends qt6-base-dev:amd64
