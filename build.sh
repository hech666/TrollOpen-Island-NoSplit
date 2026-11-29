#!/bin/sh
set -eu
cd "$(dirname "$0")"
: "${THEOS:?Set THEOS to the pinned roothide/theos checkout}"
[ -d "$THEOS/sdks/iPhoneOS16.5.sdk" ] || { echo 'Missing pinned iPhoneOS16.5.sdk'; exit 1; }
python3 scripts/audit_source.py
python3 scripts/check_audit_guards.py
python3 scripts/check_coexistence.py
python3 scripts/test_macho_classes.py
python3 scripts/check_presentation_fixes.py
make THEOS_PACKAGE_SCHEME=roothide clean
make -j2 THEOS_PACKAGE_SCHEME=roothide FINALPACKAGE=1 package
python3 scripts/verify_deb.py
