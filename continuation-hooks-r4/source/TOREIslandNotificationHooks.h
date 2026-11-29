#ifndef TORE_ISLAND_NOTIFICATION_HOOKS_H
#define TORE_ISLAND_NOTIFICATION_HOOKS_H
#import "TOREIslandManagerPresentation.h"
#import "TOREIslandSystemBodies.h"
#import "TOREIslandEventFilter.h"
#import "TOREIslandOriginalOrientation.h"
#import <objc/runtime.h>

/* All are strong references. No resolver, lease, policy or initialization
 * implementation is replaced by this entry module. The parent must compile
 * the genuine resolver/policy/core units as well as the recovered manager. */
extern void MSHookMessageEx(Class cls, SEL selector, IMP replacement, IMP *original);
FOUNDATION_EXPORT BOOL TOREIslandInstallNotificationHooks(void);
FOUNDATION_EXPORT NSUInteger TOREIslandNotificationInstalledHookCount(void);
FOUNDATION_EXPORT void TOREIslandNotificationPreferencesDidChange(void);
FOUNDATION_EXPORT void TOREIslandNotificationOrientationDidChange(NSInteger orientation, double duration);

@interface TOREIslandManagerState (TORENotificationRecoveredMethods)
- (void)dismissRequest:(id)request;
- (void)prunePersistentElements;
- (void)invalidateAllTransientElementsWithReason:(id)reason;
- (void)invalidateAllPersistentElementsWithReason:(id)reason;
- (void)invalidateTestResident;
@end
#endif
