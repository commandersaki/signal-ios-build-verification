// Signal iOS 8.40 — source-to-binary verification
#set document(title: "Signal iOS 8.40: Source-to-Binary Verification", author: "commandersaki")
#set page(paper: "a4", margin: (x: 2.2cm, y: 2.2cm), numbering: "1 / 1",
  header: context { if counter(page).get().first() > 1 [
    #set text(8pt, fill: luma(110))
    Signal iOS 8.40 (2057) — source-to-binary verification #h(1fr) 10 December 2026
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
  #text(20pt, weight: "bold")[Signal iOS 8.40 (build 2057)]\
  #v(0.2em)
  #text(14pt)[Source-to-binary verification of the App Store build]\
  #v(0.8em)
  #text(10pt, fill: luma(80))[Prepared by commandersaki with Claude Code · 10 December 2026]
  #v(0.5cm)
]

#note[
  *Result.* The compiled code (`__TEXT,__text`) of all 21 binaries in the App Store app is *byte-identical* to a local build of tag `8.40.0.2057` with Xcode 27.2 (27B52). That covers Signal's five own binaries and all 16 bundled frameworks. Every other difference is one already explained for earlier versions:
  - the 1–2 byte signature-size field in each binary
  - a different UUID and linker GOT-slot order in `SignalServiceKit`, with every stub still resolving to the same target
  - build metadata in plists
  - the app icons, rasterised slightly differently from identical sources

  Its four prebuilt native libraries (libsignal, RingRTC, WebRTC, libmobilecoin) were also accounted for. libsignal `v0.108.8`, RingRTC `v2.77.0` and WebRTC `8037h` are new pins and were rebuilt from source and match (WebRTC apart from its build UUID), and libmobilecoin `6.0.2` is unchanged from 8.36 and its rebuild carries over. So 8.40 is *fully reproducible from public source*: that covers not just the Signal-iOS repository but every library it bundles.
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
  [App Store app], [Signal 8.40 (2057), downloaded from the App Store (version ID `897320455`) and decrypted with #link("https://github.com/DrWhax/unfairplay")[unfairplay]. The encrypted IPA passes all 27,827 of its code-signature page hashes. Decryption changed nothing outside the FairPlay-encrypted ranges apart from the `cryptid` flag.],
  [Source], [Tag `8.40.0.2057`, commit `80209a673`, the commit recorded in the shipped `Info.plist`. libsignal `0.108.8`, RingRTC `2.77.0` and MobileCoin-Swift `6.0.3-signal.1` at the versions the tag pins.],
  [Toolchain], [Xcode 27.2 (27B52), matching the shipped `DTXcodeBuild` and the tag's `.xcode-version`.],
)

= Results
#table(
  columns: (auto, 1fr),
  table.header([Check], [Result]),
  [`__TEXT,__text`, all 21 binaries], [Byte-identical (70.8 MB, hashed with Apple's `segedit` and `shasum`)],
  [Functions, Signal's 5 binaries], [157,229 of 157,229 match after address normalisation],
  [Strings, symbols, linked libraries], [Identical],
  [Whole binaries], [20 of 21 differ from the build only in 1–2 bytes of the `__LINKEDIT` size (which includes the signature). In `SignalServiceKit` the `LC_UUID` also differs, and so, because of GOT-slot order, do one `__stubs` entry and 1,021 `__objc_stubs` entries. `explain_residuals.sh` shows every one of those stubs resolving to the same target, and no `__TEXT,__const` word differs.],
  [Plists], [38 differ, only in `BuildDetails` time, `BuildMachineOSBuild`, `CFBundleVersion` and `DTAppStoreToolsBuild`],
  [Asset catalogs], [All renditions identical except the 72 rasterised app-icon bitmaps in the main app's `Assets.car` (renamed randomly by `actool`)],
  [Loose icons], [105 of 14,400 and 177 of 23,104 pixels differ, by at most 1/255 in one channel],
  [Prebuilt native libraries], [libsignal `v0.108.8` and RingRTC `v2.77.0` rebuilt and byte-identical; WebRTC `8037h` rebuilt, `__TEXT,__text` byte-identical and the whole binary differing only in `LC_UUID`; libmobilecoin `6.0.2` unchanged from 8.36, whose rebuild carries over. See below.],
)

= Prebuilt native libraries
libsignal `v0.108.8`, RingRTC `v2.77.0` and WebRTC `8037h` are new pins for 8.40, so they were rebuilt from source with the toolchains recorded in the prebuilds and compared with them:
- libsignal `v0.108.8` was built with `verify/deps/build_libsignal.sh` (Rust 1.98.1, Xcode 16.4 at the runner's paths) and its `libsignal_ffi.a` matches the pinned `libsignal-client-ios-build-v0.108.8.xcframework.zip` byte for byte (805 of 805 members).
- RingRTC `v2.77.0` was built with `verify/deps/build_ringrtc.sh` (Rust 1.97.1, Xcode 26.2) and its `libringrtc.a` matches the pinned `ringrtc-ios-build-v2.77.0.xcframework.zip` byte for byte (579 of 579 members).
- WebRTC `8037h` (signalapp/webrtc commit `f2db855`) was built with `verify/deps/build_webrtc.sh` (Xcode 26.1.1, as in the prebuild's `build_env.txt`). Its arm64 slice matches the pinned `WebRTC.framework` apart from 8 bytes, all inside the 16-byte `LC_UUID`. `__TEXT,__text` is byte-identical, with the same hash as the `WebRTC` binary in the App Store app.

The prebuild's `build_env.txt` names RingRTC commit `561a502`, which is not public. It was on branch `mutexlox/webrtc-8037h`, whose change appears to have landed publicly as `13741604` ("Bump to webrtc 8037h"). The rebuild used the RingRTC `v2.77.0` checkout instead. Between `13741604` and `v2.77.0` the build scripts (`bin/`) and configuration (`config/`) differ only in RingRTC's own version number, and the rebuild matches the prebuild.

libmobilecoin `6.0.2` is pinned to exactly the binary verified for 8.36, so its earlier result carries over (#link("https://github.com/commandersaki/signal-ios-build-verification/blob/main/versions/8.36.0.1981/out/deps/README.md")[8.36 deps]).

With the app's own code also byte-identical, every compiled byte in 8.40 traces back to public source: the equivalent of a source-reproducible build. Scripts: `verify/deps/`; outputs: `out/deps/`.

= Limitations
As for earlier versions:
- The public source itself is not reviewed.
- The toolchains are trusted: Apple's Xcode compilers, the Rust toolchains from rustup and Chromium's prebuilt clang. A compromised compiler would reproduce its own output.
- The causes of the UUID and icon-rasterisation differences are inferred, not proven.

= Reproducing
```sh
git clone https://github.com/signalapp/Signal-iOS.git /Volumes/workspace/repository
cd /Volumes/workspace/repository && git checkout 8.40.0.2057
# xcodebuild archive with Xcode 27.2 (27B52), then:
verify/compare_build.sh signal-ios-8.40.0-2057.decrypted.ipa <built Signal.app> versions/8.40.0.2057/out/ipa_vs_build
verify/explain_residuals.sh signal-ios-8.40.0-2057.decrypted.ipa <built Signal.app> versions/8.40.0.2057/out/residuals
```
The decrypted IPA is attached to the #link("https://github.com/commandersaki/signal-ios-build-verification/releases/tag/signal-8.40.0.2057")[`signal-8.40.0.2057` release], and all outputs are in `versions/8.40.0.2057/out/`.

= Changelog
#table(
  columns: (auto, 1fr),
  table.header([Date], [Change]),
  [10 December 2026], [First published version.],
)
