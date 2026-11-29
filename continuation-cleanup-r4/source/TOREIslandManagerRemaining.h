#pragma once
#import "TOREIslandManagerState.h"
#import "TOREIslandPreferences.h"

// Declaration-only capabilities of original objects, not replacement classes.
@protocol TORERemainingElement <NSObject>
- (id)notificationRequest;
- (id)residentGroupIdentifier;
- (id)residentKey;
@end
@protocol TORERemainingRequest <NSObject>
- (id)notificationIdentifier;
@end

// Mandatory original lower helpers; address labels are not original export names.
FOUNDATION_EXPORT id TORECleanupOriginal_3153c(void); // normalized blocked event selection
FOUNDATION_EXPORT id TORECleanupOriginal_31c68(void); // original event table singleton
FOUNDATION_EXPORT id TOREPresentationOriginal_205d0(id object, id key);
FOUNDATION_EXPORT id TORECleanupOriginal_30954(id request);
FOUNDATION_EXPORT id TORECleanupOriginal_31efc(NSString *key);
FOUNDATION_EXPORT BOOL TOREPresentationOriginal_28ec4(id request);
// Already restored by r3: declarations only, never redefined in this unit.
FOUNDATION_EXPORT BOOL TOREPresentationOriginal_29a48(id request);
FOUNDATION_EXPORT id TOREPresentationOriginal_29fa4(id request, id identifier);

@interface TOREIslandManagerState (TORERemainingDependencies)
- (void)invalidateElement:(id)element reason:(id)reason;
@end
@interface TOREIslandManagerState (TORERemaining)
- (void)prunePersistentElements; // 0x28c4c
- (void)invalidateTestResident; // 0x29ae8
- (void)dismissRequest:(id)request; // 0x2dbc4
@end
