include $(GNUSTEP_MAKEFILES)/common.make

GNUSTEP_INSTALLATION_DOMAIN = SYSTEM

ADDITIONAL_OBJCFLAGS = -fobjc-exceptions -D_NATIVE_OBJC_EXCEPTIONS
# Force-inject the Mac-only API compatibility categories (NSApplication
# -dockTile, NSURL security-scoped bookmarks) into every app source so the
# upstream files themselves stay byte-identical to mapache-soft/Unarchiver.
ADDITIONAL_OBJCFLAGS += -include Unarchiver/GSCompatibility.h
ADDITIONAL_LDFLAGS = -fexceptions

APP_NAME = TheUnarchiver

# Upstream app sources from mapache-soft/Unarchiver, "The Unarchiver"
# directory (vendored as Unarchiver/). The GUI comes from the upstream
# nib files, not from code.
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
	Unarchiver/CSLaunchServicesStub.m \
	Unarchiver/CSURLCache.m \
	Unarchiver/GSCompatibility.m

TheUnarchiver_APPLICATION_ICON = unarchiver.png

# Resources from the upstream app: the two top-level nibs, the custom
# button images, the format icons, and the master artwork.
TheUnarchiver_RESOURCE_FILES_DIR = Unarchiver
TheUnarchiver_RESOURCE_FILES = \
	unarchiver.png \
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

# The upstream libraries are subprojects: gnustep-make builds them (in the
# order listed) as part of every invocation.
TheUnarchiver_SUBPROJECTS = UniversalDetector XADMaster

TheUnarchiver_INCLUDE_DIRS = -I. -IUnarchiver -IXADMaster
TheUnarchiver_OBJC_LIBS = -lXADMaster -lUniversalDetector -lz -lbz2 -licuuc
# The libraries are built in their own directories; link against them there,
# but resolve them at runtime from the bundle's own Frameworks directory.
TheUnarchiver_LDFLAGS = \
	-LXADMaster/$(GNUSTEP_OBJ_DIR_NAME) \
	-LUniversalDetector/$(GNUSTEP_OBJ_DIR_NAME) \
	-Wl,-rpath,'$$ORIGIN/Frameworks'

include $(GNUSTEP_MAKEFILES)/application.make

# Make the app bundle self-contained by copying the shared libraries next to
# the executable; the rpath above finds them there, so LD_LIBRARY_PATH is not
# needed to run the app.
after-all::
	$(MKDIRS) $(GNUSTEP_BUILD_DIR)/TheUnarchiver.app/Frameworks
	$(INSTALL_PROGRAM) XADMaster/$(GNUSTEP_OBJ_DIR_NAME)/libXADMaster.so.0 $(GNUSTEP_BUILD_DIR)/TheUnarchiver.app/Frameworks/
	$(INSTALL_PROGRAM) UniversalDetector/$(GNUSTEP_OBJ_DIR_NAME)/libUniversalDetector.so.0 $(GNUSTEP_BUILD_DIR)/TheUnarchiver.app/Frameworks/