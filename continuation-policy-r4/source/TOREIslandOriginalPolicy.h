#ifndef TORE_ISLAND_ORIGINAL_POLICY_H
#define TORE_ISLAND_ORIGINAL_POLICY_H
#import <Foundation/Foundation.h>
#import "../../continuation-core-r4/source/TOREIslandOriginalCoreFlow.h"

/* Standalone configuration policy. No resolver state is consulted. A disabled
 * snapshot is valid data, not a failure to obtain permission. +16 stays reserved.
 * Per-app resident selection, blocked events/apps, landscape and action=none
 * remain enforced at their existing request/layout/interaction call sites. */
FOUNDATION_EXPORT BOOL TOREIslandReadCapabilities(TOREIslandOriginalCapabilityRecord *record);
FOUNDATION_EXPORT BOOL TOREIslandCapabilitiesAreCurrent(const TOREIslandOriginalCapabilityRecord *record);
FOUNDATION_EXPORT BOOL TOREIslandAllowsEvent(NSString *event, id context);

/* Address-labelled compatibility entry points now read/check local preferences
 * and classify events. They do not implement the original licensing semantics. */
FOUNDATION_EXPORT uint32_t TORECoreOriginal_7c928(NSString *bundle, TOREIslandOriginalCapabilityRecord *record);
FOUNDATION_EXPORT uint32_t TORECoreOriginal_7cd4c(NSString *bundle, TOREIslandOriginalCapabilityRecord *record);
FOUNDATION_EXPORT uint32_t TORECoreOriginal_7cfe8(NSString *event, id context);
#endif
