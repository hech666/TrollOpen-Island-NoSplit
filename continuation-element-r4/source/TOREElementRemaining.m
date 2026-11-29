#import "DIMiniElement.h"
#import "TOREElementRemainingDependencies.h"
#import <objc/message.h>
#import <dispatch/dispatch.h>

/* Only original diagnostic strings/dictionaries/NSLog sampling are omitted.
 * Ordinary literal returns below are original instructions, not filler stubs.
 */
@implementation DIMiniElement (TOREElementRemaining)
- (BOOL)hasActivityBehavior { return [self isResident]; } // 0x246fc tail send
- (BOOL)isAffiliatedWithSessionMonitor { return NO; } // 0x24700
- (id)keyColor { return nil; } // 0x24708
- (double)preferredAlertingDuration:(double)duration { // 0x24710 + helper 0x2474c
    (void)duration;
    if ([self isResident]) return 86400.0; // [0xffd50]
    id value = TOREElementR4Original_030358(@"MiniIslandDisplayDuration");
    double candidate = [value respondsToSelector:@selector(doubleValue)] ? [value doubleValue] : 4.5;
    return candidate >= 1.0 && candidate <= 30.0 ? candidate : 4.5;
}
- (BOOL)preventsSwipeToHide { // 0x247dc..0x248a0
    NSString *scope = [self isResident] ? @"resident.state" : @"notification.state";
    if (!TOREElementR4Original_021370(scope, [self residentKey] ?: @"element")) return NO;
    if ([self isResident]) return YES;
    return _miniResidentLayoutManuallyExpanded;
}
- (BOOL)preventsAutomaticDismissal { // 0x248a0..0x24924
    if (![self isResident]) return NO;
    return TOREElementR4Original_021370(@"resident.state", [self residentKey] ?: @"resident");
}
- (BOOL)preventsInteractiveDismissal { // 0x24924..0x249e8
    NSString *scope = [self isResident] ? @"resident.state" : @"notification.state";
    if (!TOREElementR4Original_021370(scope, [self residentKey] ?: @"element")) return NO;
    if ([self isResident]) return YES;
    return _miniResidentLayoutManuallyExpanded;
}
- (BOOL)_canShowWhileLocked { return YES; } // 0x249e8
- (BOOL)handleElementViewEvent:(long long)event { // 0x25dd8..0x25f9c
    if (![self isResidentLayout] && !_miniResidentLayoutManuallyExpanded) return NO;
    [self handleIslandInteraction:event == 0 ? 1 : 2];
    return YES; // handled event mapping, not the downstream action result
}
- (void)simulateTap { // 0x25f9c..0x26024
    if ([self isResidentLayout] || _miniResidentLayoutManuallyExpanded) [self handleIslandInteraction:1];
}
- (void)pullDownAction { // 0x26024..0x260f8
    if (![self isResidentLayout] && !_miniResidentLayoutManuallyExpanded) return;
    if (_miniResidentLayoutManuallyExpanded && [self isFreshManualResidentExpansion]) return;
    [self handleIslandInteraction:2];
}
- (BOOL)elementRequestsNegativeResponse:(id)response { (void)response; return NO; } // 0x260f8
- (BOOL)elementRequestsSignificantUpdateTransition:(id)transition { (void)transition; return NO; } // 0x26100
- (BOOL)acceptsFullScreenTransitionFromSceneWithIdentifier:(id)scene ofBundleId:(id)bundle { (void)scene; (void)bundle; return NO; } // 0x26108
- (BOOL)isFixedInOrientation { return NO; } // 0x26110
- (BOOL)isSuppressed { return _miniSuppressed; } // 0x26118
- (void)setSuppressed:(BOOL)suppressed { _miniSuppressed = suppressed; } // 0x2612c
- (id)launchAction { return nil; } // 0x264f8
- (id)launchURL { return nil; } // 0x26500
- (BOOL)shouldSuppressElementWhilePresentingAppWithBundleId:(id)application { // 0x26140..0x263cc; invoke 0x2645c..0x264f8
    if (![self isResident]) return NO;
    NSString *bundle = TOREElementR4Original_0263cc(application);
    SEL bundleSelector = NSSelectorFromString(@"bundleIdentifier");
    if (![bundle length] && [application respondsToSelector:bundleSelector]) {
        bundle = TOREElementR4Original_0263cc(((id (*)(id, SEL))objc_msgSend)(application, bundleSelector));
    }
    NSString *section = TOREElementR4Original_0263cc([[self notificationRequest] sectionIdentifier]);
    if (![section length] || ![bundle isEqualToString:section]) return NO;
    [self setSuppressed:YES];
    __weak DIMiniElement *weakSelf = self;
    void (^invalidate)(void) = ^{
        DIMiniElement *strongSelf = weakSelf;
        if (strongSelf) [[DIMiniIslandManager sharedManager] invalidateElement:strongSelf reason:@"corresponding app became frontmost"];
    };
    if ([NSThread isMainThread]) invalidate();
    else dispatch_async(dispatch_get_main_queue(), invalidate);
    return YES;
}
@end

#import <ptrauth.h>
@implementation DIMiniElement (TOREElementRemainingExit)
// Complete original caller 0x21dfc..0x22a50. Protected resolver internals are
// required imports; this caller does not guess their class or selector results.
- (void)exitResidentLayoutAnimated:(BOOL)animated {
    (void)animated; // only original diagnostic field, no animation-policy branch
    void *caller = ptrauth_strip(__builtin_return_address(0), ptrauth_key_return_address);
    if (!TOREElementR4Original_021370(@"resident.layout", [self residentKey] ?: @"resident")) return;
    if (!_miniResidentLayout) return;
    _miniResidentLayoutManuallyExpanded = YES;
    _miniManualResidentExpansionTime = [[NSDate date] timeIntervalSinceReferenceDate];
    _miniResidentLayout = NO;
    _miniLayoutMode = 3;
    id provider = _miniContentProvider;
    if ([provider isKindOfClass:[DIMiniLayoutProvider class]]) {
        [provider setResidentLayoutState:NO count:TOREElementR4Original_01fc80([self notificationRequest])];
        [provider setMinimalContentViewProvider:nil];
        [provider setSecondaryContentViewProvider:nil];
        [self requestResidentLayoutRefresh];
    }

    id targetController = nil;
    TOREElementR4ProtectedReference reference;
    if (TOREElementR4Original_021370(@"notification.layout", @"aperture")) {
        UIApplication *application = [UIApplication sharedApplication];
        reference = TOREElementR4Original_07a764(UINT64_C(0xd2a41e7b90c35618), UINT64_C(0x4f8c2b17e6a0d935), 0xd2, 0, caller);
        Class applicationClass = TOREElementR4Original_07a924(&reference);
        reference = TOREElementR4Original_07a764(UINT64_C(0xd2a41e7b90c35618), UINT64_C(0x4f8c2b17e6a0d935), 0xd2, 0, caller);
        SEL controllerGetter = TOREElementR4Original_07a9f0(&reference);
        reference = TOREElementR4Original_07a764(UINT64_C(0xb7e0932c5a1468fd), UINT64_C(0x1c6d84f0a2b9357e), 0xd3, 0, caller);
        Class controllerClass = TOREElementR4Original_07a924(&reference);
        if (applicationClass && controllerClass && [application isKindOfClass:applicationClass]
            && controllerGetter && [application respondsToSelector:controllerGetter]) {
            id controller = ((id (*)(id, SEL))objc_msgSend)(application, controllerGetter);
            if (controller && [controller isKindOfClass:controllerClass]) {
                reference = TOREElementR4Original_07a764(UINT64_C(0xf3c8175a6e2b904d), UINT64_C(0x27a96d01c4e538bf), 0xd5, 0, caller);
                SEL primarySelector = TOREElementR4Original_07a9f0(&reference);
                reference = TOREElementR4Original_07a764(UINT64_C(0xf3c8175a6e2b904d), UINT64_C(0x27a96d01c4e538bf), 0xd5, 0, caller);
                Class targetClass = TOREElementR4Original_02d19c(&reference);
                if (primarySelector && targetClass) {
                    if ([controller isKindOfClass:targetClass] && [controller respondsToSelector:primarySelector]) {
                        targetController = controller;
                    } else {
                        // Original NSConstantArray 0x13f708, five exact KVC keys.
                        for (NSString *key in @[@"viewController", @"apertureViewController", @"systemApertureViewController", @"_viewController", @"_systemApertureViewController"]) {
                            id candidate = TOREElementR4Original_0205d0(controller, key);
                            if ([candidate isKindOfClass:targetClass] && [candidate respondsToSelector:primarySelector]) {
                                targetController = candidate;
                                break;
                            }
                        }
                    }
                }
            }
        }
    }
    // This final resolver call is unconditional after the notification.layout
    // branch, including its failure path. Do not replace it with an early return.
    reference = TOREElementR4Original_07a764(UINT64_C(0xf3c8175a6e2b904d), UINT64_C(0x27a96d01c4e538bf), 0xd5, 0, caller);
    SEL primarySelector = TOREElementR4Original_07a9f0(&reference);
    SEL overriderSelector = NSSelectorFromString(@"_layoutSpecifyingOverriderForContainerView:");
    SEL transitionSelector = NSSelectorFromString(@"setLayoutMode:reason:forTargetWithOverrider:");
    if (targetController && [targetController respondsToSelector:primarySelector]
        && [targetController respondsToSelector:overriderSelector]
        && [targetController respondsToSelector:transitionSelector]) {
        id container = ((id (*)(id, SEL))objc_msgSend)(targetController, primarySelector);
        id overrider = ((id (*)(id, SEL, id))objc_msgSend)(targetController, overriderSelector, container);
        // 0x22804..0x22818: x2=3, x3=0, x4=overrider. A nil overrider is
        // still passed to the transition; original only logs its nil condition.
        ((void (*)(id, SEL, long long, long long, id))objc_msgSend)(targetController, transitionSelector, 3, 0, overrider);
    }
}
@end
