include $(GNUSTEP_MAKEFILES)/common.make

# Sources come from the pristine upstream submodule; the portability patches
# (patches/apply.sh) are applied to the submodule working tree before building.
UDSRC = UDSRC

ifeq ($(wildcard $(UDSRC)/UniversalDetector.m),)
$(error The upstream submodule is not checked out. Run 'git submodule update --init --recursive' and then './patches/apply.sh' first.)
endif

LIBRARY_NAME = UniversalDetector
UniversalDetector_OBJC_FILES = $(UDSRC)/UniversalDetector.m
UniversalDetector_C_FILES = $(UDSRC)/universalchardet/kludge.c
UniversalDetector_CC_FILES = $(UDSRC)/WrappedUniversalDetector.cpp \
	$(UDSRC)/universalchardet/CharDistribution.cpp \
	$(UDSRC)/universalchardet/JpCntx.cpp \
	$(UDSRC)/universalchardet/LangBulgarianModel.cpp \
	$(UDSRC)/universalchardet/LangCyrillicModel.cpp \
	$(UDSRC)/universalchardet/LangGreekModel.cpp \
	$(UDSRC)/universalchardet/LangHebrewModel.cpp \
	$(UDSRC)/universalchardet/LangHungarianModel.cpp \
	$(UDSRC)/universalchardet/LangThaiModel.cpp \
	$(UDSRC)/universalchardet/nsBig5Prober.cpp \
	$(UDSRC)/universalchardet/nsCharSetProber.cpp \
	$(UDSRC)/universalchardet/nsEscCharsetProber.cpp \
	$(UDSRC)/universalchardet/nsEscSM.cpp \
	$(UDSRC)/universalchardet/nsEUCJPProber.cpp \
	$(UDSRC)/universalchardet/nsEUCKRProber.cpp \
	$(UDSRC)/universalchardet/nsEUCTWProber.cpp \
	$(UDSRC)/universalchardet/nsGB2312Prober.cpp \
	$(UDSRC)/universalchardet/nsHebrewProber.cpp \
	$(UDSRC)/universalchardet/nsLatin1Prober.cpp \
	$(UDSRC)/universalchardet/nsMBCSGroupProber.cpp \
	$(UDSRC)/universalchardet/nsMBCSSM.cpp \
	$(UDSRC)/universalchardet/nsSBCharSetProber.cpp \
	$(UDSRC)/universalchardet/nsSBCSGroupProber.cpp \
	$(UDSRC)/universalchardet/nsSJISProber.cpp \
	$(UDSRC)/universalchardet/nsUniversalDetector.cpp \
	$(UDSRC)/universalchardet/nsUTF8Prober.cpp
UniversalDetector_NEEDS_GUI = no

TOOL_NAME = DetectorTest
DetectorTest_OBJC_FILES = $(UDSRC)/DetectorTest.m
DetectorTest_OBJC_LIBS = -lUniversalDetector
DetectorTest_LDFLAGS = -L$(GNUSTEP_BUILD_DIR)/obj
DetectorTest_NEEDS_GUI = no

include $(GNUSTEP_MAKEFILES)/library.make
include $(GNUSTEP_MAKEFILES)/tool.make