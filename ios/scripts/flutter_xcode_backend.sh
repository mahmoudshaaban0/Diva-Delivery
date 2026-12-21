#!/bin/sh
# Runs Flutter's xcode_backend.sh with the env file of the flavor Xcode is
# building, so an Xcode build or archive never depends on what the last
# `flutter run` / `pub get` left in Flutter/Generated.xcconfig.
#
# The flavor comes from the build configuration name (Release-prod -> prod,
# Debug-dev -> dev). DART_DEFINES is rebuilt from env/<flavor>.json plus
# FLUTTER_APP_FLAVOR (read by `appFlavor` in main.dart). A configuration with
# no flavor (plain Debug/Release) is passed through unchanged.

case "$CONFIGURATION" in
  *-*) flavor="${CONFIGURATION##*-}" ;;
  *) flavor="" ;;
esac

if [ -n "$flavor" ]; then
  env_file="$SRCROOT/../env/$flavor.json"
  if [ ! -f "$env_file" ]; then
    echo "error: env/$flavor.json is missing. Create it from env/example.json." >&2
    exit 1
  fi

  # Parse the JSON with JavaScript for Automation (always on macOS).
  entries=$(/usr/bin/osascript -l JavaScript -e '
    function run(argv) {
      const text = $.NSString.stringWithContentsOfFileEncodingError(argv[0], 4, null).js;
      const json = JSON.parse(text);
      return Object.keys(json).map((k) => k + "=" + json[k]).join("\n");
    }' "$env_file") || {
    echo "error: could not read env/$flavor.json (is it valid JSON?)." >&2
    exit 1
  }

  defines=""
  newline='
'
  old_ifs="$IFS"
  IFS="$newline"
  for entry in $entries "FLUTTER_APP_FLAVOR=$flavor"; do
    encoded=$(printf '%s' "$entry" | /usr/bin/base64)
    defines="${defines:+$defines,}$encoded"
  done
  IFS="$old_ifs"

  export FLAVOR="$flavor"
  export DART_DEFINES="$defines"
  echo "Flutter: flavor '$flavor', dart-defines from env/$flavor.json"
fi

exec /bin/sh "$FLUTTER_ROOT/packages/flutter_tools/bin/xcode_backend.sh" "$@"
