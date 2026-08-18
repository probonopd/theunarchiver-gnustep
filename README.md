# The Unarchiver (GNUstep)

A GNUstep (Objective-C, AppKit) reimplementation of The Unarchiver. The GUI is built entirely in code - no nibs or storyboards - and archive parsing is handled by the bundled XADMaster library.

## Features

- Open archives via drag-and-drop or the Open panel; the file list is shown in a table view.
- Extract the full archive with a single click, with a progress panel and cancel support.
- Preferences (see Preferences menu) for:
  - enabling/disabling individual archive formats,
  - extraction destination and "create folder" behavior,
  - overwrite policy,
  - filename encoding detection,
  - moving the archive to the trash after extraction, and
  - revealing the result after extraction.
- Supported formats include 7-Zip, ALZip, ARJ, ARC, BinHex, bzip2, CAB, Compact Pro, compress (.Z), cpio, DiskDoubler, Gzip, ISO 9660, LhA/LZH, LZX, LZMA, MacBinary, NDS, NSIS, PackIt, PDF, PowerPacker, RAR, RPM, Squeeze, StuffIt, StuffIt X, SWF, tar, WARC, XAR, XZ, ZIP, and Zoo.

## Requirements

- GNUstep base and gui (the system GNUstep lives in `/System`)
- clang with Objective-C support, `g++` (for the vendored C++ code)
- zlib, bzip2, ICU (`libicuuc`)

## Build

Source the GNUstep environment first:

```
source /System/Library/Makefiles/GNUstep.sh
```

The app links against two vendored libraries (`vendoring/XADMaster`, `vendoring/UniversalDetector`), which must be built first, in order:

```
make -C vendoring/UniversalDetector
make -C vendoring/XADMaster
make
```

The last step produces a self-contained `TheUnarchiver.app`: the `after-all` rule copies `libXADMaster.so.0` and `libUniversalDetector.so.0` into `TheUnarchiver.app/Frameworks/`, and the binary is linked with `-Wl,-rpath,$ORIGIN/Frameworks`, so no `LD_LIBRARY_PATH` is needed.

## Run

```
./TheUnarchiver.app/TheUnarchiver
```

To install the app bundle into the GNUstep applications directory, run `make install`.

## Layout

- `AppController.m`, `PreferencesController.m`, `ProgressController.m`, `ArchiveEntry.m` - the application (UI is built in code in the `-init`/setup methods).
- `Metrics.h` - global layout metrics; all window/dialog geometry must use these constants, never hardcoded values.
- `vendoring/XADMaster`, `vendoring/UniversalDetector` - third-party archive and encoding-detection libraries, committed and required for the build.

## Notes

- No localization yet; user-facing strings are hardcoded English.
- No tests.

## Licenses

The whole project, including the application code and the vendored
libraries under `vendoring/` (`XADMaster`, `UniversalDetector` and the
bundled command-line tools), is distributed under the GNU Lesser General
Public License 2.1 or later; see `LICENSE` and `vendoring/License.txt`.