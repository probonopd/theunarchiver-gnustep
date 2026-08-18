/*
 * Copyright (c) 2026 Simon Peter
 *
 * SPDX-License-Identifier: LGPL-2.1-or-later
 */

#import <AppKit/AppKit.h>

extern NSString *UAEnabledFormatsKey;
extern NSString *UADestinationKey;
extern NSString *UAOtherDestinationPathKey;
extern NSString *UACreateFolderKey;
extern NSString *UASetFolderDateKey;
extern NSString *UASetDateTopLevelKey;
extern NSString *UAOverwriteKey;
extern NSString *UARevealAfterKey;
extern NSString *UATrashArchiveKey;
extern NSString *UAEncodingNameKey;
extern NSString *UAEncodingThresholdKey;
extern NSString *UAUpdateCheckKey;

typedef struct
{
	const char *name;
	const char *extensions;
} UAParserInfo;

extern const UAParserInfo UAParserList[];
extern const int UAParserListCount;

@interface PreferencesController : NSObject
{
	NSWindow *window;
	NSTableView *formatsTable;
	NSMutableArray *enabledFormats;

	NSPopUpButton *destinationPopup;
	NSTextField *otherDestinationField;
	NSButton *browseButton;

	NSPopUpButton *createFolderPopup;
	NSPopUpButton *setDatePopup;
	NSButton *setDateTopLevelCheckbox;
	NSButton *revealCheckbox;
	NSButton *trashCheckbox;

	NSPopUpButton *encodingPopup;
	NSSlider *thresholdSlider;
	NSTextField *thresholdValueLabel;
	NSButton *updateCheckbox;
}

- (void)showWindow:(id)sender;

+ (void)registerDefaults;
+ (BOOL)isFormatEnabledForPath:(NSString *)path;

@end
