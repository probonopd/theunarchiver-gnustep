/*
 * Copyright (c) 2026 Simon Peter
 *
 * SPDX-License-Identifier: LGPL-2.1-or-later
 */

#import <AppKit/AppKit.h>

@interface NSApplication (TUCompatibility)
-(id)dockTile;
@end

@interface NSURL (TUCompatibility)
-(BOOL)startAccessingSecurityScopedResource;
-(void)stopAccessingSecurityScopedResource;
@end

@interface NSScriptCommand (TUCompatibility)
-(id)initWithCommandDescription:(id)commandDescription;
-(id)directParameter;
-(id)evaluatedArguments;
-(void)suspendExecution;
-(void)resumeExecutionWithResult:(id)result;
-(void)setScriptErrorNumber:(int)number;
-(void)setScriptErrorString:(NSString *)string;
@end

@interface NSColorSpace (TUCompatibility)
+(NSColorSpace *)sRGBColorSpace;
@end