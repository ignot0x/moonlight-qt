#!/bin/zsh
# Builds "Moonlight DynRes.app" (self-contained) into app/
set -e
export PATH="/opt/homebrew/opt/qt/bin:$PATH"
cd "$(dirname "$0")"

qmake6 moonlight-qt.pro > /dev/null
make release -j"$(sysctl -n hw.ncpu)" > build.log 2>&1 || { grep -E "error:" build.log; exit 1; }

cd app
rm -rf "Moonlight DynRes.app"
macdeployqt Moonlight.app -qmldir=gui > /dev/null 2>&1 || true
# Don't fall back to Homebrew's Qt at runtime (it would get loaded twice)
install_name_tool -delete_rpath /opt/homebrew/lib Moonlight.app/Contents/MacOS/Moonlight 2>/dev/null || true
mv Moonlight.app "Moonlight DynRes.app"
codesign --force --deep -s - "Moonlight DynRes.app" > /dev/null 2>&1
git -C .. checkout -- app/Info.plist 2>/dev/null || true
echo "Built: $(pwd)/Moonlight DynRes.app"
