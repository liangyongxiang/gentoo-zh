# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop unpacker xdg

MY_PN="claude-code-history-viewer"
DESCRIPTION="Browse and search local AI coding assistant sessions"
HOMEPAGE="https://github.com/jhlee0409/omnilogue"
SRC_URI="
	amd64? (
		https://github.com/jhlee0409/omnilogue/releases/download/v${PV}/Claude.Code.History.Viewer_${PV}_amd64.deb
			-> ${P}-amd64.deb
	)
	https://raw.githubusercontent.com/jhlee0409/omnilogue/v${PV}/LICENSE
		-> ${P}-LICENSE
	https://raw.githubusercontent.com/jhlee0409/omnilogue/v${PV}/src/assets/fonts/ibm-plex-sans/OFL.txt
		-> ${P}-ibm-plex-sans-OFL.txt
	https://raw.githubusercontent.com/jhlee0409/omnilogue/v${PV}/src/assets/fonts/jetbrains-mono/OFL.txt
		-> ${P}-jetbrains-mono-OFL.txt
"
S="${WORKDIR}"

LICENSE="0BSD Apache-2.0 BSD BSD-2 CC0-1.0 ISC MIT MPL-2.0 OFL-1.1 Unicode-3.0 ZLIB public-domain"
SLOT="0"
KEYWORDS="-* ~amd64"

RDEPEND="
	dev-libs/glib:2
	dev-vcs/git
	net-libs/libsoup:3.0
	net-libs/webkit-gtk:4.1
	sys-apps/dbus
	>=sys-libs/glibc-2.34
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3
	x11-misc/xdg-utils
"

QA_PREBUILT="usr/bin/omnilogue"

src_unpack() {
	unpack_deb "${P}-amd64.deb"
}

src_install() {
	newbin "usr/bin/${MY_PN}" omnilogue
	make_desktop_entry --eapi9 omnilogue -n Omnilogue -i omnilogue -c Development \
		-e StartupWMClass=omnilogue

	local size
	for size in 32 128; do
		newicon -s "${size}" "usr/share/icons/hicolor/${size}x${size}/apps/${MY_PN}.png" omnilogue.png
	done
	newicon -s 256 "usr/share/icons/hicolor/256x256@2/apps/${MY_PN}.png" omnilogue.png

	newdoc "${DISTDIR}/${P}-LICENSE" LICENSE
	newdoc "${DISTDIR}/${P}-ibm-plex-sans-OFL.txt" ibm-plex-sans-OFL.txt
	newdoc "${DISTDIR}/${P}-jetbrains-mono-OFL.txt" jetbrains-mono-OFL.txt
}
