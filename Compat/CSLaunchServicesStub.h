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

/* Where GNUstep's CoreFoundation (libs-corebase) is installed, Foundation
   already brings in the real types; declare stand-ins only where it isn't. */
#ifndef __COREFOUNDATION_CFBASE_H__
typedef void *CFStringRef;
#endif
#ifndef __COREFOUNDATION_CFURL_H__
typedef void *CFURLRef;
#endif
#ifndef __COREFOUNDATION_CFARRAY_H__
typedef void *CFArrayRef;
#endif

extern NSString *kUTTagClassFilenameExtension;

id LSCopyDefaultRoleHandlerForContentType(CFStringRef contentType, LSRolesMask role);
int LSSetDefaultRoleHandlerForContentType(CFStringRef contentType, LSRolesMask role, CFStringRef handler);
CFArrayRef LSCopyAllRoleHandlersForContentType(CFStringRef contentType, LSRolesMask role);
CFStringRef UTTypeCopyPreferredTagWithClass(CFStringRef contentType, CFStringRef tagClass);
CFArrayRef LSCopyApplicationURLsForURL(CFURLRef url, LSRolesMask role);