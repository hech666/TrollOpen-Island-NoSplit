// Dependency-injected semantic bodies. NOT a complete hook or injection entry.
#import <UIKit/UIKit.h>
@protocol TOREIslandManagerDependency <NSObject>
- (void)showRequest:(id)request notificationViewController:(id)controller completion:(void (^)(BOOL))completion;
- (void)dismissRequest:(id)request;
- (id)manualExpandedResidentElement;
- (void)prunePersistentElements;
- (NSDictionary *)activeElementsByIdentifier;
- (NSDictionary *)persistentElementsByIdentifier;
- (id)currentElement;
- (void)invalidateCurrentWithReason:(NSString *)reason;
- (void)invalidateAllTransientElementsWithReason:(NSString *)reason;
- (void)invalidateAllPersistentElementsWithReason:(NSString *)reason;
@end
// Must preserve real original capability/lease validation. No implementation supplied.
typedef BOOL (^TOREIslandCapabilityDependency)(NSString *operation, NSString *identifier);
// Caller must have passed the original opaque class/selector envelope checks.
FOUNDATION_EXPORT void TOREIslandBannerAddBody(id request, UIViewController *controller,
 id<TOREIslandManagerDependency> manager, BOOL blocked, BOOL resident,
 TOREIslandCapabilityDependency capability, void (^original)(void));
FOUNDATION_EXPORT void TOREIslandBannerDismissBody(id request, BOOL resident,
 id<TOREIslandManagerDependency> manager, TOREIslandCapabilityDependency capability,
 void (^original)(void));
// Original 0x32... collapse policy, after original manager lookup.
FOUNDATION_EXPORT BOOL TOREIslandConsumeResidentCollapse(NSString *event, id expandedElement,
 TOREIslandCapabilityDependency capability);
// Original preferences-changed main-queue body. All callback dependencies are explicit.
FOUNDATION_EXPORT void TOREIslandPreferencesChangedBody(id<TOREIslandManagerDependency> manager,
 id orientationService, BOOL (^blockedRequest)(id), void (^refreshCoreState)(void));
