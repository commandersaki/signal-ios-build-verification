# Prebuilt native libraries (Signal iOS 8.41)

Each changed pin was rebuilt with [`verify/deps/build_*.sh`](../../../../verify/deps/) and compared with the pinned prebuild (device slice, `aarch64-apple-ios` / `ios-arm64`). Unchanged pins carry over their earlier result.

| Library | Pinned artifact (checksum) | Result |
|---|---|---|
| libsignal `v0.109.2` | `libsignal-client-ios-build-v0.109.2.xcframework.zip` (`34a81f55…e0ba`) | rebuilt, byte-identical: 805/805 members, SHA-256 `615dd7dd…2711` |
| RingRTC `v2.77.0` | `ringrtc-ios-build-v2.77.0.xcframework.zip` (`66f43edd…a9de`) | unchanged from 8.40; byte-identical rebuild carried over |
| WebRTC `8037h` | `webrtc-8037h-ios-release.xcframework.zip` (`239f7500…375f`) | unchanged from 8.40; rebuild (`__TEXT,__text` byte-identical) carried over |
| libmobilecoin `6.0.2` | `libmobilecoin-ios-build-v6.0.2.zip` (`bd99aff5…bf26`) | unchanged from 8.36; byte-identical rebuild carried over |

Details:

- **libsignal `v0.109.2`** was rebuilt with `build_libsignal.sh v0.109.2` (Rust 1.98.1 from the tag's `rust-toolchain`, Xcode 16.4 (16F6) at `/Applications/Xcode_16.4.app`, both as recorded in the prebuild's strings) and is byte-identical to the `ios-arm64/libsignal_ffi.a` in the pinned XCFramework: [`libsignal-v0.109.2_compare.json`](libsignal-v0.109.2_compare.json), 805/805 members, symbol table and whole file identical, SHA-256 `615dd7dda4f8ebb05db7cd19bfb8da05474bdb27c459344c064a384c6e392711`. As for 8.39.1 and 8.40, the prebuild's `/Applications/Xcode_26.2.app` strings come only from Rust's precompiled `compiler_builtins` objects in the rustup 1.98.1 iOS standard library, and the rebuild reproduces them unchanged.

- **RingRTC `v2.77.0`** and the **WebRTC `8037h`** it pins have the same pins and checksums as in 8.40, and the `SignalRingRTC` and `WebRTC` binaries' `__TEXT,__text` hashes are the same as there ([`text_sha256.txt`](../residuals/text_sha256.txt)). See [`versions/8.40.0.2057/out/deps/`](../../../8.40.0.2057/out/deps/).

- **libmobilecoin `6.0.2`** is pinned to exactly the binary verified for 8.35.1 and 8.36; MobileCoin-Swift (`6.0.3-signal.1`) is unchanged from 8.37. See [`versions/8.36.0.1981/out/deps/`](../../../8.36.0.1981/out/deps/).
