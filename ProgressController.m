/*
 * Copyright (c) 2026 Simon Peter
 *
 * SPDX-License-Identifier: LGPL-2.1-or-later
 */

#import "ProgressController.h"
#import "Metrics.h"

@implementation ProgressController

- (id)init
{
	if((self=[super init]))
	{
		isCancelled=NO;

		CGFloat w=480.0, h=140.0;
		panel=[[NSPanel alloc] initWithContentRect:NSMakeRect(0,0,w,h)
			styleMask:(NSTitledWindowMask|NSClosableWindowMask)
			backing:NSBackingStoreBuffered defer:YES];
		[panel setTitle:@"The Unarchiver"];
		[panel setHidesOnDeactivate:NO];
		[panel setFloatingPanel:NO];

		NSView *view=[panel contentView];

		statusLabel=[[NSTextField alloc] initWithFrame:NSMakeRect(METRICS_SPACE_24,h-2*METRICS_SPACE_16-16,w-2*METRICS_SPACE_24,16)];
		[statusLabel setEditable:NO];
		[statusLabel setSelectable:NO];
		[statusLabel setBordered:NO];
		[statusLabel setDrawsBackground:NO];
		[statusLabel setAutoresizingMask:NSViewWidthSizable|NSViewMinYMargin];
		[view addSubview:statusLabel];

		fileLabel=[[NSTextField alloc] initWithFrame:NSMakeRect(METRICS_SPACE_24,h-3*METRICS_SPACE_16-16-16-8,w-2*METRICS_SPACE_24,16)];
		[fileLabel setEditable:NO];
		[fileLabel setSelectable:NO];
		[fileLabel setBordered:NO];
		[fileLabel setDrawsBackground:NO];
		[fileLabel setTextColor:[NSColor secondaryLabelColor]];
		[fileLabel setAutoresizingMask:NSViewWidthSizable|NSViewMinYMargin];
		[view addSubview:fileLabel];

		indicator=[[NSProgressIndicator alloc] initWithFrame:NSMakeRect(METRICS_SPACE_24,3*METRICS_SPACE_16+8,w-2*METRICS_SPACE_24-80-8,16)];
		[indicator setStyle:NSProgressIndicatorBarStyle];
		[indicator setIndeterminate:NO];
		[indicator setMinValue:0.0];
		[indicator setMaxValue:1.0];
		[indicator setDoubleValue:0.0];
		[indicator setAutoresizingMask:NSViewWidthSizable|NSViewMaxYMargin];
		[view addSubview:indicator];

		cancelButton=[[NSButton alloc] initWithFrame:NSMakeRect(w-METRICS_SPACE_24-80,METRICS_SPACE_16,80,METRICS_BUTTON_HEIGHT)];
		[cancelButton setTitle:@"Cancel"];
		[cancelButton setBezelStyle:NSRoundedBezelStyle];
		[cancelButton setButtonType:NSMomentaryPushInButton];
		[cancelButton setTarget:self];
		[cancelButton setAction:@selector(cancel:)];
		[cancelButton setAutoresizingMask:NSViewMinXMargin|NSViewMaxYMargin];
		[view addSubview:cancelButton];
	}
	return self;
}

- (void)dealloc
{
	[panel release];
	[indicator release];
	[fileLabel release];
	[statusLabel release];
	[cancelButton release];
	[super dealloc];
}

- (void)showForArchive:(NSString *)archiveName
{
	isCancelled=NO;
	[statusLabel setStringValue:[NSString stringWithFormat:@"Extracting \"%@\"...",archiveName]];
	[fileLabel setStringValue:@""];
	[indicator setDoubleValue:0.0];
	[panel center];
	[panel makeKeyAndOrderFront:nil];
}

- (void)hide
{
	[panel orderOut:nil];
}

- (void)updateProgress:(double)progress currentFile:(NSString *)file
{
	[indicator setDoubleValue:progress];
	if(file) [fileLabel setStringValue:file];
}

- (void)setCurrentFile:(NSString *)file
{
	if(file) [fileLabel setStringValue:file];
}

- (BOOL)isCancelled
{
	return isCancelled;
}

- (void)cancel:(id)sender
{
	isCancelled=YES;
	[statusLabel setStringValue:@"Cancelling..."];
}

@end
