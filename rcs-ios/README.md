# RCS FOTUFILM — native iOS integration

Upstream reference: 87a3f46af093a9e6bf76acf21aca83d3b9e2c600. Preserve upstream source and licensing; no proprietary assets in this public fork.

## Build contract
- iOS 18+, arm64, native SwiftUI host; no WebView.
- Use upstream tools/generate-halide-aot.sh device and simulator; verify matching manifests. Compile FotufilmHalideIOS.cpp with FOTUFILM_HALIDE_IOS_AOT, generated headers and static archives, Metal and Accelerate. SwiftPM's existing desktop Halide settings alone are insufficient.
- Reuse FotufilmCore, FotufilmMetal, FotufilmImaging, FotufilmEditModel, and compatible shared application code. Audit FotufilmHost platform guards before selecting its C interface as the host adapter.
- Retain all original stock, paper, camera and spectral resources and notices.
- Preserve exact-quality render path; do not silently fall back from exact to approximate in export. HostDeveloper+Metal currently has such a fallback, which must be audited before release.

## Acceptance gates
1. Device and simulator build with AOT enabled; report actual backend and fail on missing kernels.
2. Import original RAW via security-scoped file copy; retain original for export. Verify stock and paper resources load.
3. Compare deterministic reference renders across original and iOS backends, including stage outputs and fixed grain seed.
4. Use original full-resolution strip-based development and native encoding; validate dimensions, orientation, ICC and saved file before reporting success. Test 12/24/48 MP, repeated exports and cancellation.
5. Map every original edit control to LOOKS, FILM, PRINT, OUTPUT or dedicated camera/negative/video/video workspace. Preserve defaults and ranges; explicitly report unsupported modes.
6. Codemagic unsigned device IPA for Sideloadly; physical device verification required.

The native target links `FotufilmHost` into the application image. This is required by the upstream Flutter editor's iOS FFI path (`DynamicLibrary.process()`). The diagnostic screen remains a milestone only; the full Flutter runner and iOS presenter are the next integration stage.
