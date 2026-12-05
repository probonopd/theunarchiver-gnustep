include $(GNUSTEP_MAKEFILES)/common.make

# ICU: ask pkg-config where it is. Linux distributions put <unicode/...> on
# the default path and ship libicuuc; NextBSD ships Apple's libicucore with
# its headers under /usr/include/icucore. Without a .pc, fall back to -licuuc.
ICU_CFLAGS := $(shell pkg-config --cflags icu-uc 2>/dev/null)
ICU_LIBS := $(shell pkg-config --libs icu-uc 2>/dev/null)
ifeq ($(ICU_LIBS),)
ICU_LIBS := -licuuc
endif
ADDITIONAL_CPPFLAGS += $(ICU_CFLAGS)


GNUSTEP_INSTALLATION_DOMAIN = SYSTEM

# Preflight: the upstream sources live in a git submodule. Initialize it and
# replay our portability patches before anything else, so a plain `make` works
# on a fresh clone (or a clone without --recurse-submodules) without a manual
# setup step. Skipped when the submodule is already checked out and patched (a
# pristine upstream clone still shows the __APPLE__ guards this project
# removes). This is wired into the 'all' target as a second double-colon rule
# rather than via the before-all:: hook, which gnustep-make mishandles when it
# is given a recipe.
all:: submodule-preflight

.PHONY: submodule-preflight
submodule-preflight:
	@if [ -x patches/apply.sh ] && \
	   { [ ! -e upstream/XADMaster/Makefile.common ] || grep -q '__APPLE__' upstream/XADMaster/XADPath.m 2>/dev/null; }; then \
		echo "=== Initializing submodules and applying portability patches ==="; \
		./patches/apply.sh; \
	fi

ADDITIONAL_OBJCFLAGS = -fobjc-exceptions -D_NATIVE_OBJC_EXCEPTIONS
# Force-inject the Mac-only API compatibility categories (NSApplication
# -dockTile, NSURL security-scoped bookmarks, NSScriptCommand, ...) into every
# app source so the upstream files themselves stay pristine in the submodule.
ADDITIONAL_OBJCFLAGS += -include Compat/GSCompatibility.h
ADDITIONAL_LDFLAGS = -fexceptions

APP_NAME = TheUnarchiver

# Upstream app sources come from the pristine submodule (upstream/, symlinked
# as Unarchiver/); run patches/apply.sh once after checking out the submodule.
# The GUI comes from the upstream nib files, not from code.
TheUnarchiver_OBJC_FILES = \
	Unarchiver/main.m \
	Unarchiver/TUController.m \
	Unarchiver/TUArchiveController.m \
	Unarchiver/TUArchiveTaskView.m \
	Unarchiver/TUCancelButton.m \
	Unarchiver/TUDockTileView.m \
	Unarchiver/TUEncodingPopUp.m \
	Unarchiver/TUTaskListView.m \
	Unarchiver/TUTaskQueue.m \
	Unarchiver/TUUnarchiveScriptCommand.m \
	Unarchiver/CSFileTypeList.m \
	Unarchiver/CSURLCache.m \
	Compat/CSLaunchServicesStub.m \
	Compat/GSCompatibility.m

TheUnarchiver_APPLICATION_ICON = unarchiver.png

# Resources from the upstream app: the two top-level nibs, the custom
# button images, the format icons, and the master artwork. Our own icon
# (Compat/unarchiver.png) is copied into the bundle by after-all below,
# because RESOURCE_FILES entries are copied relative to RESOURCE_FILES_DIR.
TheUnarchiver_RESOURCE_FILES_DIR = Unarchiver
TheUnarchiver_RESOURCE_FILES = \
	ProgressView.nib \
	WaitView.nib \
	error.png \
	error@2x.png \
	close_hover.png \
	close_hover@2x.png \
	close_normal.png \
	close_normal@2x.png \
	close_press.png \
	close_press@2x.png \
	icons \
	Materials

# Localized nibs and strings from the *.lproj directories.
TheUnarchiver_LOCALIZED_RESOURCE_FILES = \
	MainMenu.nib \
	EncodingView.nib \
	ErrorView.nib \
	NotWritableView.nib \
	OpenErrorView.nib \
	PasswordView.nib \
	Localizable.strings \
	InfoPlist.strings \
	ServicesMenu.strings

TheUnarchiver_LANGUAGES = ar bg cs de en es fr hu it ja lv nb nl pl pt-BR pt-PT ru sv tr zh-Hans

# The upstream libraries are built from the submodule via the GNUstep-make
# wrappers in vendor/ (they point at upstream/XADMaster resp. upstream/
# UniversalDetector, which carry the applied patches).
TheUnarchiver_SUBPROJECTS = vendor/UniversalDetector vendor/XADMaster

TheUnarchiver_INCLUDE_DIRS = -I. -ICompat -IUnarchiver -IXADMaster
TheUnarchiver_OBJC_LIBS = -lXADMaster -lUniversalDetector -lz -lbz2 $(ICU_LIBS)
# The libraries are built in their own vendor directories; link against them
# there, but resolve them at runtime from the bundle's own Frameworks
# directory.
TheUnarchiver_LDFLAGS = \
	-Lvendor/XADMaster/$(GNUSTEP_OBJ_DIR_NAME) \
	-Lvendor/UniversalDetector/$(GNUSTEP_OBJ_DIR_NAME) \
	-Wl,-rpath,'$$ORIGIN/Frameworks'

include $(GNUSTEP_MAKEFILES)/application.make

# Make the app bundle self-contained by copying the shared libraries next to
# the executable; the rpath above finds them there, so LD_LIBRARY_PATH is not
# needed to run the app.
after-all::
	$(MKDIRS) $(GNUSTEP_BUILD_DIR)/TheUnarchiver.app/Frameworks
	$(INSTALL_PROGRAM) vendor/XADMaster/$(GNUSTEP_OBJ_DIR_NAME)/libXADMaster.so.0 $(GNUSTEP_BUILD_DIR)/TheUnarchiver.app/Frameworks/
	$(INSTALL_PROGRAM) vendor/UniversalDetector/$(GNUSTEP_OBJ_DIR_NAME)/libUniversalDetector.so.0 $(GNUSTEP_BUILD_DIR)/TheUnarchiver.app/Frameworks/
	$(INSTALL_DATA) Compat/unarchiver.png $(GNUSTEP_BUILD_DIR)/TheUnarchiver.app/Resources/