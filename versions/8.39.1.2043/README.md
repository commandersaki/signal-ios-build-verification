# Signal iOS 8.39.1 (build 2043)

**Result:** the compiled code (`__TEXT,__text`) of all 21 binaries in the App Store app is **byte-identical** to a local build of tag [`8.39.1.2043`](https://github.com/signalapp/Signal-iOS/tree/8.39.1.2043) with Xcode 27.2 (27B52). The remaining differences are:
- the signature-size field in every binary (1–2 bytes each)
- the UUID and linker GOT-slot order in `SignalServiceKit` and `MobileCoinCore`, where every stub still resolves to the same target
- build metadata in plists
- the app icons, rasterised at build time (at most 1/255 per channel)

The four prebuilt native libraries are all accounted for. libsignal `v0.108.1` is a new pin and was rebuilt from source and matched byte for byte. RingRTC `v2.75.0` and WebRTC `8037e` carry over from 8.38, and libmobilecoin `6.0.2` carries over from 8.36. This release is fully reproducible from public source. That says nothing about whether the source itself is trustworthy.

- Report: [`report.pdf`](report.pdf) (source: [`report.typ`](report.typ))
- Decrypted IPA: [`signal-8.39.1.2043` release](https://github.com/commandersaki/signal-ios-build-verification/releases/tag/signal-8.39.1.2043)
- Outputs: [`out/`](out/), prebuilt libraries: [`out/deps/`](out/deps/)
