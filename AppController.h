/*
 * Copyright (c) 2026 Simon Peter
 *
 * SPDX-License-Identifier: LGPL-2.1-or-later
 */

#import <AppKit/AppKit.h>
#import "XADArchiveParser.h"
#import "XADSimpleUnarchiver.h"

@class ProgressController;
@class PreferencesController;

@interface AppController : NSObject <NSApplicationDelegate, NSWindowDelegate,
	NSTableViewDataSource, NSTableViewDelegate>
{
	NSWindow *window;
	NSView *contentView;
	NSTextField *dropHint;
	NSScrollView *tableScroll;
	NSTableView *table;
	NSButton *extractButton;
	NSTextField *statusLabel;
	NSButton *cancelButton;

	NSMutableArray *entries;
	NSMutableArray *parseResults;
	NSString *archivePath;
	XADArchiveParser *parser;
	XADSimpleUnarchiver *unarchiver;
	NSThread *extractionThread;
	BOOL extracting;

	ProgressController *progressController;
	PreferencesController *preferencesController;
	NSString *pendingResult;
}

- (void)openArchiveAtPath:(NSString *)path;
- (void)extractAll:(id)sender;
- (void)showPreferences:(id)sender;

- (BOOL)isFormatEnabledForPath:(NSString *)path;

@end
