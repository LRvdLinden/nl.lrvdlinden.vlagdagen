#!/usr/bin/env bash
# App Store-screenshots Vlagdagen BE in de simulator: iPhone 6.3" en iPad 13", in nl en fr.
set -euo pipefail
cd "$(dirname "$0")/.."

OUT=AppStore/raw
BUNDLE=app.lrvdlinden.vlagdagen.be
mkdir -p "$OUT"

python3 Localization/strings.py
xcodegen generate
xcodebuild build -project VlagdagenBE.xcodeproj -scheme VlagdagenBE -configuration Debug \
  -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath build CODE_SIGNING_ALLOWED=NO | tail -n 5
APP=build/Build/Products/Debug-iphonesimulator/VlagdagenBE.app

udid_for() {
  xcrun simctl list devices available -j | python3 -c '
import json,sys,re
name=sys.argv[1]; data=json.load(sys.stdin)["devices"]
cands=[(rt,d) for rt,ds in data.items() if "iOS" in rt for d in ds if d["name"].startswith(name)]
cands.sort(key=lambda x: [int(n) for n in re.findall(r"\d+", x[0])], reverse=True)
print(cands[0][1]["udid"] if cands else "")' "$1"
}

shoot() { # dir udid lang naam args...
  local dir=$1 udid=$2 lang=$3 name=$4; shift 4
  xcrun simctl terminate "$udid" "$BUNDLE" >/dev/null 2>&1 || true
  xcrun simctl launch "$udid" "$BUNDLE" -AppleLanguages "($lang)" -AppleLocale "${lang}_BE" -skipSplash YES "$@" >/dev/null
  sleep 5
  xcrun simctl io "$udid" screenshot --type=png "$OUT/$dir/$lang/$name.png" >/dev/null
  echo "  $dir/$lang/$name"
}

for spec in "iphone:iPhone 16 Pro" "ipad:iPad Pro 13-inch"; do
  dir=${spec%%:*}; name=${spec#*:}
  udid=$(udid_for "$name")
  [ -z "$udid" ] && { echo "::error::Geen simulator voor $name"; exit 1; }
  for lang in nl; do   # afbeeldingen alleen in het Nederlands (keuze Léon)
    echo "== $name ($lang)"
    mkdir -p "$OUT/$dir/$lang"
    xcrun simctl shutdown "$udid" 2>/dev/null || true
    xcrun simctl boot "$udid"
    xcrun simctl bootstatus "$udid" -b >/dev/null
    xcrun simctl spawn "$udid" defaults write -g AppleLanguages -array "$lang"
    xcrun simctl spawn "$udid" defaults write -g AppleLocale -string "${lang}_BE"
    xcrun simctl shutdown "$udid"; xcrun simctl boot "$udid"; xcrun simctl bootstatus "$udid" -b >/dev/null
    xcrun simctl ui "$udid" appearance light
    xcrun simctl status_bar "$udid" override --time "9:41" --dataNetwork wifi --wifiMode active --wifiBars 3 \
      --cellularMode active --cellularBars 4 --batteryState charged --batteryLevel 100
    xcrun simctl install "$udid" "$APP"
    sleep 3
    on="-onboarding.done YES -ui.region all"
    shoot "$dir" "$udid" "$lang" 01-vandaag-ja     $on -demoDate 2027-07-21T09:41 -demoTab today
    shoot "$dir" "$udid" "$lang" 02-aftellen       $on -demoDate 2027-04-10T09:41 -demoTab today
    shoot "$dir" "$udid" "$lang" 03-halfstok       $on -demoDate 2027-02-17T09:41 -demoTab today
    shoot "$dir" "$udid" "$lang" 04-agenda         $on -demoDate 2027-04-10T09:41 -demoTab agenda
    shoot "$dir" "$udid" "$lang" 05-instellingen   $on -demoDate 2027-04-10T09:41 -demoTab settings
    shoot "$dir" "$udid" "$lang" 06-handleiding    $on -demoDate 2027-04-10T09:41 -demoTab guide -demoGuide hoist
    shoot "$dir" "$udid" "$lang" 07-detail         $on -demoDate 2027-11-10T09:41 -demoTab today -demoFlagDay kingsFeast-2027-11-15
    shoot "$dir" "$udid" "$lang" 08-welkom         -onboarding.done NO -demoDate 2027-04-10T09:41
  done
  xcrun simctl shutdown "$udid" || true
done
echo "Klaar: $OUT"
