#!/bin/sh
# Builds build/mdview.app. With --install, also puts it in ~/Applications and the mdview command in ~/.local/bin.
set -e
cd "$(dirname "$0")"
swift build -c release
app=build/mdview.app
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp .build/release/mdview "$app/Contents/MacOS/"
cp Resources/Info.plist "$app/Contents/"
cp -R Resources/page.html Resources/page.js Resources/style.css Resources/vendor "$app/Contents/Resources/"
codesign --force --sign - "$app"
if [ "$1" = "--install" ]; then
  mkdir -p ~/Applications ~/.local/bin
  ditto "$app" ~/Applications/mdview.app
  install -m 755 bin/mdview ~/.local/bin/mdview
  echo "Installed ~/Applications/mdview.app and ~/.local/bin/mdview"
fi
