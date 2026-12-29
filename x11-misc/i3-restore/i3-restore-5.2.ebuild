# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..15} )
inherit python-single-r1

DESCRIPTION="Save and restore i3 workspace layouts and running applications"
HOMEPAGE="https://github.com/jdholtz/i3-restore"
SRC_URI="https://github.com/jdholtz/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"
RESTRICT="!test? ( test )"

RDEPEND="
	${PYTHON_DEPS}
	app-misc/jq
	x11-misc/xdotool
	x11-wm/i3
	$(python_gen_cond_dep '
		>=dev-python/psutil-5.9.4[${PYTHON_USEDEP}]
	')
"
BDEPEND="
	${PYTHON_DEPS}
	test? (
		$(python_gen_cond_dep '
			dev-python/psutil[${PYTHON_USEDEP}]
			dev-python/pytest[${PYTHON_USEDEP}]
			dev-python/pytest-mock[${PYTHON_USEDEP}]
		')
	)
"

src_prepare() {
	default

	sed -i "s|^ROOT_DIR=.*|ROOT_DIR=\"${EPREFIX}/usr/libexec/${PN}\"|" i3-save i3-restore || die
	sed -i "s|python3 |\"${PYTHON}\" |" i3-save || die

	# Keep configuration and logs out of the system-wide script directory.
	sed -i 's|^LOG_DIR=.*|LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/i3-restore"|
		/^I3_RESTORE_LOG_FILE=/a export I3_RESTORE_LOG_FILE' utils/common.bash || die
	sed -i -e 's|project_dir = .*|project_dir = os.getenv("XDG_CONFIG_HOME") or os.path.expanduser("~/.config")|' \
		-e 's|project_dir + "/"|project_dir + "/i3-restore/"|' programs/config.py || die
}

src_test() {
	epytest
}

src_install() {
	dobin i3-save i3-restore
	insinto "/usr/libexec/${PN}"
	doins -r VERSION utils
	insinto "/usr/libexec/${PN}/programs"
	doins programs/*.py
	insinto "/usr/libexec/${PN}/programs/plugins"
	doins programs/plugins/*.py
	python_optimize "${ED}/usr/libexec/${PN}/programs"
	dodoc README.md CONFIGURATION.md config.example.json
}

pkg_postinst() {
	elog 'Place optional settings in ${XDG_CONFIG_HOME:-$HOME/.config}/i3-restore/config.json.'
}
