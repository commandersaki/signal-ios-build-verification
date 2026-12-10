# Signal iOS 8.40 (build 2057)

**Result:** the compiled code (`__TEXT,__text`) of all 21 binaries in the App Store app is **byte-identical** to a local build of tag [`8.40.0.2057`](https://github.com/signalapp/Signal-iOS/tree/8.40.0.2057) with Xcode 27.2 (27B52). The remaining differences are:
- the signature-size field in every binary (1–2 bytes each)
- the UUID and linker GOT-slot order in `SignalServiceKit`, where every stub still resolves to the same target
- build metadata in plists
- the app icons, rasterised at build time (at most 1/255 per channel)

The four prebuilt native libraries are all accounted for. libsignal `v0.108.8`, RingRTC `v2.77.0` and WebRTC `8037h` are new pins and were rebuilt from source and matched (WebRTC apart from its build UUID), and libmobilecoin `6.0.2` carries over from 8.36. This release is fully reproducible from public source. That says nothing about whether the source itself is trustworthy.

- Report: [`report.pdf`](report.pdf) (source: [`report.typ`](report.typ))
- Decrypted IPA: [`signal-8.40.0.2057` release](https://github.com/commandersaki/signal-ios-build-verification/releases/tag/signal-8.40.0.2057)
- Outputs: [`out/`](out/), prebuilt libraries: [`out/deps/`](out/deps/)
