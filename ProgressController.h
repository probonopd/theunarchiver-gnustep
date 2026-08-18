/*
 * Copyright (c) 2026 Simon Peter
 *
 * SPDX-License-Identifier: LGPL-2.1-or-later
 */

#import <AppKit/AppKit.h>

@interface ProgressController : NSObject
{
	NSPanel *panel;
	NSProgressIndicator *indicator;
	NSTextField *fileLabel;
	NSTextField *statusLabel;
	NSButton *cancelButton;
	BOOL isCancelled;
}

- (void)showForArchive:(NSString *)archiveName;
- (void)hide;
- (void)updateProgress:(double)progress currentFile:(NSString *)file;
- (void)setCurrentFile:(NSString *)file;
- (BOOL)isCancelled;
- (void)cancel:(id)sender;

@end
