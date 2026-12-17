// Signal iOS 8.41 — source-to-binary verification
#set document(title: "Signal iOS 8.41: Source-to-Binary Verification", author: "commandersaki")
#set page(paper: "a4", margin: (x: 2.2cm, y: 2.2cm), numbering: "1 / 1",
  header: context { if counter(page).get().first() > 1 [
    #set text(8pt, fill: luma(110))
    Signal iOS 8.41 (2075) — source-to-binary verification #h(1fr) 18 December 2026
  ] })
#set text(font: ("Helvetica Neue", "Helvetica", "Arial"), size: 10pt, lang: "en")
#set par(justify: true, leading: 0.62em)
#set heading(numbering: "1.1")
#show heading.where(level: 1): it => { v(0.8em); text(14pt, weight: "bold", it); v(0.3em) }
#show raw.where(block: false): box.with(fill: luma(240), inset: (x: 2.5pt, y: 0pt), outset: (y: 2.5pt), radius: 2pt)
#show raw: set text(font: ("Menlo", "Courier New"), size: 8.6pt)
#show link: set text(fill: rgb("#1a5fb4"))
#set table(stroke: 0.5pt + luma(190), inset: 5pt)
#show table: set par(justify: false)
#show table.cell.where(y: 0): set text(weight: "bold")

#let note(body, color: rgb("#1a5fb4")) = block(width: 100%, fill: color.lighten(90%), stroke: (left: 3pt + color), inset: 9pt, radius: 2pt, body)

#align(center)[
  #v(1.0cm)
  #text(20pt, weight: "bold")[Signal iOS 8.41 (build 2075)]\
  #v(0.2em)
  #text(14pt)[Source-to-binary verification of the App Store build]\
  #v(0.8em)
  #text(10pt, fill: luma(80))[Prepared by commandersaki with Claude Code · 18 December 2026]
  #v(0.5cm)
]

#note[
  *Result.* The compiled code (`__TEXT,__text`) of all 21 binaries in the App Store app is *byte-identical* to a local build of tag `8.41.0.2075` with Xcode 27.2 (27B52). That covers Signal's five own binaries and all 16 bundled frameworks. Every other difference is one already explained for earlier versions:
  - the 1–2 byte signature-size field in each binary
  - a different UUID and linker GOT-slot order in `SignalServiceKit` and `SignalUI`, with every stub still resolving to the same target
  - build metadata in plists
  - the app icons, rasterised slightly differently from identical sources

  Its four prebuilt native libraries (libsignal, RingRTC, WebRTC, libmobilecoin) were also accounted for. libsignal `v0.109.2` is the only new pin and was rebuilt from source; it matches byte for byte. RingRTC `v2.77.0` and WebRTC `8037h` are unchanged from 8.40 and libmobilecoin `6.0.2` from 8.36, so their rebuilds carry over. So 8.41 is *fully reproducible from public source*: that covers not just the Signal-iOS repository but every library it bundles.
]

= Method
This is the same method as for #link("https://github.com/commandersaki/signal-ios-build-verification/blob/main/report/report.pdf")[8.35.1], which describes it in full.
+ The source is cloned at the Xcode Cloud path `/Volumes/workspace/repository`.
+ The third-party frameworks and prebuilt binaries are Swift Package Manager packages pinned with exact versions and resolved by `xcodebuild`.
+ An unsigned `xcodebuild archive` runs with the scheme's App Store Release configuration, using the exact Xcode build recorded in the shipped `Info.plist`.
+ `verify/compare_build.sh` and `verify/explain_residuals.sh` compare the result with the decrypted App Store IPA.

#table(
  columns: (auto, 1fr),
  table.header([Input], [Value]),
  [App Store app], [Signal 8.41 (2075), downloaded from the App Store (version ID `897869217`) and decrypted with #link("https://github.com/DrWhax/unfairplay")[unfairplay]. The encrypted IPA passes all 27,877 of its code-signature page hashes. Decryption changed nothing outside the FairPlay-encrypted ranges apart from the `cryptid` flag.],
  [Source], [Tag `8.41.0.2075`, commit `0ea898eb4`, the commit recorded in the shipped `Info.plist`. libsignal `0.109.2`, RingRTC `2.77.0` and MobileCoin-Swift `6.0.3-signal.1` at the versions the tag pins. GRDB (`5.26.0-signal.3`) and SQLCipher (`4.22.0-signal.1`) moved to new versions; both are built from source as part of the app.],
  [Toolchain], [Xcode 27.2 (27B52), matching the shipped `DTXcodeBuild` and the tag's `.xcode-version`.],
)

= Results
#table(
  columns: (auto, 1fr),
  table.header([Check], [Result]),
  [`__TEXT,__text`, all 21 binaries], [Byte-identical (71.0 MB, hashed with Apple's `segedit` and `shasum`)],
  [Functions, Signal's 5 binaries], [157,033 of 157,033 match after address normalisation],
  [Strings, symbols, linked libraries], [Identical],
  [Whole binaries], [19 of 21 differ from the build only in 1–2 bytes of the `__LINKEDIT` size (which includes the signature). In `SignalServiceKit` and `SignalUI` the `LC_UUID` also differs, and so, because of GOT-slot order, do one `__stubs` entry in each and 1,021 and 1,208 `__objc_stubs` entries respectively. `explain_residuals.sh` shows every one of those stubs resolving to the same target, and no `__TEXT,__const` word differs.],
  [Plists], [38 differ, only in `BuildDetails` time, `BuildMachineOSBuild`, `CFBundleVersion` and `DTAppStoreToolsBuild`],
  [Asset catalogs], [All renditions identical except the 72 rasterised app-icon bitmaps in the main app's `Assets.car` (renamed randomly by `actool`)],
  [Loose icons], [105 of 14,400 and 177 of 23,104 pixels differ, by at most 1/255 in one channel],
  [Prebuilt native libraries], [libsignal `v0.109.2` rebuilt and byte-identical; RingRTC `v2.77.0` and WebRTC `8037h` unchanged from 8.40, and libmobilecoin `6.0.2` unchanged from 8.36, so their rebuilds carry over. See below.],
)

= Prebuilt native libraries
libsignal `v0.109.2` is the only new pin in 8.41, so it was rebuilt from source with the toolchain recorded in the prebuild and compared with it. It was built with `verify/deps/build_libsignal.sh` (Rust 1.98.1, Xcode 16.4 at the runner's paths). Its `libsignal_ffi.a` matches the pinned `libsignal-client-ios-build-v0.109.2.xcframework.zip` byte for byte (805 of 805 members, whole file identical). As for 8.39.1 and 8.40, the prebuild's Xcode 26.2 strings appear only in Rust's own precompiled `compiler_builtins` objects, and the rebuild reproduces them unchanged.

RingRTC `v2.77.0` (and the WebRTC `8037h` it pins) has the same pin and checksum as in 8.40, and the `SignalRingRTC` and `WebRTC` binaries' `__TEXT,__text` hashes are the same as there. So the 8.40 rebuilds carry over (#link("https://github.com/commandersaki/signal-ios-build-verification/blob/main/versions/8.40.0.2057/out/deps/README.md")[8.40 deps]). libmobilecoin `6.0.2` is pinned to exactly the binary verified for 8.36 (#link("https://github.com/commandersaki/signal-ios-build-verification/blob/main/versions/8.36.0.1981/out/deps/README.md")[8.36 deps]).

With the app's own code also byte-identical, every compiled byte in 8.41 traces back to public source: the equivalent of a source-reproducible build. Scripts: `verify/deps/`; outputs: `out/deps/`.

= Limitations
As for earlier versions:
- The public source itself is not reviewed.
- The toolchains are trusted: Apple's Xcode compilers, the Rust toolchains from rustup and Chromium's prebuilt clang. A compromised compiler would reproduce its own output.
- The causes of the UUID and icon-rasterisation differences are inferred, not proven.

= Reproducing
```sh
git clone https://github.com/signalapp/Signal-iOS.git /Volumes/workspace/repository
cd /Volumes/workspace/repository && git checkout 8.41.0.2075
# xcodebuild archive with Xcode 27.2 (27B52), then:
verify/compare_build.sh signal-ios-8.41.0-2075.decrypted.ipa <built Signal.app> versions/8.41.0.2075/out/ipa_vs_build
verify/explain_residuals.sh signal-ios-8.41.0-2075.decrypted.ipa <built Signal.app> versions/8.41.0.2075/out/residuals
```
The decrypted IPA is attached to the #link("https://github.com/commandersaki/signal-ios-build-verification/releases/tag/signal-8.41.0.2075")[`signal-8.41.0.2075` release], and all outputs are in `versions/8.41.0.2075/out/`.

= Changelog
#table(
  columns: (auto, 1fr),
  table.header([Date], [Change]),
  [18 December 2026], [First published version.],
)
