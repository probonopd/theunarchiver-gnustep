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


# Sources come from the pristine upstream submodule; the portability patches
# (patches/apply.sh) are applied to the submodule working tree before building.
# The top-level GNUmakefile's submodule-preflight step initializes the
# submodule, so this include only fails (silently, via -include) when running
# e.g. `make clean` before the preflight has ever run.
XADSRC = XADSRC

-include $(XADSRC)/Makefile.common

ADDITIONAL_OBJCFLAGS = -fobjc-exceptions -D_NATIVE_OBJC_EXCEPTIONS
ADDITIONAL_LDFLAGS = -fexceptions

LIBRARY_NAME = XADMaster
XADMaster_OBJC_FILES = $(addprefix $(XADSRC)/,$(LIBRARY_OBJC_FILES)) \
	$(XADSRC)/XADPlatformLinux.m \
	$(XADSRC)/XADStringICU.m
XADMaster_C_FILES = $(addprefix $(XADSRC)/,$(LIBRARY_C_FILES))
XADMaster_OBJC_LIBS = -lUniversalDetector -lz -lbz2 $(ICU_LIBS)
XADMaster_LDFLAGS = -L$(GNUSTEP_BUILD_DIR)/../UniversalDetector/$(GNUSTEP_OBJ_DIR_NAME)
XADMaster_NEEDS_GUI = no

TOOL_NAME = unar lsar XADTest2 XADTest3 XADTest4 XADTest5 XADTest6

unar_OBJC_FILES = $(addprefix $(XADSRC)/,$(UNAR_OBJC_FILES)) $(addprefix $(XADSRC)/,$(CMDLINE_OBJC_FILES))
unar_OBJC_LIBS = -lXADMaster -lUniversalDetector -lz -lbz2 $(ICU_LIBS)
unar_LDFLAGS = -L$(GNUSTEP_BUILD_DIR)/obj \
	-L$(GNUSTEP_BUILD_DIR)/../UniversalDetector/$(GNUSTEP_OBJ_DIR_NAME)
unar_NEEDS_GUI = no

lsar_OBJC_FILES = $(addprefix $(XADSRC)/,$(LSAR_OBJC_FILES)) $(addprefix $(XADSRC)/,$(CMDLINE_OBJC_FILES))
lsar_OBJC_LIBS = -lXADMaster -lUniversalDetector -lz -lbz2 $(ICU_LIBS)
lsar_LDFLAGS = -L$(GNUSTEP_BUILD_DIR)/obj \
	-L$(GNUSTEP_BUILD_DIR)/../UniversalDetector/$(GNUSTEP_OBJ_DIR_NAME)
lsar_NEEDS_GUI = no

XADTest2_OBJC_FILES = $(addprefix $(XADSRC)/,$(XADTEST2_OBJC_FILES))
XADTest2_OBJC_LIBS = -lXADMaster -lUniversalDetector -lz -lbz2 $(ICU_LIBS)
XADTest2_LDFLAGS = -L$(GNUSTEP_BUILD_DIR)/obj \
	-L$(GNUSTEP_BUILD_DIR)/../UniversalDetector/$(GNUSTEP_OBJ_DIR_NAME)
XADTest2_NEEDS_GUI = no

XADTest3_OBJC_FILES = $(addprefix $(XADSRC)/,$(XADTEST3_OBJC_FILES))
XADTest3_OBJC_LIBS = -lXADMaster -lUniversalDetector -lz -lbz2 $(ICU_LIBS)
XADTest3_LDFLAGS = -L$(GNUSTEP_BUILD_DIR)/obj \
	-L$(GNUSTEP_BUILD_DIR)/../UniversalDetector/$(GNUSTEP_OBJ_DIR_NAME)
XADTest3_NEEDS_GUI = no

XADTest4_OBJC_FILES = $(addprefix $(XADSRC)/,$(XADTEST4_OBJC_FILES))
XADTest4_OBJC_LIBS = -lXADMaster -lUniversalDetector -lz -lbz2 $(ICU_LIBS)
XADTest4_LDFLAGS = -L$(GNUSTEP_BUILD_DIR)/obj \
	-L$(GNUSTEP_BUILD_DIR)/../UniversalDetector/$(GNUSTEP_OBJ_DIR_NAME)
XADTest4_NEEDS_GUI = no

XADTest5_OBJC_FILES = $(addprefix $(XADSRC)/,$(XADTEST5_OBJC_FILES))
XADTest5_OBJC_LIBS = -lXADMaster -lUniversalDetector -lz -lbz2 $(ICU_LIBS)
XADTest5_LDFLAGS = -L$(GNUSTEP_BUILD_DIR)/obj \
	-L$(GNUSTEP_BUILD_DIR)/../UniversalDetector/$(GNUSTEP_OBJ_DIR_NAME)
XADTest5_NEEDS_GUI = no

XADTest6_OBJC_FILES = $(addprefix $(XADSRC)/,$(XADTEST6_OBJC_FILES)) $(addprefix $(XADSRC)/,$(CMDLINE_OBJC_FILES))
XADTest6_OBJC_LIBS = -lXADMaster -lUniversalDetector -lz -lbz2 $(ICU_LIBS)
XADTest6_LDFLAGS = -L$(GNUSTEP_BUILD_DIR)/obj \
	-L$(GNUSTEP_BUILD_DIR)/../UniversalDetector/$(GNUSTEP_OBJ_DIR_NAME)
XADTest6_NEEDS_GUI = no

include $(GNUSTEP_MAKEFILES)/library.make
include $(GNUSTEP_MAKEFILES)/tool.make