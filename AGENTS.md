# AGENTS.md

GNUstep (Objective-C, AppKit) port of the upstream The Unarchiver app (mapache-soft/Unarchiver). The GUI comes from the upstream nib files, not from code. System GNUstep lives in `/System`; source the environment with `source /System/Library/Makefiles/GNUstep.sh` before any make/clang work.

## Build

The app GNUmakefile declares the two vendored libraries (`UniversalDetector`, `XADMaster`) as subprojects, so a single `make` in the repo root builds them (in order) and then the app.

- Keep the ObjC/Link flags for native exceptions (`-fobjc-exceptions -D_NATIVE_OBJC_EXCEPTIONS`, `-fexceptions`).
- `ADDITIONAL_OBJCFLAGS += -include Unarchiver/GSCompatibility.h` force-injects the Mac-only API compatibility categories into every app source so the upstream files stay byte-identical.
- The upstream app sources live in `Unarchiver/`; the third-party library sources in `XADMaster/` and `UniversalDetector/` (top level, sibling-relative to each other as upstream expects). They are committed and required for the build; do not switch them to submodules - they carry portability patches (e.g. the `#ifdef __APPLE__` guards removed from `XADPath.m`/`XADPath.h` so the `-encoding` methods compile on GNUstep).

The repo is git-tracked on branch `upstream-app`; `.gitignore` excludes `obj/`, `*.app/`, compiled object/library artifacts, `.DS_Store`, and `__MACOSX/`.

## Run

The app is self-contained: `after-all` copies `libXADMaster.so.0` and `libUniversalDetector.so.0` into `TheUnarchiver.app/Frameworks/`, and the binary is linked with `-Wl,-rpath,$ORIGIN/Frameworks`. Run it directly, no `LD_LIBRARY_PATH` needed (a stale copy of these libs in `/System/Library/Libraries` would shadow the bundle ones via `LD_LIBRARY_PATH` - remove such stale installs). If you build the libs to a new obj dir or rename them, `ldd` shows "not found" - check the `after-all` copy step and the `-Wl,-rpath` flag.

## Conventions

- Upstream app sources are kept byte-identical to mapache-soft/Unarchiver wherever possible. Mac-only APIs used by upstream (e.g. `NSApplication -dockTile`, security-scoped `NSURL`, `NSScriptCommand`) are provided as no-op/inert categories in `Unarchiver/GSCompatibility.h`/`.m`, injected via `-include`.
- The GUI is the upstream nib files (`MainMenu.nib`, `ProgressView.nib`, `WaitView.nib`, `EncodingView.nib`, ...) plus the localized `.lproj` resources; strings are localized via `.strings` files, not hardcoded.
- File associations / document types (double-clicking an archive opens The Unarchiver) come from the `NSTypes` entries (with `NSUnixExtensions`) in `TheUnarchiverInfo.plist`, which gnustep-make merges into the bundle's `Info-gnustep.plist`.
- Archive parsing uses the XADMaster API (`XADArchiveParser`, `XADSimpleUnarchiver`); headers come from the vendored `XADMaster/`.