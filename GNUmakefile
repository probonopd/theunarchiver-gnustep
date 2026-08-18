include $(GNUSTEP_MAKEFILES)/common.make

GNUSTEP_INSTALLATION_DOMAIN = SYSTEM

ADDITIONAL_OBJCFLAGS = -fobjc-exceptions -D_NATIVE_OBJC_EXCEPTIONS
ADDITIONAL_LDFLAGS = -fexceptions

APP_NAME = TheUnarchiver

TheUnarchiver_OBJC_FILES = \
	main.m \
	AppController.m \
	ArchiveEntry.m \
	PreferencesController.m \
	ProgressController.m

# App icon: gnustep-make emits NSIcon from this and the .desktop file from the
# plist; the icon file itself is copied into Resources via RESOURCE_FILES.
TheUnarchiver_APPLICATION_ICON = unarchiver.png

# App and document icons (all PNGs in Resources/) plus TheUnarchiverInfo.plist
# (merged into the generated Info-gnustep.plist by plmerge).
TheUnarchiver_RESOURCE_FILES = \
	Resources/7z.png \
	Resources/ace.png \
	Resources/adf.png \
	Resources/adz.png \
	Resources/amiga.png \
	Resources/archive.png \
	Resources/bin.png \
	Resources/bz2.png \
	Resources/cab.png \
	Resources/dms.png \
	Resources/exe.png \
	Resources/gz.png \
	Resources/hqx.png \
	Resources/jar.png \
	Resources/lha.png \
	Resources/rar.png \
	Resources/rpm.png \
	Resources/sea.png \
	Resources/sit.png \
	Resources/tar.png \
	Resources/unarchiver.png \
	Resources/z.png \
	Resources/zip.png

# The vendored libraries are subprojects: gnustep-make builds them (in the
# order listed) as part of every invocation, so a plain `make`/Build.app at
# the root builds everything and needs no manual pre-steps.
TheUnarchiver_SUBPROJECTS = vendoring/UniversalDetector vendoring/XADMaster

TheUnarchiver_INCLUDE_DIRS = -Ivendoring/XADMaster
TheUnarchiver_OBJC_LIBS = -lXADMaster -lUniversalDetector -lz -lbz2 -licuuc
# The vendored libraries are built under vendoring/; link against them there,
# but resolve them at runtime from the bundle's own Frameworks directory.
TheUnarchiver_LDFLAGS = \
	-Lvendoring/XADMaster/$(GNUSTEP_OBJ_DIR_NAME) \
	-Lvendoring/UniversalDetector/$(GNUSTEP_OBJ_DIR_NAME) \
	-Wl,-rpath,'$$ORIGIN/Frameworks'

include $(GNUSTEP_MAKEFILES)/application.make

# Make the app bundle self-contained by copying the vendored shared
# libraries next to the executable; the rpath above finds them there,
# so LD_LIBRARY_PATH is not needed to run the app.
after-all::
	$(MKDIRS) $(GNUSTEP_BUILD_DIR)/TheUnarchiver.app/Frameworks
	$(INSTALL_PROGRAM) vendoring/XADMaster/$(GNUSTEP_OBJ_DIR_NAME)/libXADMaster.so.0 $(GNUSTEP_BUILD_DIR)/TheUnarchiver.app/Frameworks/
	$(INSTALL_PROGRAM) vendoring/UniversalDetector/$(GNUSTEP_OBJ_DIR_NAME)/libUniversalDetector.so.0 $(GNUSTEP_BUILD_DIR)/TheUnarchiver.app/Frameworks/