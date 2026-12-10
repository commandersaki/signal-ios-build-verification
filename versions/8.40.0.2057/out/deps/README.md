# Prebuilt native libraries (Signal iOS 8.40)

Each changed pin was rebuilt with [`verify/deps/build_*.sh`](../../../../verify/deps/) and compared with the pinned prebuild (device slice, `aarch64-apple-ios` / `ios-arm64`). Unchanged pins carry over their earlier result.

| Library | Pinned artifact (checksum) | Result |
|---|---|---|
| libsignal `v0.108.8` | `libsignal-client-ios-build-v0.108.8.xcframework.zip` (`97873a49…adae`) | rebuilt, byte-identical: 805/805 members, SHA-256 `34655fba…a3f6` |
| RingRTC `v2.77.0` | `ringrtc-ios-build-v2.77.0.xcframework.zip` (`66f43edd…a9de`) | rebuilt, byte-identical: 579/579 members, SHA-256 `8a1226bb…0e3b` |
| WebRTC `8037h` | `webrtc-8037h-ios-release.xcframework.zip` (`239f7500…375f`) | rebuilt, `__TEXT,__text` byte-identical; whole arm64 binary differs only in the 16-byte `LC_UUID` |
| libmobilecoin `6.0.2` | `libmobilecoin-ios-build-v6.0.2.zip` (`bd99aff5…bf26`) | unchanged from 8.36; byte-identical rebuild carried over |

Details:

- **libsignal `v0.108.8`** was rebuilt with `build_libsignal.sh v0.108.8` (Rust 1.98.1 from the tag's `rust-toolchain`, Xcode 16.4 (16F6) at `/Applications/Xcode_16.4.app`, both as recorded in the prebuild's strings) and is byte-identical to the `ios-arm64/libsignal_ffi.a` in the pinned XCFramework: [`libsignal-v0.108.8_compare.json`](libsignal-v0.108.8_compare.json), 805/805 members, symbol table and whole file identical, SHA-256 `34655fbafb574cc83e7352019367f856ec5b52b6f3a9b646a5bdc9419bb6a3f6`. As for 8.39.1, the prebuild's `/Applications/Xcode_26.2.app` strings come only from Rust's precompiled `compiler_builtins` objects in the rustup 1.98.1 iOS standard library, and the rebuild reproduces them unchanged.

- **RingRTC `v2.77.0`** was rebuilt with `build_ringrtc.sh v2.77.0` (Rust 1.97.1, Xcode 26.2 (17C52) at `/Applications/Xcode_26.2.app`, as recorded in the prebuild's strings) and is byte-identical to the `ios-arm64/libringrtc.a` in the pinned XCFramework: [`ringrtc-v2.77.0_compare.json`](ringrtc-v2.77.0_compare.json), 579/579 members, symbol table and whole file identical, SHA-256 `8a1226bb69052bd5410f351f915ba4af925167370a99ad09d1885dd375a90e3b`.

- **WebRTC `8037h`** (signalapp/webrtc tag `8037h`, commit `f2db855`) was rebuilt with `build_webrtc.sh` (Xcode 26.1.1 (17B100) at `/Applications/Xcode_26.1.1.app`, matching the prebuild's `build_env.txt`). The pinned zip's SHA-256 matches `ios-xcframework` in RingRTC `v2.77.0`'s `config/webrtc_artifact_checksums.json`. The prebuild's `build_env.txt` names RingRTC commit `561a502` on branch `mutexlox/webrtc-8037h`, which is not public. The rebuild instead used the RingRTC `v2.77.0` checkout; between `13741604` ("Bump to webrtc 8037h", apparently that branch's change as merged publicly) and `v2.77.0`, `bin/` and `config/` differ only in RingRTC's own version number. The rebuilt arm64 slice is the same size as the pinned `WebRTC.framework` and differs only in 8 bytes, all inside the 16-byte `LC_UUID` (build identifier). There is no `radr://5614542` linker marker in either binary. `__TEXT,__text` is byte-identical: SHA-256 `7c146d600f469ca31e99a7736a877ed6bd4d97c1c82a30b88c2b05f948a67cde`, the same hash as the `WebRTC` binary in the App Store app ([`text_sha256.txt`](../residuals/text_sha256.txt)). Comparison: [`webrtc-8037h_bytediff.json`](webrtc-8037h_bytediff.json) (thinned arm64, signatures removed).

- **libmobilecoin `6.0.2`** is pinned to exactly the binary verified for 8.35.1 and 8.36; MobileCoin-Swift (`6.0.3-signal.1`) is unchanged from 8.37. See [`versions/8.36.0.1981/out/deps/`](../../../8.36.0.1981/out/deps/).
