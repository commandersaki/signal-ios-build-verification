# Signal iOS 8.41 (build 2075)

**Result:** the compiled code (`__TEXT,__text`) of all 21 binaries in the App Store app is **byte-identical** to a local build of tag [`8.41.0.2075`](https://github.com/signalapp/Signal-iOS/tree/8.41.0.2075) with Xcode 27.2 (27B52). The remaining differences are:
- the signature-size field in every binary (1–2 bytes each)
- the UUID and linker GOT-slot order in `SignalServiceKit` and `SignalUI`, where every stub still resolves to the same target
- build metadata in plists
- the app icons, rasterised at build time (at most 1/255 per channel)

The four prebuilt native libraries are all accounted for. libsignal `v0.109.2` is the only new pin and was rebuilt from source and matches byte for byte. RingRTC `v2.77.0` and WebRTC `8037h` carry over from 8.40, and libmobilecoin `6.0.2` from 8.36. This release is fully reproducible from public source. That says nothing about whether the source itself is trustworthy.

- Report: [`report.pdf`](report.pdf) (source: [`report.typ`](report.typ))
- Decrypted IPA: [`signal-8.41.0.2075` release](https://github.com/commandersaki/signal-ios-build-verification/releases/tag/signal-8.41.0.2075)
- Outputs: [`out/`](out/), prebuilt libraries: [`out/deps/`](out/deps/)
