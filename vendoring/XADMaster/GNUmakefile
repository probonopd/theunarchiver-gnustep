include $(GNUSTEP_MAKEFILES)/common.make
include Makefile.common

ADDITIONAL_OBJCFLAGS = -fobjc-exceptions -D_NATIVE_OBJC_EXCEPTIONS
ADDITIONAL_LDFLAGS = -fexceptions

LIBRARY_NAME = XADMaster
XADMaster_OBJC_FILES = $(LIBRARY_OBJC_FILES) \
	XADPlatformLinux.m \
	XADStringICU.m
XADMaster_C_FILES = $(LIBRARY_C_FILES)
XADMaster_OBJC_LIBS = -lUniversalDetector -lz -lbz2 -licuuc
XADMaster_LDFLAGS = -L$(GNUSTEP_BUILD_DIR)/../UniversalDetector/$(GNUSTEP_OBJ_DIR_NAME)
XADMaster_NEEDS_GUI = no

TOOL_NAME = unar lsar XADTest2 XADTest3 XADTest4 XADTest5 XADTest6

unar_OBJC_FILES = $(UNAR_OBJC_FILES) $(CMDLINE_OBJC_FILES)
unar_OBJC_LIBS = -lXADMaster -lUniversalDetector -lz -lbz2 -licuuc
unar_LDFLAGS = -L$(GNUSTEP_BUILD_DIR)/obj \
	-L$(GNUSTEP_BUILD_DIR)/../UniversalDetector/$(GNUSTEP_OBJ_DIR_NAME)
unar_NEEDS_GUI = no

lsar_OBJC_FILES = $(LSAR_OBJC_FILES) $(CMDLINE_OBJC_FILES)
lsar_OBJC_LIBS = -lXADMaster -lUniversalDetector -lz -lbz2 -licuuc
lsar_LDFLAGS = -L$(GNUSTEP_BUILD_DIR)/obj \
	-L$(GNUSTEP_BUILD_DIR)/../UniversalDetector/$(GNUSTEP_OBJ_DIR_NAME)
lsar_NEEDS_GUI = no

XADTest2_OBJC_FILES = $(XADTEST2_OBJC_FILES)
XADTest2_OBJC_LIBS = -lXADMaster -lUniversalDetector -lz -lbz2 -licuuc
XADTest2_LDFLAGS = -L$(GNUSTEP_BUILD_DIR)/obj \
	-L$(GNUSTEP_BUILD_DIR)/../UniversalDetector/$(GNUSTEP_OBJ_DIR_NAME)
XADTest2_NEEDS_GUI = no

XADTest3_OBJC_FILES = $(XADTEST3_OBJC_FILES)
XADTest3_OBJC_LIBS = -lXADMaster -lUniversalDetector -lz -lbz2 -licuuc
XADTest3_LDFLAGS = -L$(GNUSTEP_BUILD_DIR)/obj \
	-L$(GNUSTEP_BUILD_DIR)/../UniversalDetector/$(GNUSTEP_OBJ_DIR_NAME)
XADTest3_NEEDS_GUI = no

XADTest4_OBJC_FILES = $(XADTEST4_OBJC_FILES)
XADTest4_OBJC_LIBS = -lXADMaster -lUniversalDetector -lz -lbz2 -licuuc
XADTest4_LDFLAGS = -L$(GNUSTEP_BUILD_DIR)/obj \
	-L$(GNUSTEP_BUILD_DIR)/../UniversalDetector/$(GNUSTEP_OBJ_DIR_NAME)
XADTest4_NEEDS_GUI = no

XADTest5_OBJC_FILES = $(XADTEST5_OBJC_FILES)
XADTest5_OBJC_LIBS = -lXADMaster -lUniversalDetector -lz -lbz2 -licuuc
XADTest5_LDFLAGS = -L$(GNUSTEP_BUILD_DIR)/obj \
	-L$(GNUSTEP_BUILD_DIR)/../UniversalDetector/$(GNUSTEP_OBJ_DIR_NAME)
XADTest5_NEEDS_GUI = no

XADTest6_OBJC_FILES = $(XADTEST6_OBJC_FILES) $(CMDLINE_OBJC_FILES)
XADTest6_OBJC_LIBS = -lXADMaster -lUniversalDetector -lz -lbz2 -licuuc
XADTest6_LDFLAGS = -L$(GNUSTEP_BUILD_DIR)/obj \
	-L$(GNUSTEP_BUILD_DIR)/../UniversalDetector/$(GNUSTEP_OBJ_DIR_NAME)
XADTest6_NEEDS_GUI = no

include $(GNUSTEP_MAKEFILES)/library.make
include $(GNUSTEP_MAKEFILES)/tool.make