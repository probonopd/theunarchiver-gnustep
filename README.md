# The Unarchiver (GNUstep)

A GNUstep (Objective-C, AppKit) port of [The Unarchiver](https://github.com/mapache-soft/Unarchiver)
targeting the [Gershwin Desktop](https://github.com/gershwin-desktop/gershwin-desktop/).
The GUI comes from the upstream nib files and the
localized `.lproj` resources; archive parsing is handled by the XADMaster
library. The upstream repository is kept as a pristine git submodule; our
portability changes are applied to it as patch files, and the few things that
are not patches (compatibility categories, the GNUmakefiles, the app plist)
live next to it in this repository.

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
- clang with Objective-C support, `g++` (for the upstream C++ code)
- zlib, bzip2, ICU (`libicuuc`)

## Setup and build

Source the GNUstep environment first:

```
source /System/Library/Makefiles/GNUstep.sh
```

The GNUmakefile's `submodule-preflight` step initializes the upstream submodule
and replays the portability patches automatically (skipped when already done), so a
plain `make` works on a fresh clone:

```
make
```

For a GitHub "Download ZIP" (which does not contain the submodule), run the
setup commands once before the first `make`:

```
git submodule update --init --recursive
./patches/apply.sh
```

The build does not work on a pristine submodule (e.g. XADPath's `-encoding`
methods only compile once the `__APPLE__` guards are removed by the patches).

The GNUmakefile declares the two library wrappers (`vendor/UniversalDetector`,
`vendor/XADMaster`) as subprojects, so a single `make` builds them (in order)
and then the app:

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

- `upstream/` - the upstream repository as a git submodule (pinned commit,
  pristine). `Unarchiver/`, `XADMaster/`, `UniversalDetector/`, and `Extra/`
  are tracked symlinks into it.
- `patches/` - our changes to upstream files, as `git apply`-able patches;
  `apply.sh` replays them onto the submodule working tree.
- `vendor/` - the gnustep-make wrappers that build the upstream library
  sources (`XADMaster`, `UniversalDetector`) into shared libraries.
- `Compat/` - our own additions: `GSCompatibility.h`/`.m` (the Mac-only API
  compatibility layer injected via `-include`), `CSLaunchServicesStub.h`/`.m`,
  and the app icon.
- `TheUnarchiverInfo.plist` - document types and app metadata, merged into
  the bundle's `Info-gnustep.plist` by gnustep-make.

## Notes

- The GUI is the upstream nib files, not code; strings are localized via
  `.strings` files.
- Work happens on the `main` branch.

## License

The whole project, including the application code and the libraries
(`XADMaster`, `UniversalDetector`), is distributed under the GNU Lesser
General Public License 2.1 or later; see `LICENSE`. The license text lives in
the upstream submodule (`upstream/License.txt`).
