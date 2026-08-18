/*
 * Copyright (c) 2026 Simon Peter
 *
 * SPDX-License-Identifier: LGPL-2.1-or-later
 */

#import "ArchiveEntry.h"
#import "XADArchiveParser.h"

@implementation ArchiveEntry

- (id)initWithDictionary:(NSDictionary *)dict
{
	if((self=[super init]))
	{
		dictionary=[dict retain];

		XADPath *path=[dict objectForKey:XADFileNameKey];
		name=[[path sanitizedPathString] retain];

		NSNumber *sizenum=[dict objectForKey:XADFileSizeKey];
		if(sizenum) size=[sizenum longLongValue];
		else size=0;

		NSNumber *dirnum=[dict objectForKey:XADIsDirectoryKey];
		isDirectory=dirnum&&[dirnum boolValue];

		NSNumber *encnum=[dict objectForKey:XADIsEncryptedKey];
		isEncrypted=encnum&&[encnum boolValue];
	}
	return self;
}

- (void)dealloc
{
	[name release];
	[dictionary release];
	[super dealloc];
}

- (NSString *)name { return name; }
- (unsigned long long)size { return size; }
- (BOOL)isDirectory { return isDirectory; }
- (BOOL)isEncrypted { return isEncrypted; }
- (NSDictionary *)dictionary { return dictionary; }

- (NSString *)displaySize
{
	if(isDirectory) return @"--";
	if(size==0) return @"0 bytes";

	static const char *units[]={"bytes","KB","MB","GB","TB"};
	int unit=0;
	double s=(double)size;
	while(s>=1024.0 && unit<4)
	{
		s/=1024.0;
		unit++;
	}

	if(unit==0) return [NSString stringWithFormat:@"%.0f %s",s,units[unit]];
	else return [NSString stringWithFormat:@"%.1f %s",s,units[unit]];
}

- (NSString *)displayType
{
	if(isDirectory) return @"Folder";
	if(isEncrypted) return @"Encrypted";
	return @"File";
}

@end
