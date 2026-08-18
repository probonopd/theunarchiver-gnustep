/*
 * Copyright (c) 2026 Simon Peter
 *
 * SPDX-License-Identifier: LGPL-2.1-or-later
 */

#import <Foundation/Foundation.h>

@interface ArchiveEntry : NSObject
{
	NSString *name;
	unsigned long long size;
	BOOL isDirectory;
	BOOL isEncrypted;
	NSDictionary *dictionary;
}

- (id)initWithDictionary:(NSDictionary *)dict;

- (NSString *)name;
- (unsigned long long)size;
- (BOOL)isDirectory;
- (BOOL)isEncrypted;
- (NSString *)displaySize;
- (NSString *)displayType;
- (NSDictionary *)dictionary;

@end
