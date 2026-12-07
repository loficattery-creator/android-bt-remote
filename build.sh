#!/usr/bin/env bash

VERSION_CODE="7"
VERSION_NAME="0.0.7"

set -euo pipefail
rm -rf .git/modules/src/rebase-apply
cd src
git am --whitespace=nowarn --keep-non-patch ../patches/*.patch

cp -R ../res/. app/src/main/res/

# Generate Taiwan Traditional Chinese resources using OpenCC's Python API.
python3 -m venv /tmp/opencc-venv
/tmp/opencc-venv/bin/pip install --quiet opencc-python-reimplemented
mkdir -p app/src/main/res/values-zh-rTW app/src/main/res/values-b+zh+Hant+TW
/tmp/opencc-venv/bin/python - <<'PY'
from pathlib import Path
from opencc import OpenCC

source = Path("app/src/main/res/values-zh-rCN/strings.xml")
target = Path("app/src/main/res/values-zh-rTW/strings.xml")
if not source.is_file():
    raise SystemExit(f"Missing Chinese source strings: {source}")
converter = OpenCC("s2twp")
target.write_text(converter.convert(source.read_text(encoding="utf-8")), encoding="utf-8")
Path("app/src/main/res/values-b+zh+Hant+TW/strings.xml").write_text(
    target.read_text(encoding="utf-8"), encoding="utf-8"
)
PY
rm -rf /tmp/opencc-venv
cp app/src/main/res/values-zh-rTW/strings.xml app/src/main/res/values-b+zh+Hant+TW/strings.xml
sed -i 's|applicationId = "[^"]*"|applicationId = "io.github.jqssun.btremote"|' app/build.gradle.kts
sed -i "s|versionCode = [0-9]\+|versionCode = $VERSION_CODE|" app/build.gradle.kts
sed -i 's|versionName = "[^"]*"|versionName = "'"$VERSION_NAME"'"|' app/build.gradle.kts
sed -i 's|Android TV|macOS/iOS/iPadOS/tvOS/Windows/Linux|' app/src/main/res/values*/strings.xml
sed -i 's|<string name="app_name">[^<]*</string>|<string name="app_name">藍牙遙控器</string>|' app/src/main/res/values*/strings.xml
sed -i 's|const val SOURCE_CODE_LINK = "[^"]*"|const val SOURCE_CODE_LINK = "https://github.com/loficattery-creator/android-bt-remote"|' app/src/main/java/com/atharok/btremote/common/utils/Constants.kt
sed -i 's|const val WEB_SITE_LINK = "[^"]*"|const val WEB_SITE_LINK = "https://github.com/loficattery-creator/android-bt-remote"|' app/src/main/java/com/atharok/btremote/common/utils/Constants.kt

# git reset --hard origin/HEAD && git clean -fdx
