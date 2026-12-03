# Prebuilt native libraries (Signal iOS 8.39.1)

Each changed pin was rebuilt with [`verify/deps/build_*.sh`](../../../../verify/deps/) and compared with the pinned prebuild (device slice, `aarch64-apple-ios` / `ios-arm64`). Unchanged pins carry over their earlier result.

| Library | Pinned artifact (checksum) | Result |
|---|---|---|
| libsignal `v0.108.1` | `libsignal-client-ios-build-v0.108.1.xcframework.zip` (`1a1ebf8b…96cb`) | rebuilt, byte-identical: 805/805 members, SHA-256 `9076199e…cd97` |
| RingRTC `v2.75.0` | `ringrtc-ios-build-v2.75.0.xcframework.zip` (`937d04db…ed19`) | unchanged from 8.38; byte-identical rebuild carried over |
| WebRTC `8037e` | `webrtc-8037e-ios-release.xcframework.zip` (`84f36bd3…e4cb`), via RingRTC `v2.75.0` | unchanged from 8.38; rebuild (`__TEXT,__text` byte-identical, only `LC_UUID` differs) carried over |
| libmobilecoin `6.0.2` | `libmobilecoin-ios-build-v6.0.2.zip` (`bd99aff5…bf26`) | unchanged from 8.36; byte-identical rebuild carried over |

Details:

- **libsignal `v0.108.1`** was rebuilt with `build_libsignal.sh v0.108.1` (Rust 1.98.1 from the tag's `rust-toolchain`, Xcode 16.4 (16F6) at `/Applications/Xcode_16.4.app`, both as recorded in the prebuild's strings) and is byte-identical to the `ios-arm64/libsignal_ffi.a` in the pinned XCFramework: [`libsignal-v0.108.1_compare.json`](libsignal-v0.108.1_compare.json), 805/805 members, symbol table and whole file identical, SHA-256 `9076199e7860f66ebd9c1c8d719a3123f6bc15ae800052aff7e9bdfc9ed7cd97`. The prebuild also mentions `/Applications/Xcode_26.2.app`. Those strings are only in Rust's precompiled `compiler_builtins` objects, which ship with the rustup 1.98.1 iOS standard library. They are not part of libsignal's own build, and the rebuild reproduces them unchanged.

- **RingRTC `v2.75.0`** and **WebRTC `8037e`** have the same pin and checksum as in 8.38. See [`versions/8.38.0.2011/out/deps/`](../../../8.38.0.2011/out/deps/). The `WebRTC` binary's `__TEXT,__text` in this App Store app has the same SHA-256 as in 8.38 and as the 8.38 rebuild (`bd69e43a…506a`, [`text_sha256.txt`](../residuals/text_sha256.txt)).

- **libmobilecoin `6.0.2`** is pinned to exactly the binary verified for 8.35.1 and 8.36; MobileCoin-Swift (`6.0.3-signal.1`) is unchanged from 8.37. See [`versions/8.36.0.1981/out/deps/`](../../../8.36.0.1981/out/deps/).
