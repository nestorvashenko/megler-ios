# Megler for iOS

Made by [Computershik73](https://github.com/Computershik73).

Megler runs Android apps on jailbroken 32-bit ARM iPhones and iPads running iOS 6 or later. APK Java bytecode and ARM native libraries run inside Megler's Android compatibility layer.

## Build

The iOS build uses `meow`, the Theos ARMv7 toolchain, and `iPhoneOS6.1.sdk`. Install the pinned SQLite amalgamation once, then build the Debian package:

```bash
bash tools/sqlite-fetch.sh
meow doctor
meow build ios-package -j 8
```

The output is `packages/Megler_iOS.deb`. The manifest and package target are in [`meow.toml`](meow.toml); iOS implementation notes are in [`docs/IOS.md`](docs/IOS.md).

The package targets ARMv7 and iOS 6.0+, and is built against iPhoneOS 6.1 SDK. Install it through Cydia/Filza or with `dpkg -i` on a jailbroken device.
