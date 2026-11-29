#import "TOREIslandSystemBodies.h"
#import "TOREIslandPreferences.h"
#import "TOREIslandBannerState.h"
#import <objc/message.h>

static id ObjectMessage(id receiver, NSString *name) {
    return ((id(*)(id,SEL))objc_msgSend)(receiver,NSSelectorFromString(name));
}
static NSString *RequestIdentifier(id request, NSString *fallback) {
    NSString *identifier = TOREIslandNonemptyString(ObjectMessage(request,@"notificationIdentifier"));
    return identifier.length ? identifier : fallback;
}

// 0x2e894 body AFTER the un-recovered opaque class/selector envelope is accepted.
// All normal paths call original exactly once. Manager can complete synchronously
// before original returns, or later; failed presentation restores prior hidden state.
// Missing capability -> native fallback is an adapter fail-closed rule, NOT a claim
// that the original optional-callback ABI exists in the binary.
void TOREIslandBannerAddBody(id request, UIViewController *controller,
 id<TOREIslandManagerDependency> manager, BOOL blocked, BOOL resident,
 TOREIslandCapabilityDependency capability, void (^original)(void)) {
    NSCParameterAssert(original);
    if (blocked || !TOREIslandNotificationEnabled() || !capability ||
        !capability(resident ? @"resident.banner" : @"notification.banner",
                    RequestIdentifier(request,@"banner"))) {
        original();
        return;
    }
    UIView *view = controller.view;
    BOOL wasHidden = view.hidden;
    view.hidden = YES;
    __block TOREIslandBannerState state = { false, false, false };
    [manager showRequest:request notificationViewController:controller completion:^(BOOL success) {
        if (TOREIslandBannerCompletion(&state,success)) view.hidden = wasHidden;
    }];
    original();
    if (TOREIslandBannerOriginalDidReturn(&state)) view.hidden = wasHidden;
}

// 0x2ee70, accepted envelope only. Deliberately no master-enabled check here.
void TOREIslandBannerDismissBody(id request, BOOL resident,
 id<TOREIslandManagerDependency> manager, TOREIslandCapabilityDependency capability,
 void (^original)(void)) {
    NSCParameterAssert(original);
    if (capability && capability(resident ? @"resident.dismiss" : @"notification.dismiss",
                                  RequestIdentifier(request,@"dismiss")))
        [manager dismissRequest:request];
    original();
}

// 0x329cc. Return YES means caller consumes collapse/tap/resize instead of original.
// Actual capability validation remains external, never hard-coded successful.
BOOL TOREIslandConsumeResidentCollapse(NSString *event, id element,
 TOREIslandCapabilityDependency capability) {
    if (!element || !capability) return NO;
    NSString *key = ObjectMessage(element,@"residentKey") ?: @"resident";
    if (!capability(@"interaction.notification",key)) return NO;
    BOOL fresh = ((BOOL(*)(id,SEL))objc_msgSend)(element,
                                NSSelectorFromString(@"isFreshManualResidentExpansion"));
    if (fresh && ([event isEqualToString:@"_handleContainerTapAction"] ||
                  [event isEqualToString:@"_collapseExpandedElementIfPossible"] ||
                  [event isEqualToString:@"_handleContainerResizeAction"])) return YES;
    return ((BOOL(*)(id,SEL,BOOL))objc_msgSend)(element,
                   NSSelectorFromString(@"collapseManualResidentLayoutAnimated:"),YES);
}

// 0x325a8. Caller dispatches this body to the main queue (0x2e260 global block).
// Diagnostic logging is omitted. This does not install notification observers.
void TOREIslandPreferencesChangedBody(id<TOREIslandManagerDependency> manager,
 id orientationService, BOOL (^blockedRequest)(id), void (^refreshCoreState)(void)) {
    [manager prunePersistentElements];
    if (TOREIslandNotificationEnabled()) {
        if (TOREIslandDisabledInLandscape(NO,orientationService) &&
                         [manager activeElementsByIdentifier].count)
            [manager invalidateAllTransientElementsWithReason:
                          @"ordinary notification island disabled in SpringBoard landscape"];
        if (TOREIslandDisabledInLandscape(YES,orientationService) &&
                         [manager persistentElementsByIdentifier].count)
            [manager invalidateAllPersistentElementsWithReason:
                          @"persistent notification island disabled in SpringBoard landscape"];
        id current = [manager currentElement];
        if (current && blockedRequest && blockedRequest(ObjectMessage(current,@"notificationRequest")))
            [manager invalidateCurrentWithReason:@"notification filter changed"];
    } else {
        [manager invalidateAllPersistentElementsWithReason:@"MiniIsland disabled"];
        [manager invalidateAllTransientElementsWithReason:@"MiniIsland disabled"];
    }
    if (refreshCoreState) refreshCoreState();
}
