# AGENTS.md

GNUstep (Objective-C, AppKit) reimplementation of The Unarchiver. No nibs/storyboards, no tests, no localization yet (strings are hardcoded English). System GNUstep lives in `/System`; source the environment with `source /System/Library/Makefiles/GNUstep.sh` before any make/clang work.

## Build

The app links against two vendored libraries, which must be built first, in order:

1. `make` in `vendoring/UniversalDetector`
2. `make` in `vendoring/XADMaster` (depends on UniversalDetector)
3. `make` in the repo root for the app

The libs were moved out of the upstream sibling-dir layout into `vendoring/`; the app `GNUmakefile` points its `-I`/`-L` at `vendoring/XADMaster` and `vendoring/UniversalDetector`, and `vendoring/XADMaster` reaches `vendoring/UniversalDetector` via its own `../UniversalDetector` (still sibling-relative, so it resolves). ObjC/Link flags cover native exceptions (`-fobjc-exceptions -D_NATIVE_OBJC_EXCEPTIONS`, `-fexceptions`); do not drop them.

The repo is git-tracked; `.gitignore` excludes `obj/`, `*.app/`, and `__MACOSX/`. The `vendoring/` third-party sources are committed and required for the build.

## Run

The app is self-contained: `after-all` copies `libXADMaster.so.0` and `libUniversalDetector.so.0` into `TheUnarchiver.app/Frameworks/`, and the binary is linked with `-Wl,-rpath,$ORIGIN/Frameworks`. Run it directly, no `LD_LIBRARY_PATH` needed. If you build the app's vendored libs to a new obj dir or rename them, `ldd` shows "not found" - check the `after-all` copy step in the app `GNUmakefile` and the `-Wl,-rpath` flag.

## Conventions

- All window/dialog layout uses the constants in `Metrics.h` (`METRICS_SPACE_*`, `METRICS_BUTTON_HEIGHT`, ...). Never hardcode dimensions or spacing; add a constant there instead.
- UI is built entirely in code (Info-gnustep.plist has empty nib/storyboard entries). To change UI, edit the `-init` / setup methods in `AppController.m`, `PreferencesController.m`, `ProgressController.m` - there are no xib files.
- Prefs live in `NSUserDefaults`; keys are the `UA...` strings at the top of `PreferencesController.m`.
- Archive parsing uses the XADMaster API (`XADArchiveParser`, `XADSimpleUnarchiver`); headers come from the vendored copy.