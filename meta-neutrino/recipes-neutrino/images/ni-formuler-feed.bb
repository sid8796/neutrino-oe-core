SUMMARY = "Optional packages and IPK feed index for Formuler receivers"
LICENSE = "MIT"

# Use OE-Core package-index to generate Packages and Packages.gz.
require recipes-core/meta/package-index.bb

COMPATIBLE_MACHINE = "^(formuler1|formuler3|formuler4|formuler4turbo)$"

# Packages offered through the feed. Extend this list from local.conf when
# additional optional recipes are added to the project.
FORMULER_FEED_PACKAGES ?= " \
    neutrino-plugin-softcams-oscam-emu \
    neutrino-plugin-softcams-cccam \
    ni-camd-control \
"
DEPENDS += "${FORMULER_FEED_PACKAGES}"
