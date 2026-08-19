include $(GNUSTEP_MAKEFILES)/common.make

LIBRARY_NAME = UniversalDetector
UniversalDetector_OBJC_FILES = UniversalDetector.m
UniversalDetector_C_FILES = universalchardet/kludge.c
UniversalDetector_CC_FILES = WrappedUniversalDetector.cpp \
	universalchardet/CharDistribution.cpp \
	universalchardet/JpCntx.cpp \
	universalchardet/LangBulgarianModel.cpp \
	universalchardet/LangCyrillicModel.cpp \
	universalchardet/LangGreekModel.cpp \
	universalchardet/LangHebrewModel.cpp \
	universalchardet/LangHungarianModel.cpp \
	universalchardet/LangThaiModel.cpp \
	universalchardet/nsBig5Prober.cpp \
	universalchardet/nsCharSetProber.cpp \
	universalchardet/nsEscCharsetProber.cpp \
	universalchardet/nsEscSM.cpp \
	universalchardet/nsEUCJPProber.cpp \
	universalchardet/nsEUCKRProber.cpp \
	universalchardet/nsEUCTWProber.cpp \
	universalchardet/nsGB2312Prober.cpp \
	universalchardet/nsHebrewProber.cpp \
	universalchardet/nsLatin1Prober.cpp \
	universalchardet/nsMBCSGroupProber.cpp \
	universalchardet/nsMBCSSM.cpp \
	universalchardet/nsSBCharSetProber.cpp \
	universalchardet/nsSBCSGroupProber.cpp \
	universalchardet/nsSJISProber.cpp \
	universalchardet/nsUniversalDetector.cpp \
	universalchardet/nsUTF8Prober.cpp
UniversalDetector_NEEDS_GUI = no

TOOL_NAME = DetectorTest
DetectorTest_OBJC_FILES = DetectorTest.m
DetectorTest_OBJC_LIBS = -lUniversalDetector
DetectorTest_LDFLAGS = -L$(GNUSTEP_BUILD_DIR)/obj
DetectorTest_NEEDS_GUI = no

include $(GNUSTEP_MAKEFILES)/library.make
include $(GNUSTEP_MAKEFILES)/tool.make