/*
 * Copyright (c) 2026 Simon Peter
 *
 * SPDX-License-Identifier: LGPL-2.1-or-later
 */

#import "PreferencesController.h"
#import "XADString.h"
#import "Metrics.h"

NSString *UAEnabledFormatsKey=@"UAEnabledFormats";
NSString *UADestinationKey=@"UADestination";
NSString *UAOtherDestinationPathKey=@"UAOtherDestinationPath";
NSString *UACreateFolderKey=@"UACreateFolder";
NSString *UASetFolderDateKey=@"UASetFolderDate";
NSString *UASetDateTopLevelKey=@"UASetDateTopLevel";
NSString *UAOverwriteKey=@"UAOverwrite";
NSString *UARevealAfterKey=@"UARevealAfter";
NSString *UATrashArchiveKey=@"UATrashArchive";
NSString *UAEncodingNameKey=@"UAEncodingName";
NSString *UAEncodingThresholdKey=@"UAEncodingThreshold";
NSString *UAUpdateCheckKey=@"UAUpdateCheck";

const UAParserInfo UAParserList[]=
{
	{ "7-Zip", "7z" },
	{ "ALZip", "alz" },
	{ "ARJ", "arj" },
	{ "ARC", "arc" },
	{ "BinHex", "hqx" },
	{ "Bzip2", "bz2,tbz2,tbz" },
	{ "CAB", "cab" },
	{ "Compact Pro", "cpt" },
	{ "Compress (.Z)", "Z" },
	{ "Cpio", "cpio" },
	{ "DiskDoubler", "dd" },
	{ "Gzip", "gz,tgz" },
	{ "ISO 9660", "iso" },
	{ "LhA / LZH", "lha,lzh" },
	{ "LZX", "lzx" },
	{ "LZMA", "lzma" },
	{ "MacBinary", "bin" },
	{ "NDS", "nds" },
	{ "NSIS", "exe" },
	{ "PackIt", "pit" },
	{ "PDF", "pdf" },
	{ "PowerPacker", "pp" },
	{ "RAR", "rar,r00,r01,r02,r03" },
	{ "RAR 5", "rar" },
	{ "RPM", "rpm" },
	{ "Squeeze", "sqz" },
	{ "StuffIt", "sit" },
	{ "StuffIt X", "sitx" },
	{ "SWF", "swf" },
	{ "Tar", "tar" },
	{ "WARC", "warc" },
	{ "XAR", "xar" },
	{ "XZ", "xz,txz" },
	{ "ZIP", "zip,zipx" },
	{ "Zoo", "zoo" },
};

const int UAParserListCount=sizeof(UAParserList)/sizeof(UAParserInfo);

@implementation PreferencesController

static NSArray *DefaultEnabledFormats(void)
{
	NSMutableArray *names=[NSMutableArray array];
	for(int i=0;i<UAParserListCount;i++)
		[names addObject:[NSString stringWithUTF8String:UAParserList[i].name]];
	return names;
}

+ (void)registerDefaults
{
	NSMutableDictionary *defaults=[NSMutableDictionary dictionary];
	[defaults setObject:DefaultEnabledFormats() forKey:UAEnabledFormatsKey];
	[defaults setObject:[NSNumber numberWithInt:0] forKey:UADestinationKey];
	[defaults setObject:@"" forKey:UAOtherDestinationPathKey];
	[defaults setObject:[NSNumber numberWithInt:1] forKey:UACreateFolderKey];
	[defaults setObject:[NSNumber numberWithBool:YES] forKey:UASetFolderDateKey];
	[defaults setObject:[NSNumber numberWithBool:YES] forKey:UASetDateTopLevelKey];
	[defaults setObject:[NSNumber numberWithInt:2] forKey:UAOverwriteKey];
	[defaults setObject:[NSNumber numberWithBool:YES] forKey:UARevealAfterKey];
	[defaults setObject:[NSNumber numberWithBool:NO] forKey:UATrashArchiveKey];
	[defaults setObject:@"" forKey:UAEncodingNameKey];
	[defaults setObject:[NSNumber numberWithInt:35] forKey:UAEncodingThresholdKey];
	[defaults setObject:[NSNumber numberWithBool:NO] forKey:UAUpdateCheckKey];
	[[NSUserDefaults standardUserDefaults] registerDefaults:defaults];
}

- (id)init
{
	if((self=[super init]))
	{
		enabledFormats=[[[NSUserDefaults standardUserDefaults] arrayForKey:UAEnabledFormatsKey] mutableCopy];
	}
	return self;
}

- (void)dealloc
{
	[enabledFormats release];
	[window release];
	[formatsTable release];
	[destinationPopup release];
	[otherDestinationField release];
	[browseButton release];
	[createFolderPopup release];
	[setDatePopup release];
	[setDateTopLevelCheckbox release];
	[revealCheckbox release];
	[trashCheckbox release];
	[encodingPopup release];
	[thresholdSlider release];
	[thresholdValueLabel release];
	[updateCheckbox release];
	[super dealloc];
}

static NSButtonCell *CheckboxCell(void)
{
	NSButtonCell *cell=[[NSButtonCell alloc] init];
	[cell setButtonType:NSSwitchButton];
	[cell setTitle:@""];
	return cell;
}

- (NSView *)buildFormatsTab:(NSRect)rect
{
	NSView *view=[[NSView alloc] initWithFrame:rect];

	formatsTable=[[NSTableView alloc] initWithFrame:NSMakeRect(0,0,rect.size.width-METRICS_SPACE_24-METRICS_SPACE_24,rect.size.height-2*METRICS_SPACE_24-2*METRICS_BUTTON_HEIGHT-METRICS_BUTTON_VERT_INTERSPACE)];

	NSTableColumn *enableCol=[[NSTableColumn alloc] initWithIdentifier:@"enabled"];
	[[enableCol headerCell] setStringValue:@" "];
	[enableCol setWidth:METRICS_RADIO_BUTTON_SIZE+METRICS_SPACE_12];
	[enableCol setDataCell:CheckboxCell()];
	[formatsTable addTableColumn:enableCol];
	[enableCol release];

	NSTableColumn *nameCol=[[NSTableColumn alloc] initWithIdentifier:@"name"];
	[[nameCol headerCell] setStringValue:@"Format"];
	[nameCol setWidth:200];
	[formatsTable addTableColumn:nameCol];
	[nameCol release];

	NSTableColumn *extCol=[[NSTableColumn alloc] initWithIdentifier:@"extensions"];
	[[extCol headerCell] setStringValue:@"Extensions"];
	[extCol setWidth:160];
	[formatsTable addTableColumn:extCol];
	[extCol release];

	[formatsTable setDataSource:self];
	[formatsTable setDelegate:self];

	NSScrollView *scroll=[[NSScrollView alloc] initWithFrame:NSMakeRect(METRICS_SPACE_24,2*METRICS_BUTTON_HEIGHT+2*METRICS_BUTTON_VERT_INTERSPACE+METRICS_SPACE_8,rect.size.width-2*METRICS_SPACE_24,rect.size.height-2*METRICS_SPACE_24-2*METRICS_BUTTON_HEIGHT-2*METRICS_BUTTON_VERT_INTERSPACE-METRICS_SPACE_8)];
	[scroll setHasVerticalScroller:YES];
	[scroll setAutohidesScrollers:YES];
	[scroll setBorderType:NSBezelBorder];
	[scroll setDocumentView:formatsTable];
	[scroll setAutoresizingMask:NSViewWidthSizable|NSViewHeightSizable];
	[view addSubview:scroll];
	[scroll release];

	NSButton *selectAll=[[NSButton alloc] initWithFrame:NSMakeRect(METRICS_SPACE_24,METRICS_SPACE_16,METRICS_BUTTON_MIN_WIDTH,METRICS_BUTTON_HEIGHT)];
	[selectAll setTitle:@"Select All"];
	[selectAll setBezelStyle:NSRoundedBezelStyle];
	[selectAll setButtonType:NSMomentaryPushInButton];
	[selectAll setTarget:self];
	[selectAll setAction:@selector(selectAllFormats:)];
	[selectAll setAutoresizingMask:NSViewMaxYMargin];
	[view addSubview:selectAll];
	[selectAll release];

	NSButton *deselectAll=[[NSButton alloc] initWithFrame:NSMakeRect(METRICS_SPACE_24+METRICS_BUTTON_MIN_WIDTH+METRICS_BUTTON_HORIZ_INTERSPACE,METRICS_SPACE_16,METRICS_BUTTON_MIN_WIDTH,METRICS_BUTTON_HEIGHT)];
	[deselectAll setTitle:@"Deselect All"];
	[deselectAll setBezelStyle:NSRoundedBezelStyle];
	[deselectAll setButtonType:NSMomentaryPushInButton];
	[deselectAll setTarget:self];
	[deselectAll setAction:@selector(deselectAllFormats:)];
	[deselectAll setAutoresizingMask:NSViewMaxYMargin];
	[view addSubview:deselectAll];
	[deselectAll release];

	return view;
}

- (NSView *)buildExtractionTab:(NSRect)rect
{
	NSView *view=[[NSView alloc] initWithFrame:rect];
	CGFloat w=rect.size.width;

	CGFloat destHeight=2*METRICS_BUTTON_HEIGHT+METRICS_BUTTON_VERT_INTERSPACE+2*METRICS_SPACE_16;
	CGFloat destY=rect.size.height-METRICS_SPACE_24-destHeight;
	NSBox *destBox=[[NSBox alloc] initWithFrame:NSMakeRect(METRICS_SPACE_24,destY,w-2*METRICS_SPACE_24,destHeight)];
	[destBox setTitle:@"Extract Archives To"];
	[destBox setTitlePosition:NSAtTop];
	[destBox setBoxType:NSBoxPrimary];
	[destBox setAutoresizingMask:NSViewWidthSizable|NSViewMinYMargin];
	[view addSubview:destBox];

	CGFloat innerY=destBox.frame.size.height-METRICS_SPACE_16-METRICS_BUTTON_HEIGHT;
	destinationPopup=[[NSPopUpButton alloc] initWithFrame:NSMakeRect(METRICS_SPACE_16,innerY,destBox.frame.size.width-2*METRICS_SPACE_16-90-METRICS_BUTTON_HORIZ_INTERSPACE,METRICS_BUTTON_HEIGHT)];
	[destinationPopup addItemWithTitle:@"Same folder as archive"];
	[destinationPopup addItemWithTitle:@"Ask me every time"];
	[destinationPopup addItemWithTitle:@"Other..."];
	[destinationPopup setTarget:self];
	[destinationPopup setAction:@selector(destinationChanged:)];
	[destinationPopup setAutoresizingMask:NSViewWidthSizable|NSViewMinYMargin];
	[destBox addSubview:destinationPopup];

	browseButton=[[NSButton alloc] initWithFrame:NSMakeRect(destBox.frame.size.width-METRICS_SPACE_16-90,innerY,90,METRICS_BUTTON_HEIGHT)];
	[browseButton setTitle:@"Browse..."];
	[browseButton setBezelStyle:NSRoundedBezelStyle];
	[browseButton setButtonType:NSMomentaryPushInButton];
	[browseButton setTarget:self];
	[browseButton setAction:@selector(browseDestination:)];
	[browseButton setAutoresizingMask:NSViewMinXMargin|NSViewMinYMargin];
	[destBox addSubview:browseButton];

	innerY-=METRICS_BUTTON_HEIGHT+METRICS_BUTTON_VERT_INTERSPACE;
	otherDestinationField=[[NSTextField alloc] initWithFrame:NSMakeRect(METRICS_SPACE_16,innerY,destBox.frame.size.width-2*METRICS_SPACE_16,METRICS_BUTTON_HEIGHT)];
	[otherDestinationField setEditable:NO];
	[otherDestinationField setSelectable:YES];
	[otherDestinationField setBezeled:YES];
	[otherDestinationField setAutoresizingMask:NSViewWidthSizable|NSViewMinYMargin];
	[destBox addSubview:otherDestinationField];

	[destBox release];

	CGFloat folderHeight=METRICS_BUTTON_HEIGHT+2*METRICS_SPACE_16;
	CGFloat folderY=destY-METRICS_SPACE_16-folderHeight;
	NSBox *folderBox=[[NSBox alloc] initWithFrame:NSMakeRect(METRICS_SPACE_24,folderY,w-2*METRICS_SPACE_24,folderHeight)];
	[folderBox setTitle:@"Create a New Folder for the Extracted Files"];
	[folderBox setTitlePosition:NSAtTop];
	[folderBox setBoxType:NSBoxPrimary];
	[folderBox setAutoresizingMask:NSViewWidthSizable|NSViewMinYMargin];
	[view addSubview:folderBox];

	createFolderPopup=[[NSPopUpButton alloc] initWithFrame:NSMakeRect(METRICS_SPACE_16,METRICS_SPACE_16,folderBox.frame.size.width-2*METRICS_SPACE_16,METRICS_BUTTON_HEIGHT)];
	[createFolderPopup addItemWithTitle:@"Never create a folder"];
	[createFolderPopup addItemWithTitle:@"Only if more than one item"];
	[createFolderPopup addItemWithTitle:@"Always create a folder"];
	[createFolderPopup setTarget:self];
	[createFolderPopup setAction:@selector(createFolderChanged:)];
	[createFolderPopup setAutoresizingMask:NSViewWidthSizable|NSViewMinYMargin];
	[folderBox addSubview:createFolderPopup];
	[folderBox release];

	CGFloat dateHeight=2*METRICS_BUTTON_HEIGHT+METRICS_SPACE_8+2*METRICS_SPACE_16;
	CGFloat dateY=folderY-METRICS_SPACE_16-dateHeight;
	NSBox *dateBox=[[NSBox alloc] initWithFrame:NSMakeRect(METRICS_SPACE_24,dateY,w-2*METRICS_SPACE_24,dateHeight)];
	[dateBox setTitle:@"Set the Modification Date of the Created Folder to"];
	[dateBox setTitlePosition:NSAtTop];
	[dateBox setBoxType:NSBoxPrimary];
	[dateBox setAutoresizingMask:NSViewWidthSizable|NSViewMinYMargin];
	[view addSubview:dateBox];

	CGFloat dateInnerTop=dateBox.frame.size.height-METRICS_SPACE_16-METRICS_BUTTON_HEIGHT;
	setDatePopup=[[NSPopUpButton alloc] initWithFrame:NSMakeRect(METRICS_SPACE_16,dateInnerTop,dateBox.frame.size.width-2*METRICS_SPACE_16,METRICS_BUTTON_HEIGHT)];
	[setDatePopup addItemWithTitle:@"Current time"];
	[setDatePopup addItemWithTitle:@"Modification date of the archive"];
	[setDatePopup setTarget:self];
	[setDatePopup setAction:@selector(setDateChanged:)];
	[setDatePopup setAutoresizingMask:NSViewWidthSizable|NSViewMinYMargin];
	[dateBox addSubview:setDatePopup];

	setDateTopLevelCheckbox=[[NSButton alloc] initWithFrame:NSMakeRect(METRICS_SPACE_16,METRICS_SPACE_16,dateBox.frame.size.width-2*METRICS_SPACE_16,METRICS_RADIO_BUTTON_LINE_SPACING)];
	[setDateTopLevelCheckbox setButtonType:NSSwitchButton];
	[setDateTopLevelCheckbox setTitle:@"Also set modification date for top-level items"];
	[setDateTopLevelCheckbox setTarget:self];
	[setDateTopLevelCheckbox setAction:@selector(setDateTopLevelChanged:)];
	[setDateTopLevelCheckbox setAutoresizingMask:NSViewWidthSizable|NSViewMinYMargin];
	[dateBox addSubview:setDateTopLevelCheckbox];
	[dateBox release];

	CGFloat afterHeight=2*METRICS_BUTTON_HEIGHT+METRICS_BUTTON_VERT_INTERSPACE+2*METRICS_SPACE_16;
	CGFloat afterY=dateY-METRICS_SPACE_16-afterHeight;
	NSBox *afterBox=[[NSBox alloc] initWithFrame:NSMakeRect(METRICS_SPACE_24,afterY,w-2*METRICS_SPACE_24,afterHeight)];
	[afterBox setTitle:@"After Successfully Extracting an Archive"];
	[afterBox setTitlePosition:NSAtTop];
	[afterBox setBoxType:NSBoxPrimary];
	[afterBox setAutoresizingMask:NSViewWidthSizable|NSViewMaxYMargin];
	[view addSubview:afterBox];

	CGFloat afterTop=afterBox.frame.size.height-METRICS_SPACE_16-METRICS_BUTTON_HEIGHT;
	revealCheckbox=[[NSButton alloc] initWithFrame:NSMakeRect(METRICS_SPACE_16,afterTop,afterBox.frame.size.width-2*METRICS_SPACE_16,METRICS_BUTTON_HEIGHT)];
	[revealCheckbox setButtonType:NSSwitchButton];
	[revealCheckbox setTitle:@"Reveal extracted items in the file manager"];
	[revealCheckbox setTarget:self];
	[revealCheckbox setAction:@selector(revealChanged:)];
	[revealCheckbox setAutoresizingMask:NSViewWidthSizable|NSViewMinYMargin];
	[afterBox addSubview:revealCheckbox];

	trashCheckbox=[[NSButton alloc] initWithFrame:NSMakeRect(METRICS_SPACE_16,afterTop-METRICS_BUTTON_HEIGHT-METRICS_BUTTON_VERT_INTERSPACE,afterBox.frame.size.width-2*METRICS_SPACE_16,METRICS_BUTTON_HEIGHT)];
	[trashCheckbox setButtonType:NSSwitchButton];
	[trashCheckbox setTitle:@"Move the archive to the trash"];
	[trashCheckbox setTarget:self];
	[trashCheckbox setAction:@selector(trashChanged:)];
	[trashCheckbox setAutoresizingMask:NSViewWidthSizable|NSViewMinYMargin];
	[afterBox addSubview:trashCheckbox];
	[afterBox release];

	return view;
}

- (NSView *)buildAdvancedTab:(NSRect)rect
{
	NSView *view=[[NSView alloc] initWithFrame:rect];
	CGFloat w=rect.size.width;

	CGFloat encHeight=2*METRICS_BUTTON_HEIGHT+METRICS_BUTTON_VERT_INTERSPACE+METRICS_SPACE_16+2*METRICS_SPACE_8;
	CGFloat encY=rect.size.height-METRICS_SPACE_24-encHeight;
	NSBox *encodingBox=[[NSBox alloc] initWithFrame:NSMakeRect(METRICS_SPACE_24,encY,w-2*METRICS_SPACE_24,encHeight)];
	[encodingBox setTitle:@"Filename Encoding"];
	[encodingBox setTitlePosition:NSAtTop];
	[encodingBox setBoxType:NSBoxPrimary];
	[encodingBox setAutoresizingMask:NSViewWidthSizable|NSViewMinYMargin];
	[view addSubview:encodingBox];

	CGFloat encTop=encodingBox.frame.size.height-METRICS_SPACE_16-METRICS_BUTTON_HEIGHT;
	NSTextField *encLabel=[[NSTextField alloc] initWithFrame:NSMakeRect(METRICS_SPACE_16,encTop+2,90,METRICS_BUTTON_HEIGHT)];
	[encLabel setStringValue:@"Encoding:"];
	[encLabel setEditable:NO];
	[encLabel setSelectable:NO];
	[encLabel setBordered:NO];
	[encLabel setDrawsBackground:NO];
	[encLabel setAlignment:NSRightTextAlignment];
	[encLabel setAutoresizingMask:NSViewMaxXMargin|NSViewMinYMargin];
	[encodingBox addSubview:encLabel];
	[encLabel release];

	encodingPopup=[[NSPopUpButton alloc] initWithFrame:NSMakeRect(METRICS_SPACE_16+90+METRICS_SPACE_8,encTop,encodingBox.frame.size.width-METRICS_SPACE_16-(METRICS_SPACE_16+90+METRICS_SPACE_8),METRICS_BUTTON_HEIGHT)];
	[encodingPopup addItemWithTitle:@"Detect automatically"];
	[encodingPopup setAutoresizingMask:NSViewWidthSizable|NSViewMinYMargin];
	[encodingBox addSubview:encodingPopup];
	[encodingBox release];

	CGFloat threshHeight=2*METRICS_BUTTON_HEIGHT+METRICS_BUTTON_VERT_INTERSPACE+METRICS_SPACE_16+METRICS_SPACE_8;
	CGFloat threshY=encY-METRICS_SPACE_16-threshHeight;
	NSBox *thresholdBox=[[NSBox alloc] initWithFrame:NSMakeRect(METRICS_SPACE_24,threshY,w-2*METRICS_SPACE_24,threshHeight)];
	[thresholdBox setTitle:@"Encoding Detection Confidence"];
	[thresholdBox setTitlePosition:NSAtTop];
	[thresholdBox setBoxType:NSBoxPrimary];
	[thresholdBox setAutoresizingMask:NSViewWidthSizable|NSViewMinYMargin];
	[view addSubview:thresholdBox];

	CGFloat threshTop=thresholdBox.frame.size.height-METRICS_SPACE_16-METRICS_BUTTON_HEIGHT;
	NSTextField *thresholdLabel=[[NSTextField alloc] initWithFrame:NSMakeRect(METRICS_SPACE_16,threshTop+2,thresholdBox.frame.size.width-2*METRICS_SPACE_16,METRICS_BUTTON_HEIGHT)];
	[thresholdLabel setStringValue:@"If the confidence is below this value, ask me what to do:"];
	[thresholdLabel setEditable:NO];
	[thresholdLabel setSelectable:NO];
	[thresholdLabel setBordered:NO];
	[thresholdLabel setDrawsBackground:NO];
	[thresholdLabel setAutoresizingMask:NSViewWidthSizable|NSViewMinYMargin];
	[thresholdBox addSubview:thresholdLabel];
	[thresholdLabel release];

	CGFloat threshY2=thresholdBox.frame.size.height-2*METRICS_BUTTON_HEIGHT-METRICS_BUTTON_VERT_INTERSPACE-METRICS_SPACE_16-METRICS_SPACE_8;
	thresholdSlider=[[NSSlider alloc] initWithFrame:NSMakeRect(METRICS_SPACE_16,threshY2,thresholdBox.frame.size.width-2*METRICS_SPACE_16-50,METRICS_BUTTON_HEIGHT)];
	[thresholdSlider setMinValue:0];
	[thresholdSlider setMaxValue:100];
	[thresholdSlider setNumberOfTickMarks:11];
	[thresholdSlider setAllowsTickMarkValuesOnly:YES];
	[thresholdSlider setTarget:self];
	[thresholdSlider setAction:@selector(thresholdChanged:)];
	[thresholdSlider setAutoresizingMask:NSViewWidthSizable|NSViewMinYMargin];
	[thresholdBox addSubview:thresholdSlider];

	thresholdValueLabel=[[NSTextField alloc] initWithFrame:NSMakeRect(thresholdBox.frame.size.width-METRICS_SPACE_16-40,threshY2+2,40,METRICS_BUTTON_HEIGHT)];
	[thresholdValueLabel setEditable:NO];
	[thresholdValueLabel setSelectable:NO];
	[thresholdValueLabel setBordered:NO];
	[thresholdValueLabel setDrawsBackground:NO];
	[thresholdValueLabel setAlignment:NSLeftTextAlignment];
	[thresholdValueLabel setAutoresizingMask:NSViewMinXMargin|NSViewMinYMargin];
	[thresholdBox addSubview:thresholdValueLabel];
	[thresholdBox release];

	CGFloat checkY=threshY-METRICS_SPACE_16-METRICS_BUTTON_HEIGHT;
	updateCheckbox=[[NSButton alloc] initWithFrame:NSMakeRect(METRICS_SPACE_24,checkY,w-2*METRICS_SPACE_24,METRICS_BUTTON_HEIGHT)];
	[updateCheckbox setButtonType:NSSwitchButton];
	[updateCheckbox setTitle:@"Check for updates automatically"];
	[updateCheckbox setTarget:self];
	[updateCheckbox setAction:@selector(updateCheckChanged:)];
	[updateCheckbox setEnabled:NO];
	[updateCheckbox setAutoresizingMask:NSViewWidthSizable|NSViewMinYMargin];
	[view addSubview:updateCheckbox];

	return view;
}

- (void)buildWindow
{
	NSRect contentRect=NSMakeRect(0,0,520,420);
	window=[[NSWindow alloc] initWithContentRect:contentRect
		styleMask:(NSTitledWindowMask|NSClosableWindowMask|NSMiniaturizableWindowMask)
		backing:NSBackingStoreBuffered defer:YES];
	[window setTitle:@"The Unarchiver Preferences"];
	[window setMinSize:NSMakeSize(500,350)];
	[window setReleasedWhenClosed:NO];

	NSTabView *tabView=[[NSTabView alloc] initWithFrame:NSMakeRect(0,0,contentRect.size.width,contentRect.size.height)];
	[tabView setAutoresizingMask:NSViewWidthSizable|NSViewHeightSizable];

	NSTabViewItem *formatsItem=[[NSTabViewItem alloc] initWithIdentifier:@"formats"];
	[formatsItem setLabel:@"Archive Formats"];
	[formatsItem setView:[self buildFormatsTab:NSMakeRect(0,0,contentRect.size.width,contentRect.size.height-METRICS_TAB_HEIGHT)]];
	[tabView addTabViewItem:formatsItem];
	[formatsItem release];

	NSTabViewItem *extractionItem=[[NSTabViewItem alloc] initWithIdentifier:@"extraction"];
	[extractionItem setLabel:@"Extraction"];
	[extractionItem setView:[self buildExtractionTab:NSMakeRect(0,0,contentRect.size.width,contentRect.size.height-METRICS_TAB_HEIGHT)]];
	[tabView addTabViewItem:extractionItem];
	[extractionItem release];

	NSTabViewItem *advancedItem=[[NSTabViewItem alloc] initWithIdentifier:@"advanced"];
	[advancedItem setLabel:@"Advanced"];
	[advancedItem setView:[self buildAdvancedTab:NSMakeRect(0,0,contentRect.size.width,contentRect.size.height-METRICS_TAB_HEIGHT)]];
	[tabView addTabViewItem:advancedItem];
	[advancedItem release];

	[window setContentView:tabView];
	[tabView release];

	[self loadDefaults];
}

- (void)loadDefaults
{
	NSUserDefaults *defaults=[NSUserDefaults standardUserDefaults];

	int destination=[defaults integerForKey:UADestinationKey];
	[destinationPopup selectItemAtIndex:destination];
	[otherDestinationField setStringValue:[defaults stringForKey:UAOtherDestinationPathKey]];
	[self destinationChanged:nil];

	int createFolder=[defaults integerForKey:UACreateFolderKey];
	[createFolderPopup selectItemAtIndex:createFolder];

	BOOL setFolderDate=[defaults boolForKey:UASetFolderDateKey];
	[setDatePopup selectItemAtIndex:(setFolderDate?1:0)];
	[setDateTopLevelCheckbox setState:([defaults boolForKey:UASetDateTopLevelKey]?NSOnState:NSOffState)];

	[revealCheckbox setState:([defaults boolForKey:UARevealAfterKey]?NSOnState:NSOffState)];
	[trashCheckbox setState:([defaults boolForKey:UATrashArchiveKey]?NSOnState:NSOffState)];

	NSString *encoding=[defaults stringForKey:UAEncodingNameKey];
	if(encoding && [encoding length]>0)
		[encodingPopup selectItemWithTitle:encoding];
	else
		[encodingPopup selectItemAtIndex:0];

	int threshold=[defaults integerForKey:UAEncodingThresholdKey];
	[thresholdSlider setIntValue:threshold];
	[thresholdValueLabel setStringValue:[NSString stringWithFormat:@"%d%%",threshold]];

	[updateCheckbox setState:([defaults boolForKey:UAUpdateCheckKey]?NSOnState:NSOffState)];
}

- (void)showWindow:(id)sender
{
	if(!window) [self buildWindow];
	[window makeKeyAndOrderFront:nil];
}

#pragma mark Action methods

- (void)destinationChanged:(id)sender
{
	int idx=[destinationPopup indexOfSelectedItem];
	[[NSUserDefaults standardUserDefaults] setInteger:idx forKey:UADestinationKey];
	BOOL showPath=(idx==2);
	[otherDestinationField setHidden:!showPath];
	[browseButton setHidden:!showPath];
	[[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)browseDestination:(id)sender
{
	NSOpenPanel *panel=[NSOpenPanel openPanel];
	[panel setCanChooseFiles:NO];
	[panel setCanChooseDirectories:YES];
	[panel setAllowsMultipleSelection:NO];
	[panel setTitle:@"Choose Destination Folder"];
	if([panel runModalForDirectory:nil file:nil types:nil]==NSOKButton)
	{
		NSString *path=[[panel filenames] objectAtIndex:0];
		[otherDestinationField setStringValue:path];
		[[NSUserDefaults standardUserDefaults] setObject:path forKey:UAOtherDestinationPathKey];
	}
}

- (void)createFolderChanged:(id)sender
{
	int row=[createFolderPopup indexOfSelectedItem];
	[[NSUserDefaults standardUserDefaults] setInteger:row forKey:UACreateFolderKey];
}

- (void)setDateChanged:(id)sender
{
	int row=[setDatePopup indexOfSelectedItem];
	[[NSUserDefaults standardUserDefaults] setBool:(row==1) forKey:UASetFolderDateKey];
}

- (void)setDateTopLevelChanged:(id)sender
{
	[[NSUserDefaults standardUserDefaults] setBool:([setDateTopLevelCheckbox state]==NSOnState) forKey:UASetDateTopLevelKey];
}

- (void)revealChanged:(id)sender
{
	[[NSUserDefaults standardUserDefaults] setBool:([revealCheckbox state]==NSOnState) forKey:UARevealAfterKey];
}

- (void)trashChanged:(id)sender
{
	[[NSUserDefaults standardUserDefaults] setBool:([trashCheckbox state]==NSOnState) forKey:UATrashArchiveKey];
}

- (void)thresholdChanged:(id)sender
{
	int value=[thresholdSlider intValue];
	[thresholdValueLabel setStringValue:[NSString stringWithFormat:@"%d%%",value]];
	[[NSUserDefaults standardUserDefaults] setInteger:value forKey:UAEncodingThresholdKey];
}

- (void)updateCheckChanged:(id)sender
{
	[[NSUserDefaults standardUserDefaults] setBool:([updateCheckbox state]==NSOnState) forKey:UAUpdateCheckKey];
}

#pragma mark Format table data source

- (NSInteger)numberOfRowsInTableView:(NSTableView *)tableView
{
	return UAParserListCount;
}

- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(NSInteger)row
{
	if([[tableColumn identifier] isEqual:@"enabled"])
	{
		return [NSNumber numberWithBool:[enabledFormats containsObject:[NSString stringWithUTF8String:UAParserList[row].name]]];
	}
	else if([[tableColumn identifier] isEqual:@"name"])
	{
		return [NSString stringWithUTF8String:UAParserList[row].name];
	}
	else
	{
		return [NSString stringWithUTF8String:UAParserList[row].extensions];
	}
}

- (void)tableView:(NSTableView *)tableView setObjectValue:(id)object forTableColumn:(NSTableColumn *)tableColumn row:(NSInteger)row
{
	if([[tableColumn identifier] isEqual:@"enabled"])
	{
		NSString *name=[NSString stringWithUTF8String:UAParserList[row].name];
		if([object boolValue])
		{
			if(![enabledFormats containsObject:name])
				[enabledFormats addObject:name];
		}
		else
		{
			[enabledFormats removeObject:name];
		}
		[[NSUserDefaults standardUserDefaults] setObject:enabledFormats forKey:UAEnabledFormatsKey];
	}
}

- (void)selectAllFormats:(id)sender
{
	[enabledFormats removeAllObjects];
	for(int i=0;i<UAParserListCount;i++)
		[enabledFormats addObject:[NSString stringWithUTF8String:UAParserList[i].name]];
	[[NSUserDefaults standardUserDefaults] setObject:enabledFormats forKey:UAEnabledFormatsKey];
	[formatsTable reloadData];
}

- (void)deselectAllFormats:(id)sender
{
	[enabledFormats removeAllObjects];
	[[NSUserDefaults standardUserDefaults] setObject:enabledFormats forKey:UAEnabledFormatsKey];
	[formatsTable reloadData];
}

+ (BOOL)isFormatEnabledForPath:(NSString *)path
{
	NSString *ext=[[path pathExtension] lowercaseString];
	if([ext length]==0) return NO;
	NSArray *enabled=[[NSUserDefaults standardUserDefaults] arrayForKey:UAEnabledFormatsKey];
	for(int i=0;i<UAParserListCount;i++)
	{
		if(![enabled containsObject:[NSString stringWithUTF8String:UAParserList[i].name]])
			continue;
		NSString *extensions=[NSString stringWithUTF8String:UAParserList[i].extensions];
		NSArray *parts=[extensions componentsSeparatedByString:@","];
		if([parts containsObject:ext])
			return YES;
	}
	return NO;
}

@end
