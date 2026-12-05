# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit systemd unpacker xdg

DESCRIPTION="Offline Chinese voice input for Fcitx 5 and IBus"
HOMEPAGE="https://github.com/LeonardNJU/VocoType-linux"
SRC_URI="
	amd64? (
		https://github.com/LeonardNJU/VocoType-linux/releases/download/v${PV}/vocotype-linux_${PV}-1_amd64.deb
	)
"
S="${WORKDIR}"

LICENSE="Apache-2.0 Boost-1.0 BSD BSD-2 GPL-3 MIT MPL-2.0"
SLOT="0"
KEYWORDS="-* ~amd64"
IUSE="+fcitx ibus"
REQUIRED_USE="|| ( fcitx ibus )"
RESTRICT="strip"

RDEPEND="
	app-i18n/librime:0
	dev-libs/glib:2
	|| (
		dev-libs/openssl-compat:3
		dev-libs/openssl:0/3
	)
	media-libs/alsa-lib
	media-libs/portaudio[alsa]
	net-misc/curl[ssl]
	sys-libs/glibc
	x11-libs/cairo
	x11-libs/gtk+:3[X]
	x11-libs/libX11
	fcitx? ( app-i18n/fcitx:5[server] )
	ibus? (
		app-i18n/ibus
		app-i18n/rime-data
	)
"
BDEPEND="app-arch/zstd"

QA_PREBUILT="
	usr/bin/vocotype-settings
	usr/lib*/fcitx5/vocotype.so
	usr/lib*/vocotype/libfst.so.16
	usr/lib*/vocotype/libfunasr.so
	usr/lib*/vocotype/libglog.so.0.7.0
	usr/lib*/vocotype/libonnxruntime.so.1.23.2
	usr/lib*/vocotype/libonnxruntime_providers_shared.so
	usr/lib*/vocotype/libyaml-cpp.so.0.6.0
	usr/lib*/vocotype/vocotype-core
	usr/lib*/vocotype/vocotype-offline-worker
	usr/lib*/vocotype/vocotype-streaming-worker
	usr/libexec/vocotype-audio-recorder
	usr/libexec/vocotype-ibus-engine
	usr/libexec/vocotype-model-manager
"

src_unpack() {
	unpack_deb "${A}"
}

src_install() {
	local multiarch_dir=usr/lib/x86_64-linux-gnu
	local libdir=/usr/$(get_libdir)
	local flavor=universal
	if ! use ibus; then
		flavor=fcitx5
	elif ! use fcitx; then
		flavor=ibus
	fi

	# Keep the workers and their private libraries together for $ORIGIN and
	# preserve their bytes for the settings center's payload integrity check.
	dodir "${libdir}"
	cp -a "${multiarch_dir}/vocotype" "${ED}${libdir}" || die

	local helper
	for helper in vocotype-core vocotype-offline-worker vocotype-streaming-worker; do
		sed -i "s|/usr/lib/x86_64-linux-gnu/vocotype|${EPREFIX}${libdir}/vocotype|" \
			"usr/libexec/${helper}" || die
	done

	dobin usr/bin/vocotype-settings
	exeinto /usr/libexec
	doexe usr/libexec/vocotype-{audio-recorder,core,model-manager,offline-worker,streaming-worker}

	local desktop=usr/share/applications/io.github.LeonardNJU.VoCoType.Settings.desktop
	sed -i '/^StartupNotify=/a StartupWMClass=Vocotype-settings' "${desktop}" || die
	insinto /usr/share
	doins -r usr/share/{applications,icons,metainfo}

	local marker=usr/share/vocotype/.system-package
	sed -i -e '/^manager=/d' -e "s/^package=.*/package=${PN}/" "${marker}" || die
	if [[ ${flavor} != universal ]]; then
		sed -i "s/^flavor=universal$/flavor=${flavor}/" "${marker}" || die
	fi
	insinto /usr/share/vocotype
	doins usr/share/vocotype/.system-package
	exeinto /usr/share/vocotype/scripts/install/common
	doexe usr/share/vocotype/scripts/install/common/{install,uninstall}-native-user.sh

	if use fcitx; then
		dobin usr/bin/vocotype-fcitx5-{backend,recorder}
		insinto "${libdir}/fcitx5"
		doins "${multiarch_dir}/fcitx5/vocotype.so"
		insinto /usr/share/fcitx5/addon
		doins usr/share/fcitx5/addon/vocotype.conf
		systemd_douserunit usr/lib/systemd/user/vocotype-fcitx5-backend.service
	fi

	if use ibus; then
		exeinto /usr/libexec
		doexe usr/libexec/vocotype-ibus-engine
		insinto /usr/share/ibus/component
		doins usr/share/ibus/component/vocotype.xml
	fi

	gzip -d usr/share/doc/vocotype-linux/{README,CHANGELOG}.md.gz || die
	dodoc usr/share/doc/vocotype-linux/{README.md,CHANGELOG.md,copyright}
	docinto licenses
	dodoc -r usr/share/licenses/vocotype-linux/.
	dodoc "${FILESDIR}"/{glog-COPYING,openfst-COPYING,yaml-cpp-LICENSE}
}

pkg_postinst() {
	xdg_pkg_postinst
	elog "Restart your input method session after installing or upgrading VoCoType."
	elog "Open VoCoType Settings to download the speech recognition models."
}
