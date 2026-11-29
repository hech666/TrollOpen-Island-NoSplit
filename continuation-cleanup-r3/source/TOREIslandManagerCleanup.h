#pragma once
#import "TOREIslandManagerState.h"
#import "TOREIslandPreferences.h"

@protocol TORECleanupElement <TOREIslandOriginalElementSelectors>
- (id)notificationRequest;
- (id)residentKey;
@end
@protocol TORECleanupRequest <NSObject>
- (id)notificationIdentifier;
@end
// Address labels only. These real helper implementations remain mandatory.
FOUNDATION_EXPORT id TORECleanupOriginal_30954(id request);
FOUNDATION_EXPORT id TORECleanupOriginal_30c48(id request);
FOUNDATION_EXPORT id TORECleanupOriginal_31efc(NSString *key);
FOUNDATION_EXPORT BOOL TOREPresentationOriginal_28ec4(id request);
FOUNDATION_EXPORT BOOL TOREPresentationOriginal_29a48(id request);
FOUNDATION_EXPORT id TOREPresentationOriginal_29fa4(id request, id identifier);

// Recovered original cleanup methods, not a replacement System Aperture backend.
@interface TOREIslandManagerState (TORECleanup)
- (void)invalidateAllTransientElementsWithReason:(id)reason; // 0x26f9c
- (void)invalidateElement:(id)element reason:(id)reason; // 0x271e0
- (void)invalidateAllPersistentElementsWithReason:(id)reason; // 0x276ec
- (void)invalidateElementsForClearedNotificationRequests:(id)requests reason:(id)reason; // 0x282f8
@end

// Declaration-only, NOT recovered implementations. Required by the wider hook
// chain; see the r3 unresolved-selector inventory. No empty fallback is supplied.
@interface TOREIslandManagerState (TOREUnrecoveredCleanup)
- (void)prunePersistentElements; // 0x28c4c
- (void)invalidateTestResident; // 0x29ae8
- (void)dismissRequest:(id)request; // 0x2dbc4
@end
