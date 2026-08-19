#import "CSLaunchServicesStub.h"

NSString *kUTTagClassFilenameExtension = @"public.filename-extension";

id LSCopyDefaultRoleHandlerForContentType(CFStringRef contentType, LSRolesMask role)
{
	// No default-app database on GNUstep; return an empty string so that
	// comparisons against the bundle identifier stay safe and the table
	// shows nothing as claimed.
	return @"";
}

int LSSetDefaultRoleHandlerForContentType(CFStringRef contentType, LSRolesMask role, CFStringRef handler)
{
	return 0;
}

CFArrayRef LSCopyAllRoleHandlersForContentType(CFStringRef contentType, LSRolesMask role)
{
	return (CFArrayRef)[NSArray array];
}

CFStringRef UTTypeCopyPreferredTagWithClass(CFStringRef contentType, CFStringRef tagClass)
{
	return (CFStringRef)@"dat";
}

CFArrayRef LSCopyApplicationURLsForURL(CFURLRef url, LSRolesMask role)
{
	return (CFArrayRef)[NSArray array];
}