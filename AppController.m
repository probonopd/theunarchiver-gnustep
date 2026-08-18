/*
 * Copyright (c) 2026 Simon Peter
 *
 * SPDX-License-Identifier: LGPL-2.1-or-later
 */

#import "AppController.h"
#import "ArchiveEntry.h"
#import "PreferencesController.h"
#import "ProgressController.h"
#import "XADString.h"
#import "Metrics.h"

@implementation AppController

- (id)init
{
	if((self=[super init]))
	{
		entries=[[NSMutableArray alloc] init];
		extracting=NO;
	}
	return self;
}

- (void)dealloc
{
	[entries release];
	[archivePath release];
	[parser release];
	[unarchiver release];
	[extractionThread release];
	[progressController release];
	[preferencesController release];
	[pendingResult release];
	[window release];
	[super dealloc];
}

- (void)applicationDidFinishLaunching:(NSNotification *)notification
{
	[PreferencesController registerDefaults];
	[self buildMenu];
	[self buildMainWindow];
	[window makeKeyAndOrderFront:nil];

	NSArray *args=[[NSProcessInfo processInfo] arguments];
	for(int i=1;i<[args count];i++)
	{
		NSString *arg=[args objectAtIndex:i];
		if([[NSFileManager defaultManager] fileExistsAtPath:arg])
		{
			[self openArchiveAtPath:arg];
			break;
		}
	}
}

- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender
{
	return NO;
}

#pragma mark Menu building

- (NSMenuItem *)mainMenuWithTitle:(NSString *)title
{
	NSMenuItem *item=[[NSMenuItem alloc] initWithTitle:title action:NULL keyEquivalent:@""];
	NSMenu *menu=[[NSMenu alloc] initWithTitle:title];
	[item setSubmenu:menu];
	[menu release];
	return item;
}

- (void)buildMenu
{
	NSMenu *mainMenu=[[NSMenu alloc] initWithTitle:@"MainMenu"];

	NSMenuItem *appItem=[self mainMenuWithTitle:@"The Unarchiver"];
	NSMenu *appMenu=[appItem submenu];
	[appMenu addItemWithTitle:@"About The Unarchiver" action:@selector(orderFrontStandardAboutPanel:) keyEquivalent:@""];
	[appMenu addItem:[NSMenuItem separatorItem]];
	id <NSMenuItem> prefItem=[appMenu addItemWithTitle:@"Preferences..." action:@selector(showPreferences:) keyEquivalent:@","];
	[prefItem setTarget:self];
	[appMenu addItem:[NSMenuItem separatorItem]];
	[appMenu addItemWithTitle:@"Quit The Unarchiver" action:@selector(terminate:) keyEquivalent:@"q"];
	[mainMenu addItem:appItem];
	[appItem release];

	NSMenuItem *fileItem=[self mainMenuWithTitle:@"File"];
	NSMenu *fileMenu=[fileItem submenu];
	id <NSMenuItem> openItem=[fileMenu addItemWithTitle:@"Open..." action:@selector(openDocument:) keyEquivalent:@"o"];
	[openItem setTarget:self];
	[fileMenu addItem:[NSMenuItem separatorItem]];
	id <NSMenuItem> extractItem=[fileMenu addItemWithTitle:@"Extract" action:@selector(extractAll:) keyEquivalent:@"e"];
	[extractItem setTarget:self];
	id <NSMenuItem> closeItem=[fileMenu addItemWithTitle:@"Close" action:@selector(closeArchive:) keyEquivalent:@"w"];
	[closeItem setTarget:self];
	[mainMenu addItem:fileItem];
	[fileItem release];

	NSMenuItem *editItem=[self mainMenuWithTitle:@"Edit"];
	NSMenu *editMenu=[editItem submenu];
	[editMenu addItemWithTitle:@"Cut" action:@selector(cut:) keyEquivalent:@"x"];
	[editMenu addItemWithTitle:@"Copy" action:@selector(copy:) keyEquivalent:@"c"];
	[editMenu addItemWithTitle:@"Paste" action:@selector(paste:) keyEquivalent:@"v"];
	[editMenu addItem:[NSMenuItem separatorItem]];
	[editMenu addItemWithTitle:@"Select All" action:@selector(selectAll:) keyEquivalent:@"a"];
	[mainMenu addItem:editItem];
	[editItem release];

	NSMenuItem *windowItem=[self mainMenuWithTitle:@"Window"];
	NSMenu *windowMenu=[windowItem submenu];
	[windowMenu addItemWithTitle:@"Minimize" action:@selector(performMiniaturize:) keyEquivalent:@"m"];
	[mainMenu addItem:windowItem];
	[windowItem release];

	NSMenuItem *helpItem=[self mainMenuWithTitle:@"Help"];
	NSMenu *helpMenu=[helpItem submenu];
	[helpMenu addItemWithTitle:@"The Unarchiver Help" action:@selector(showHelp:) keyEquivalent:@"?"];
	[mainMenu addItem:helpItem];
	[helpItem release];

	[NSApp setMainMenu:mainMenu];
	[mainMenu release];
}

#pragma mark Main window

- (void)buildMainWindow
{
	CGFloat w=640.0, h=400.0;
	NSRect contentRect=NSMakeRect(0,0,w,h);

	window=[[NSWindow alloc] initWithContentRect:contentRect
		styleMask:(NSTitledWindowMask|NSClosableWindowMask|NSMiniaturizableWindowMask|NSResizableWindowMask)
		backing:NSBackingStoreBuffered defer:YES];
	[window setTitle:@"The Unarchiver"];
	[window setDelegate:self];
	[window setReleasedWhenClosed:NO];
	[window setMinSize:NSMakeSize(METRICS_WIN_MIN_WIDTH,200)];

	contentView=[[NSView alloc] initWithFrame:contentRect];
	[contentView setAutoresizingMask:NSViewWidthSizable|NSViewHeightSizable];
	[window setContentView:contentView];

	[contentView registerForDraggedTypes:[NSArray arrayWithObject:NSFilenamesPboardType]];

	dropHint=[[NSTextField alloc] initWithFrame:NSMakeRect(0,h/2-20,w,40)];
	[dropHint setStringValue:@"Drop archives here to extract them"];
	[dropHint setEditable:NO];
	[dropHint setSelectable:NO];
	[dropHint setBordered:NO];
	[dropHint setDrawsBackground:NO];
	[dropHint setAlignment:NSCenterTextAlignment];
	[dropHint setFont:[NSFont boldSystemFontOfSize:16.0]];
	[dropHint setTextColor:[NSColor secondaryLabelColor]];
	[dropHint setAutoresizingMask:NSViewWidthSizable|NSViewMinYMargin|NSViewMaxYMargin];
	[contentView addSubview:dropHint];

	CGFloat barHeight=METRICS_BUTTON_HEIGHT+2*METRICS_SPACE_12;
	CGFloat barY=barHeight;

	tableScroll=[[NSScrollView alloc] initWithFrame:NSMakeRect(0,barY,w,h-barY)];
	[tableScroll setBorderType:NSBezelBorder];
	[tableScroll setHasVerticalScroller:YES];
	[tableScroll setAutohidesScrollers:YES];
	[tableScroll setAutoresizingMask:NSViewWidthSizable|NSViewHeightSizable];
	[contentView addSubview:tableScroll];

	table=[[NSTableView alloc] initWithFrame:NSMakeRect(0,0,0,0)];
	[table setDataSource:self];
	[table setDelegate:self];

	NSTableColumn *nameCol=[[NSTableColumn alloc] initWithIdentifier:@"name"];
	[[nameCol headerCell] setStringValue:@"Name"];
	[nameCol setWidth:300];
	[nameCol setResizingMask:NSTableColumnAutoresizingMask];
	[table addTableColumn:nameCol];
	[nameCol release];

	NSTableColumn *sizeCol=[[NSTableColumn alloc] initWithIdentifier:@"size"];
	[[sizeCol headerCell] setStringValue:@"Size"];
	[sizeCol setWidth:80];
	[table addTableColumn:sizeCol];
	[sizeCol release];

	NSTableColumn *typeCol=[[NSTableColumn alloc] initWithIdentifier:@"type"];
	[[typeCol headerCell] setStringValue:@"Type"];
	[typeCol setWidth:80];
	[table addTableColumn:typeCol];
	[typeCol release];

	[table setAutoresizingMask:NSViewWidthSizable|NSViewHeightSizable];
	[tableScroll setDocumentView:table];
	[tableScroll setHidden:YES];

	statusLabel=[[NSTextField alloc] initWithFrame:NSMakeRect(METRICS_SPACE_12,METRICS_SPACE_12,240,METRICS_BUTTON_HEIGHT)];
	[statusLabel setStringValue:@"No archive open"];
	[statusLabel setEditable:NO];
	[statusLabel setSelectable:NO];
	[statusLabel setBordered:NO];
	[statusLabel setDrawsBackground:NO];
	[statusLabel setAlignment:NSLeftTextAlignment];
	[statusLabel setAutoresizingMask:NSViewWidthSizable|NSViewMaxYMargin];
	[contentView addSubview:statusLabel];

	extractButton=[[NSButton alloc] initWithFrame:NSMakeRect(w-METRICS_SPACE_12-100,METRICS_SPACE_12,100,METRICS_BUTTON_HEIGHT)];
	[extractButton setTitle:@"Extract"];
	[extractButton setBezelStyle:NSRoundedBezelStyle];
	[extractButton setButtonType:NSMomentaryPushInButton];
	[extractButton setTarget:self];
	[extractButton setAction:@selector(extractAll:)];
	[extractButton setEnabled:NO];
	[extractButton setAutoresizingMask:NSViewMinXMargin|NSViewMaxYMargin];
	[contentView addSubview:extractButton];

	[contentView release];
}

#pragma mark Archive handling

- (void)openDocument:(id)sender
{
	NSOpenPanel *panel=[NSOpenPanel openPanel];
	[panel setCanChooseFiles:YES];
	[panel setCanChooseDirectories:NO];
	[panel setAllowsMultipleSelection:NO];
	if([panel runModalForDirectory:nil file:nil types:nil]==NSOKButton)
	{
		[self openArchiveAtPath:[[panel filenames] objectAtIndex:0]];
	}
}

- (void)closeArchive:(id)sender
{
	[parser release];
	parser=nil;
	[archivePath release];
	archivePath=nil;
	[entries removeAllObjects];
	[table reloadData];
	[tableScroll setHidden:YES];
	[dropHint setHidden:NO];
	[extractButton setEnabled:NO];
	[statusLabel setStringValue:@"No archive open"];
	[window setTitle:@"The Unarchiver"];
}

- (void)openArchiveAtPath:(NSString *)path
{
	if(extracting) return;

	if(![PreferencesController isFormatEnabledForPath:path])
	{
		NSAlert *alert=[NSAlert alertWithMessageText:@"Format Not Enabled"
			defaultButton:@"OK" alternateButton:nil otherButton:nil
			informativeTextWithFormat:@"The format of \"%@\" is not enabled in Preferences.",[path lastPathComponent]];
		[alert runModal];
		return;
	}

	NSArray *openFiles=[NSApp orderedDocuments];
	(void)openFiles;

	[archivePath release];
	archivePath=[path copy];
	[window setTitleWithRepresentedFilename:path];
	[statusLabel setStringValue:@"Reading archive..."];
	[dropHint setHidden:YES];

	NSArray *args=[NSArray arrayWithObject:path];
	[NSThread detachNewThreadSelector:@selector(parseArchiveInBackground:) toTarget:self withObject:args];
}

- (void)parseArchiveInBackground:(NSArray *)args
{
	NSAutoreleasePool *pool=[NSAutoreleasePool new];
	NSString *path=[args objectAtIndex:0];

	XADError error=0;
	parser=[[XADArchiveParser archiveParserForPath:path error:&error] retain];
	if(!parser)
	{
		[self performSelectorOnMainThread:@selector(parseFailed:) withObject:nil waitUntilDone:NO];
		[pool release];
		return;
	}

	[parser setDelegate:self];

	[parseResults release];
	parseResults=[[NSMutableArray alloc] init];

	NSString *encoding=[parser encodingName];

	NSArray *available=[XADString availableEncodingNames];
	NSArray *encodings=nil;
	if([available count])
	{
		encodings=available;
	}
	else
	{
		encodings=[NSArray arrayWithObject:encoding?encoding:XADUTF8StringEncodingName];
	}

	NSString *encodingName=nil;
	NSString *prefEncoding=[[NSUserDefaults standardUserDefaults] stringForKey:UAEncodingNameKey];
	if(prefEncoding && [prefEncoding length]>0)
	{
		encodingName=prefEncoding;
	}
	else
	{
		double confidence=[parser encodingConfidence];
		double threshold=[[NSUserDefaults standardUserDefaults] doubleForKey:UAEncodingThresholdKey];
		if(confidence<threshold && [encodings count]>1)
		{
			int selected=[self chooseEncodingOnMainThread:encodings];
			if(selected>0)
			{
				encodingName=[encodings objectAtIndex:selected-1];
			}
		}
	}

	if(encodingName)
	{
		[parser setEncodingName:encodingName];
	}

	error=[parser parseWithoutExceptions];
	if(error==XADBreakError)
	{
		[parseResults removeAllObjects];
	}
	else if(error)
	{
		NSDictionary *info=[NSDictionary dictionaryWithObjectsAndKeys:
			[NSNumber numberWithInt:error],@"error",
			[NSArray arrayWithArray:parseResults],@"entries",nil];
		[self performSelectorOnMainThread:@selector(parseFinished:) withObject:info waitUntilDone:NO];
		[pool release];
		return;
	}

	NSDictionary *info=[NSDictionary dictionaryWithObjectsAndKeys:
		[NSNumber numberWithInt:error],@"error",
		[NSArray arrayWithArray:parseResults],@"entries",nil];
	[self performSelectorOnMainThread:@selector(parseFinished:) withObject:info waitUntilDone:NO];
	[parseResults release];
	parseResults=nil;
	[pool release];
}

- (void)parseFailed:(id)dummy
{
	[statusLabel setStringValue:@"Failed to open archive"];
	NSAlert *alert=[NSAlert alertWithMessageText:@"Cannot Open Archive"
		defaultButton:@"OK" alternateButton:nil otherButton:nil
		informativeTextWithFormat:@"The file \"%@\" is not a supported archive format.",[archivePath lastPathComponent]];
	[alert runModal];
}

- (void)parseFinished:(NSDictionary *)info
{
	int error=[[info objectForKey:@"error"] intValue];
	NSArray *result=[info objectForKey:@"entries"];

	[entries removeAllObjects];
	for(NSDictionary *dict in result)
	{
		ArchiveEntry *entry=[[ArchiveEntry alloc] initWithDictionary:dict];
		[entries addObject:entry];
		[entry release];
	}

	if(error)
	{
		[statusLabel setStringValue:@"Failed to read archive"];
		NSAlert *alert=[NSAlert alertWithMessageText:@"Cannot Read Archive"
			defaultButton:@"OK" alternateButton:nil otherButton:nil
			informativeTextWithFormat:@"Could not read \"%@\".",[archivePath lastPathComponent]];
		[alert runModal];
		[tableScroll setHidden:YES];
		[dropHint setHidden:NO];
		[extractButton setEnabled:NO];
		return;
	}

	[table reloadData];
	[tableScroll setHidden:NO];
	[extractButton setEnabled:YES];
	[statusLabel setStringValue:[NSString stringWithFormat:@"%d items",(int)[entries count]]];
}

- (int)chooseEncodingOnMainThread:(NSArray *)encodings
{
	NSString *path=[archivePath copy];
	NSMutableArray *names=[NSMutableArray arrayWithCapacity:[encodings count]];
	for(NSArray *encodingarray in encodings)
	{
		if([encodingarray count]<2) continue;
		NSString *name=[encodingarray objectAtIndex:1];
		if(name) [names addObject:name];
	}
	if([names count]==0) return 0;
	[pendingResult release];
	pendingResult=nil;
	[self performSelectorOnMainThread:@selector(askEncoding:)
		withObject:[NSArray arrayWithObjects:names,path,nil] waitUntilDone:YES];
	[path release];
	if(!pendingResult) return 0;
	int idx=[names indexOfObject:pendingResult];
	[pendingResult release];
	pendingResult=nil;
	return idx+1;
}

- (id)askEncoding:(NSArray *)args
{
	NSArray *encodings=[args objectAtIndex:0];
	NSString *path=[args objectAtIndex:1];

	CGFloat w=420.0, h=140.0;
	NSPanel *panel=[[NSPanel alloc] initWithContentRect:NSMakeRect(0,0,w,h)
		styleMask:NSTitledWindowMask backing:NSBackingStoreBuffered defer:YES];
	[panel setTitle:@"Filename Encoding"];

	NSView *view=[panel contentView];

	NSTextField *msg=[[NSTextField alloc] initWithFrame:NSMakeRect(METRICS_SPACE_24,h-2*METRICS_SPACE_16-16,w-2*METRICS_SPACE_24,16)];
	[msg setEditable:NO];
	[msg setSelectable:NO];
	[msg setBordered:NO];
	[msg setDrawsBackground:NO];
	[msg setStringValue:[NSString stringWithFormat:@"The encoding of filenames in \"%@\" could not be determined. Please choose one:",[path lastPathComponent]]];
	[view addSubview:msg];
	[msg release];

	NSPopUpButton *popup=[[NSPopUpButton alloc] initWithFrame:NSMakeRect(METRICS_SPACE_24,h-3*METRICS_SPACE_16-16-16-8,w-2*METRICS_SPACE_24,METRICS_BUTTON_HEIGHT)];
	[popup addItemsWithTitles:encodings];
	[view addSubview:popup];

	NSButton *ok=[[NSButton alloc] initWithFrame:NSMakeRect(w-2*METRICS_SPACE_24-160,METRICS_SPACE_16,72,METRICS_BUTTON_HEIGHT)];
	[ok setTitle:@"OK"];
	[ok setBezelStyle:NSRoundedBezelStyle];
	[ok setButtonType:NSMomentaryPushInButton];
	[ok setKeyEquivalent:@"\r"];
	[ok setTarget:self];
	[ok setAction:@selector(modalOK:)];
	[view addSubview:ok];

	NSButton *cancel=[[NSButton alloc] initWithFrame:NSMakeRect(w-METRICS_SPACE_24-72,METRICS_SPACE_16,72,METRICS_BUTTON_HEIGHT)];
	[cancel setTitle:@"Cancel"];
	[cancel setBezelStyle:NSRoundedBezelStyle];
	[cancel setButtonType:NSMomentaryPushInButton];
	[cancel setKeyEquivalent:@"\033"];
	[cancel setTarget:self];
	[cancel setAction:@selector(modalCancel:)];
	[view addSubview:cancel];

	int code=[NSApp runModalForWindow:panel];
	NSString *selected=nil;
	if(code==1) selected=[[popup titleOfSelectedItem] retain];
	[popup release];
	[ok release];
	[cancel release];
	[panel release];
	[pendingResult release];
	pendingResult=[selected autorelease];
	return nil;
}

#pragma mark Extraction

- (void)extractAll:(id)sender
{
	if(extracting) return;
	if(!parser) return;

	NSString *destination=[self destinationForExtraction];
	if(!destination) return;

	NSString *name=[parser name];
	NSString *path=[parser filename];

	NSMutableArray *entrydicts=[NSMutableArray arrayWithCapacity:[entries count]];
	for(ArchiveEntry *entry in entries)
	{
		[entrydicts addObject:[entry dictionary]];
	}

	XADSimpleUnarchiver *u=[[XADSimpleUnarchiver alloc] initWithArchiveParser:parser entries:entrydicts];
	[u setDelegate:self];
	[u setDestination:destination];

	int createFolder=[[NSUserDefaults standardUserDefaults] integerForKey:UACreateFolderKey];
	if(createFolder==0)
	{
		[u setEnclosingDirectoryName:nil];
	}
	else if(createFolder==2)
	{
		[u setEnclosingDirectoryName:[[name stringByDeletingPathExtension] lastPathComponent]];
		[u setRemovesEnclosingDirectoryForSoloItems:NO];
	}
	else
	{
		if([[NSUserDefaults standardUserDefaults] boolForKey:UASetDateTopLevelKey])
			[u setCopiesArchiveModificationTimeToSoloItems:YES];
	}

	if([[NSUserDefaults standardUserDefaults] boolForKey:UASetFolderDateKey])
		[u setCopiesArchiveModificationTimeToEnclosingDirectory:YES];

	int overwrite=[[NSUserDefaults standardUserDefaults] integerForKey:UAOverwriteKey];
	[u setAlwaysOverwritesFiles:(overwrite==1)];
	[u setAlwaysRenamesFiles:(overwrite==2)];
	[u setAlwaysSkipsFiles:(overwrite==3)];

	if(!progressController)
		progressController=[[ProgressController alloc] init];
	[progressController showForArchive:[name lastPathComponent]];

	extracting=YES;
	[extractButton setEnabled:NO];
	[statusLabel setStringValue:@"Extracting..."];

	NSMutableDictionary *dict=[NSMutableDictionary dictionary];
	[dict setObject:u forKey:@"unarchiver"];
	[dict setObject:path forKey:@"path"];
	[dict setObject:name forKey:@"name"];
	[dict setObject:destination forKey:@"destination"];

	[NSThread detachNewThreadSelector:@selector(extractInBackground:) toTarget:self withObject:dict];
}

- (NSString *)destinationForExtraction
{
	int mode=[[NSUserDefaults standardUserDefaults] integerForKey:UADestinationKey];
	if(mode==1)
	{
		NSOpenPanel *panel=[NSOpenPanel openPanel];
		[panel setCanChooseFiles:NO];
		[panel setCanChooseDirectories:YES];
		[panel setAllowsMultipleSelection:NO];
		if([panel runModalForDirectory:nil file:nil types:nil]==NSOKButton)
			return [[panel filenames] objectAtIndex:0];
		return nil;
	}
	else if(mode==2)
	{
		NSString *path=[[NSUserDefaults standardUserDefaults] stringForKey:UAOtherDestinationPathKey];
		if(path && [path length]>0) return path;
	}
	return [archivePath stringByDeletingLastPathComponent];
}

- (void)extractInBackground:(NSDictionary *)dict
{
	NSAutoreleasePool *pool=[NSAutoreleasePool new];
	XADSimpleUnarchiver *u=[dict objectForKey:@"unarchiver"];
	NSString *path=[dict objectForKey:@"path"];
	NSString *name=[dict objectForKey:@"name"];
	NSString *destination=[dict objectForKey:@"destination"];

	XADError error=[u unarchive];

	NSMutableDictionary *info=[NSMutableDictionary dictionary];
	[info setObject:[NSNumber numberWithInt:error] forKey:@"error"];
	[info setObject:path forKey:@"path"];
	[info setObject:name forKey:@"name"];
	[info setObject:destination forKey:@"destination"];
	if([u wasSoloItem]) [info setObject:[u soloItem] forKey:@"solo"];
	[info setObject:[u createdItemOrActualDestination] forKey:@"created"];

	[self performSelectorOnMainThread:@selector(extractFinished:) withObject:info waitUntilDone:NO];
	[pool release];
}

- (void)extractFinished:(NSDictionary *)info
{
	int error=[[info objectForKey:@"error"] intValue];
	NSString *created=[info objectForKey:@"created"];

	extracting=NO;
	[progressController hide];
	[extractButton setEnabled:YES];
	[statusLabel setStringValue:@"Extraction complete"];

	if(error==XADBreakError)
	{
		[statusLabel setStringValue:@"Extraction cancelled"];
		return;
	}

	if(error)
	{
		[statusLabel setStringValue:@"Extraction failed"];
		NSAlert *alert=[NSAlert alertWithMessageText:@"Extraction Failed"
			defaultButton:@"OK" alternateButton:nil otherButton:nil
			informativeTextWithFormat:@"Could not extract \"%@\" to \"%@\".",[info objectForKey:@"name"],[info objectForKey:@"destination"]];
		[alert runModal];
		return;
	}

	if([[NSUserDefaults standardUserDefaults] boolForKey:UATrashArchiveKey])
	{
		NSString *path=[info objectForKey:@"path"];
		[self moveToTrash:path];
	}

	if([[NSUserDefaults standardUserDefaults] boolForKey:UARevealAfterKey] && created)
	{
		[[NSWorkspace sharedWorkspace] selectFile:created inFileViewerRootedAtPath:[created stringByDeletingLastPathComponent]];
	}
}

- (void)moveToTrash:(NSString *)path
{
	NSString *trashDir=[NSString pathWithComponents:
		[NSArray arrayWithObjects:NSHomeDirectory(),@".local","share","Trash","files",nil]];
	if(![[NSFileManager defaultManager] fileExistsAtPath:trashDir])
		return;

	NSString *dest=[trashDir stringByAppendingPathComponent:[path lastPathComponent]];
	int i=1;
	while([[NSFileManager defaultManager] fileExistsAtPath:dest])
	{
		dest=[[trashDir stringByAppendingPathComponent:[path lastPathComponent]]
			stringByAppendingString:[NSString stringWithFormat:@" %d",i++]];
	}
	NSError *err=nil;
	if(![[NSFileManager defaultManager] moveItemAtPath:path toPath:dest error:&err])
	{
		NSLog(@"Failed to move to trash: %@",err);
	}
}

#pragma mark Password handling

- (void)archiveParser:(XADArchiveParser *)aParser foundEntryWithDictionary:(NSDictionary *)dict
{
	[parseResults addObject:dict];
}

- (BOOL)archiveParsingShouldStop:(XADArchiveParser *)aParser
{
	return NO;
}

- (void)archiveParserNeedsPassword:(XADArchiveParser *)aParser
{
	NSString *password=[self requestPasswordOnMainThread];
	if(password) [aParser setPassword:password];
}

- (void)simpleUnarchiverNeedsPassword:(XADSimpleUnarchiver *)aUnarchiver
{
	NSString *password=[self requestPasswordOnMainThread];
	if(password) [aUnarchiver setPassword:password];
}

- (NSString *)requestPasswordOnMainThread
{
	[pendingResult release];
	pendingResult=nil;
	[self performSelectorOnMainThread:@selector(requestPasswordDialog) withObject:nil waitUntilDone:YES];
	NSString *result=[pendingResult retain];
	[pendingResult release];
	pendingResult=nil;
	return [result autorelease];
}

- (id)requestPasswordDialog
{
	CGFloat w=420.0, h=140.0;
	NSPanel *panel=[[NSPanel alloc] initWithContentRect:NSMakeRect(0,0,w,h)
		styleMask:NSTitledWindowMask backing:NSBackingStoreBuffered defer:YES];
	[panel setTitle:@"Password Required"];

	NSView *view=[panel contentView];

	NSTextField *msg=[[NSTextField alloc] initWithFrame:NSMakeRect(METRICS_SPACE_24,h-2*METRICS_SPACE_16-16,w-2*METRICS_SPACE_24,16)];
	[msg setEditable:NO];
	[msg setSelectable:NO];
	[msg setBordered:NO];
	[msg setDrawsBackground:NO];
	[msg setStringValue:@"This archive is encrypted. Please enter the password:"];
	[view addSubview:msg];
	[msg release];

	NSSecureTextField *field=[[NSSecureTextField alloc] initWithFrame:NSMakeRect(METRICS_SPACE_24,h-3*METRICS_SPACE_16-16-16-8,w-2*METRICS_SPACE_24,METRICS_BUTTON_HEIGHT)];
	[view addSubview:field];

	NSButton *ok=[[NSButton alloc] initWithFrame:NSMakeRect(w-2*METRICS_SPACE_24-160,METRICS_SPACE_16,72,METRICS_BUTTON_HEIGHT)];
	[ok setTitle:@"Extract"];
	[ok setBezelStyle:NSRoundedBezelStyle];
	[ok setButtonType:NSMomentaryPushInButton];
	[ok setKeyEquivalent:@"\r"];
	[ok setTarget:self];
	[ok setAction:@selector(modalOK:)];
	[view addSubview:ok];

	NSButton *cancel=[[NSButton alloc] initWithFrame:NSMakeRect(w-METRICS_SPACE_24-72,METRICS_SPACE_16,72,METRICS_BUTTON_HEIGHT)];
	[cancel setTitle:@"Cancel"];
	[cancel setBezelStyle:NSRoundedBezelStyle];
	[cancel setButtonType:NSMomentaryPushInButton];
	[cancel setKeyEquivalent:@"\033"];
	[cancel setTarget:self];
	[cancel setAction:@selector(modalCancel:)];
	[view addSubview:cancel];

	int code=[NSApp runModalForWindow:panel];
	NSString *password=nil;
	if(code==1) password=[[field stringValue] retain];
	[field release];
	[ok release];
	[cancel release];
	[panel release];
	[pendingResult release];
	pendingResult=[password autorelease];
	return nil;
}

#pragma mark Modal panel helpers

- (void)modalOK:(id)sender
{
	[NSApp stopModalWithCode:1];
}

- (void)modalCancel:(id)sender
{
	[NSApp stopModalWithCode:0];
}

#pragma mark Progress delegate

- (BOOL)extractionShouldStopForSimpleUnarchiver:(XADSimpleUnarchiver *)aUnarchiver
{
	return [progressController isCancelled];
}

- (void)simpleUnarchiver:(XADSimpleUnarchiver *)aUnarchiver willExtractEntryWithDictionary:(NSDictionary *)dict to:(NSString *)path
{
	id <XADString> name=[dict objectForKey:XADFileNameKey];
	NSString *file=[name string];
	if(!file) file=@"";
	[self performSelectorOnMainThread:@selector(updateCurrentFile:) withObject:file waitUntilDone:NO];
}

- (NSString *)simpleUnarchiver:(XADSimpleUnarchiver *)aUnarchiver encodingNameForXADString:(id <XADString>)string
{
	NSString *prefEncoding=[[NSUserDefaults standardUserDefaults] stringForKey:UAEncodingNameKey];
	if(prefEncoding && [prefEncoding length]>0) return prefEncoding;
	return [string encodingName];
}

- (void)simpleUnarchiver:(XADSimpleUnarchiver *)aUnarchiver
	estimatedExtractionProgressForEntryWithDictionary:(NSDictionary *)dict
	fileProgress:(double)fileprogress totalProgress:(double)totalprogress
{
	if(totalprogress<0 || totalprogress>1) totalprogress=0;
	NSNumber *progress=[NSNumber numberWithDouble:totalprogress];
	[self performSelectorOnMainThread:@selector(updateProgressOnMain:) withObject:progress waitUntilDone:NO];
}

- (void)updateCurrentFile:(NSString *)file
{
	if(progressController) [progressController setCurrentFile:file];
}

- (void)updateProgressOnMain:(NSNumber *)progress
{
	if(progressController) [progressController updateProgress:[progress doubleValue] currentFile:nil];
}

#pragma mark Overwrite conflict handling

- (NSString *)simpleUnarchiver:(XADSimpleUnarchiver *)aUnarchiver
	replacementPathForEntryWithDictionary:(NSDictionary *)dict
	originalPath:(NSString *)path suggestedPath:(NSString *)unique
{
	int overwrite=[[NSUserDefaults standardUserDefaults] integerForKey:UAOverwriteKey];
	if(overwrite==1)
		return path;
	if(overwrite==3)
		return nil;
	if(overwrite==2)
		return unique;
	return unique;
}

#pragma mark Drag and drop

- (NSDragOperation)draggingEntered:(id <NSDraggingInfo>)sender
{
	if(extracting) return NSDragOperationNone;
	NSPasteboard *pboard=[sender draggingPasteboard];
	if([[pboard types] containsObject:NSFilenamesPboardType])
		return NSDragOperationCopy;
	return NSDragOperationNone;
}

- (NSDragOperation)draggingUpdated:(id <NSDraggingInfo>)sender
{
	return [self draggingEntered:sender];
}

- (BOOL)performDragOperation:(id <NSDraggingInfo>)sender
{
	NSPasteboard *pboard=[sender draggingPasteboard];
	if(![[pboard types] containsObject:NSFilenamesPboardType])
		return NO;
	NSArray *files=[pboard propertyListForType:NSFilenamesPboardType];
	if([files count]>0)
	{
		[self openArchiveAtPath:[files objectAtIndex:0]];
		return YES;
	}
	return NO;
}

#pragma mark Preferences

- (void)showPreferences:(id)sender
{
	if(!preferencesController)
		preferencesController=[[PreferencesController alloc] init];
	[preferencesController showWindow:sender];
}

- (BOOL)isFormatEnabledForPath:(NSString *)path
{
	return [PreferencesController isFormatEnabledForPath:path];
}

#pragma mark Table data source

- (NSInteger)numberOfRowsInTableView:(NSTableView *)aTableView
{
	return [entries count];
}

- (id)tableView:(NSTableView *)aTableView objectValueForTableColumn:(NSTableColumn *)aTableColumn row:(NSInteger)rowIndex
{
	ArchiveEntry *entry=[entries objectAtIndex:rowIndex];
	if([[aTableColumn identifier] isEqual:@"name"])
		return [entry name];
	if([[aTableColumn identifier] isEqual:@"size"])
		return [entry displaySize];
	if([[aTableColumn identifier] isEqual:@"type"])
		return [entry displayType];
	return @"";
}

#pragma mark Window delegate

- (BOOL)windowShouldClose:(id)sender
{
	if(extracting) return NO;
	return YES;
}

@end
