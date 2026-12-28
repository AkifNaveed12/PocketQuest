#!/usr/bin/env bash
# Fails if the release APK gains a permission, drops its target SDK, or breaks 16 KB page support.
set -euo pipefail
apk=$1
sdk=${ANDROID_HOME:?ANDROID_HOME is not set}
tools=$(ls -d "$sdk"/build-tools/*/ | sort -V | tail -1)

# Biometric entries come from local_auth (app lock); the last is AndroidX's private receiver guard.
allowed='android.permission.USE_BIOMETRIC
android.permission.USE_FINGERPRINT
.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'

info=$("${tools}aapt2" dump badging "$apk" | tr -d '\r')
permissions=$(sed -n "s/^uses-permission[^:]*: name='\([^']*\)'.*/\1/p" <<<"$info")
extra=$(grep -vF "$allowed" <<<"$permissions" || true)
if [[ -n $extra ]]; then
  echo "Unexpected permissions:"; echo "$extra"; exit 1
fi

target=$(sed -n "s/^targetSdkVersion:'\([0-9]*\)'.*/\1/p" <<<"$info")
if ((target < 36)); then
  echo "targetSdk $target is below Google Play's minimum of 36"; exit 1
fi

"${tools}zipalign" -c -P 16 4 "$apk" || { echo "APK is not aligned for 16 KB pages"; exit 1; }

# zipalign only checks the zip; each 64-bit library's LOAD segments must be aligned too.
python3 - "$apk" <<'PY'
import struct, sys, zipfile
bad = []
with zipfile.ZipFile(sys.argv[1]) as z:
    for name in z.namelist():
        if not name.endswith(".so") or not name.startswith(("lib/arm64-v8a/", "lib/x86_64/")):
            continue
        elf = z.read(name)
        phoff, = struct.unpack_from("<Q", elf, 32)
        size, count = struct.unpack_from("<HH", elf, 54)
        for i in range(count):
            at = phoff + i * size
            if struct.unpack_from("<I", elf, at)[0] == 1 and struct.unpack_from("<Q", elf, at + 48)[0] < 16384:
                bad.append(name)
                break
        print("checked", name)
if bad:
    sys.exit("Not built for 16 KB pages: " + ", ".join(bad))
PY

echo "OK: targetSdk $target; permissions: $(tr '\n' ' ' <<<"$permissions")"
