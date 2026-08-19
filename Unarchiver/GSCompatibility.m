/*
 * Copyright (c) 2026 Simon Peter
 *
 * SPDX-License-Identifier: LGPL-2.1-or-later
 */

#import "GSCompatibility.h"

@implementation NSApplication (TUCompatibility)
-(id)dockTile
{
	return nil;
}
@end

@implementation NSURL (TUCompatibility)
-(BOOL)startAccessingSecurityScopedResource
{
	return YES;
}

-(void)stopAccessingSecurityScopedResource
{
}
@end

// GNUstep's NSScriptCommand is an empty class (no AppleScript support), so
// the upstream TUUnarchiveScriptCommand would otherwise trip over its
// NSScriptCommand superclass methods. Provide inert stand-ins: the command
// is never instantiated on GNUstep.
@implementation NSScriptCommand (TUCompatibility)
-(id)initWithCommandDescription:(id)commandDescription
{
	return [self init];
}

-(id)directParameter
{
	return nil;
}

-(id)evaluatedArguments
{
	return nil;
}

-(void)suspendExecution
{
}

-(void)resumeExecutionWithResult:(id)result
{
}

-(void)setScriptErrorNumber:(int)number
{
}

-(void)setScriptErrorString:(NSString *)string
{
}
@end

@implementation NSColorSpace (TUCompatibility)
+(NSColorSpace *)sRGBColorSpace
{
	// Used only by the dock tile progress bar, which is not shown on GNUstep.
	return [NSColorSpace deviceRGBColorSpace];
}
@end