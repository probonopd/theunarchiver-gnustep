# The Unarchiver (GNUstep)

A GNUstep (Objective-C, AppKit) port of the upstream The Unarchiver app
(mapache-soft/Unarchiver). The GUI comes from the upstream nib files and the
localized `.lproj` resources; archive parsing is handled by the vendored
XADMaster library. Upstream app sources are kept as close to byte-identical
as possible; Mac-only APIs are provided as inert compatibility categories.

## Features

- Open archives via the Open panel, drag-and-drop, command-line argument, or
  double-click in the file manager (document types are registered in
  `TheUnarchiverInfo.plist`).
- Extract with a progress view per archive, cancel support, and the usual
  per-archive dialogs (unknown format, password, filename encoding).
- Preferences for format detection, extraction destination, overwrite
  policy, and more.
- Supported formats include 7-Zip, ALZip, ARJ, ARC, BinHex, bzip2, CAB,
  Compact Pro, compress (.Z), cpio, DiskDoubler, Gzip, ISO 9660, LhA/LZH,
  LZX, LZMA, MacBinary, NDS, NSIS, PackIt, PDF, PowerPacker, RAR, RPM,
  Squeeze, StuffIt, StuffIt X, SWF, tar, WARC, XAR, XZ, ZIP, and Zoo.
- Localized into the same languages as upstream (strings via `.lproj`).

## Requirements

- GNUstep base and gui (the system GNUstep lives in `/System`)
- clang with Objective-C support, `g++` (for the vendored C++ code)
- zlib, bzip2, ICU (`libicuuc`)

## Build

Source the GNUstep environment first:

```
source /System/Library/Makefiles/GNUstep.sh
```

The GNUmakefile declares the vendored libraries as subprojects, so a single
`make` builds them (in order) and then the app:

```
make
```

This produces a self-contained `TheUnarchiver.app`: the `after-all` rule
copies `libXADMaster.so.0` and `libUniversalDetector.so.0` into
`TheUnarchiver.app/Frameworks/`, and the binary is linked with
`-Wl,-rpath,$ORIGIN/Frameworks`, so no `LD_LIBRARY_PATH` is needed.

## Run

```
./TheUnarchiver.app/TheUnarchiver
```

Pass archive paths as arguments, or open them from the GUI. To install the
app bundle into the GNUstep applications directory, run `make install`.

## Layout

- `Unarchiver/` - the upstream app sources (nib-driven UI) plus
  `GSCompatibility.h`/`.m`, the portability layer injected via `-include`
  into every app source.
- `XADMaster/`, `UniversalDetector/` - the third-party archive and
  encoding-detection libraries, vendored as build subprojects and committed
  (they carry small portability patches, e.g. `XADPath.m`'s `__APPLE__`
  guards removed so the `-encoding` methods compile on GNUstep).

## Notes

- The GUI is the upstream nib files, not code; strings are localized via
  `.strings` files.
- Work happens on the `upstream-app` branch.

## License

The whole project, including the application code and the vendored
libraries (`XADMaster`, `UniversalDetector`), is distributed under the GNU
Lesser General Public License 2.1 or later; see `LICENSE`.