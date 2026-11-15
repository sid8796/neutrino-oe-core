SUMMARY = "JSON decoder and encoder for Lua"
HOMEPAGE = "https://github.com/rxi/json.lua"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://LICENSE;md5=886c649646d07eb7299f0528809b968b"

SRC_URI = "git://github.com/rxi/json.lua.git;protocol=https;branch=master"
SRCREV = "d1e3b0f5d0f3d3493c7dadd0bb54135507fcebd7"
S = "${WORKDIR}/git"
PR = "r1"

SRC_URI += "file://0001-support-ni-json-method-calls.patch"

inherit allarch

do_compile[noexec] = "1"

do_install() {
    install -D -m 0644 "${S}/json.lua" "${D}${datadir}/lua/5.4/json.lua"
}

FILES:${PN} = "${datadir}/lua/5.4/json.lua"
