/*
 * Copyright (c) 2026 Simon Peter
 *
 * SPDX-License-Identifier: LGPL-2.1-or-later
 */

#import <AppKit/AppKit.h>
#import "AppController.h"

int main(int argc, const char **argv)
{
	NSAutoreleasePool *pool=[NSAutoreleasePool new];
	NSApplication *app=[NSApplication sharedApplication];
	AppController *controller=[[AppController alloc] init];
	[app setDelegate:controller];
	[app run];
	[controller release];
	[pool release];
	return 0;
}