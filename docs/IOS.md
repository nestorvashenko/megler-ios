# Megler for iOS

Megler runs Android apps on jailbroken 32-bit ARM devices running iOS 6 or later. An app's `armeabi-v7a` code runs on the device's processor; Megler provides the Android linker, C library, JNI, Java runtime, graphics and audio interfaces around it.

## Requirements

- A jailbroken iPhone or iPad. Megler loads and relocates native code, which iOS permits only with a jailbreak.
- The iOS package targets ARMv7, iOS 6.0+, and uses `iPhoneOS6.1.sdk`.
- Java-only apps need the Android runtime files in `/var/mobile/Library/Megler/android`.

## Use

Install `packages/Megler_iOS.deb` with Cydia, Filza, or `dpkg -i` over SSH. Copy APKs to `/var/mobile/Media/Megler` or open an APK from Safari or Mail. Each Android app appears as a separate iOS app. Megler's log is `/var/mobile/Library/Megler/megler.log`.

## Build

Install `meow`, its Theos ARMv7 toolchain and `iPhoneOS6.1.sdk`. Fetch SQLite and build:

```bash
bash tools/sqlite-fetch.sh
meow doctor
meow build ios-package -j 8
```

The package is written to `packages/Megler_iOS.deb`. Core and shell build settings are in [`../meow.toml`](../meow.toml). The SQLite amalgamation is fetched and checked by `tools/sqlite-fetch.sh` into the ignored `build/sqlite/` directory.

For the device-side core self-test, install the package and open **Tests** in Megler. Its log is `megler.log` in the same directory.
