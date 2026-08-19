/*
 * Minimal LaunchServices/UTType shim for GNUstep, where the macOS
 * default-application database does not exist. CSFileTypeList uses these
 * functions to show and change the default handler for archive types; on
 * GNUstep there is none, so every call is a harmless no-op and the
 * preferences table simply stays unclaimed.
 */

#import <Foundation/Foundation.h>

typedef int LSRolesMask;
enum
{
	kLSRolesNone = 0,
	kLSRolesViewer = 1,
	kLSRolesEditor = 2,
	kLSRolesShell = 4,
	kLSRolesAll = 0xffffffff
};

typedef void *CFStringRef;
typedef void *CFURLRef;
typedef void *CFArrayRef;

extern NSString *kUTTagClassFilenameExtension;

id LSCopyDefaultRoleHandlerForContentType(CFStringRef contentType, LSRolesMask role);
int LSSetDefaultRoleHandlerForContentType(CFStringRef contentType, LSRolesMask role, CFStringRef handler);
CFArrayRef LSCopyAllRoleHandlersForContentType(CFStringRef contentType, LSRolesMask role);
CFStringRef UTTypeCopyPreferredTagWithClass(CFStringRef contentType, CFStringRef tagClass);
CFArrayRef LSCopyApplicationURLsForURL(CFURLRef url, LSRolesMask role);