#import "TOREIslandNotificationHooks.h"
#import "TOREIslandBannerState.h"
#import <ptrauth.h>
#import <string.h>

/* The opaque integer slots deliberately preserve the full incoming x4 bits.
 * The binary does not reveal whether incrementingTier is BOOL or NSUInteger;
 * it saves/restores x4 verbatim. Never infer its type from the selector name.
 * Dismiss reason and userInfo ARE objects (retained at 0x2eeb8/0x2eec4).
 * Tap, resize, collapse, suppress and openURL return the original BOOL. */
typedef void (*TOREAddIMP)(id, SEL, id, id, uintptr_t);
typedef void (*TOREDismissIMP)(id, SEL, id, id, uintptr_t, id);
typedef BOOL (*TORESuppressIMP)(id, SEL, id, uintptr_t);
typedef BOOL (*TORECollapseIMP)(id, SEL);
typedef BOOL (*TOREActionIMP)(id, SEL, id);
typedef BOOL (*TOREURLIMP)(id, SEL, id, NSURL *);
static TOREAddIMP TOREOrigAdd;
static TOREDismissIMP TOREOrigDismiss;
static TORESuppressIMP TOREOrigSuppress;
static TORECollapseIMP TOREOrigCollapse;
static TOREActionIMP TOREOrigTap, TOREOrigResize;
static TOREURLIMP TOREOrigURL;
static uint32_t TOREInstalledMask;

static TOREPresentationProtectedReference TOREBannerReference(void *caller) {
    return TOREPresentationOriginal_7a764(UINT64_C(0x72e5b1c904af386d),
        UINT64_C(0xa8d260f31c7b549e), 0xdb, 0, caller);
}
static TOREPresentationProtectedReference TOREPresentableReference(void *caller) {
    return TOREPresentationOriginal_7a764(UINT64_C(0x4c8f2a61d9b307e5),
        UINT64_C(0xf1a56e803c2d947b), 0xdc, 0, caller);
}

// 0x2e894. Class and selector references MUST be rebuilt for each lookup.
static void TOREHookAdd(id self, SEL cmd, id presentable, id delegate, uintptr_t tierBits) {
    static uint32_t traceCount;
    BOOL trace=__atomic_fetch_add(&traceCount,1,__ATOMIC_RELAXED)<12;
    if (trace) NSLog(@"[NotificationIsland] banner enter: owner=%@ presentable=%@",
        NSStringFromClass([self class]),NSStringFromClass([presentable class]));
    void *caller = ptrauth_strip(__builtin_return_address(0), ptrauth_key_return_address);
    TOREPresentationProtectedReference ref = TOREBannerReference(caller);
    Class owner = self ? TOREPresentationOriginal_7a924(&ref) : Nil;
    if (!owner || ![self isKindOfClass:owner]) {
        if (trace) NSLog(@"[NotificationIsland] banner bypass: owner guard");
        TOREOrigAdd(self, cmd, presentable, delegate, tierBits); return;
    }
    ref = TOREBannerReference(caller);
    SEL expected = TOREPresentationOriginal_7a9f0(&ref);
    if (!expected || !cmd || expected != cmd) {
        if (trace) NSLog(@"[NotificationIsland] banner bypass: selector guard");
        TOREOrigAdd(self, cmd, presentable, delegate, tierBits); return;
    }
    ref = TOREPresentableReference(caller);
    Class presentableClass = TOREPresentationOriginal_7a924(&ref);
    if (!presentableClass || ![presentable isKindOfClass:presentableClass]) {
        if (trace) NSLog(@"[NotificationIsland] banner bypass: presentable guard expected=%@",NSStringFromClass(presentableClass));
        TOREOrigAdd(self, cmd, presentable, delegate, tierBits); return;
    }
    UIViewController *controller = [presentable valueForKey:@"notificationViewController"];
    id request = [controller valueForKey:@"notificationRequest"];
    if (TOREPresentationOriginal_28ec4(request)) {
        if (trace) NSLog(@"[NotificationIsland] banner bypass: request filtered");
        TOREOrigAdd(self, cmd, presentable, delegate, tierBits); return;
    }
    BOOL resident = TOREPresentationOriginal_29a48(request);
    // Do not acquire sharedManager before the original enabled/lease gates.
    if (!TOREIslandNotificationEnabled()) {
        if (trace) NSLog(@"[NotificationIsland] banner bypass: switch OFF");
        TOREOrigAdd(self, cmd, presentable, delegate, tierBits); return;
    }
    NSString *identifier = TOREIslandNonemptyString(
        [(id<TOREIslandPresentationRequest>)request notificationIdentifier]);
    if (!TOREPresentationOriginal_21370(resident ? @"resident.banner" : @"notification.banner",
                                       identifier.length ? identifier : @"banner")) {
        if (trace) NSLog(@"[NotificationIsland] banner bypass: local event policy");
        TOREOrigAdd(self, cmd, presentable, delegate, tierBits); return;
    }
    if (trace) NSLog(@"[NotificationIsland] banner dispatch: hasController=%d hasRequest=%d resident=%d",controller!=nil,request!=nil,resident);
    UIView *view = controller.view;
    BOOL wasHidden = view.hidden;
    view.hidden = YES;
    __block TOREIslandBannerState state = {false, false, false};
    [[TOREIslandManagerState sharedManager] showRequest:request
        notificationViewController:controller completion:^(BOOL success) {
        if (trace) NSLog(@"[NotificationIsland] banner completion success=%d",success);
        if (TOREIslandBannerCompletion(&state, success)) view.hidden = wasHidden;
    }];
    TOREOrigAdd(self, cmd, presentable, delegate, tierBits);
    if (TOREIslandBannerOriginalDidReturn(&state)) view.hidden = wasHidden;
}

// 0x2ee70. Deliberate asymmetry: selector is resolved from token DC, NOT DB.
static void TOREHookDismiss(id self, SEL cmd, id presentable, id reason,
                            uintptr_t animatedBits, id userInfo) {
    void *caller = ptrauth_strip(__builtin_return_address(0), ptrauth_key_return_address);
    TOREPresentationProtectedReference ref = TOREBannerReference(caller);
    Class owner = self ? TOREPresentationOriginal_7a924(&ref) : Nil;
    if (owner && [self isKindOfClass:owner]) {
        ref = TOREPresentableReference(caller);
        SEL expected = TOREPresentationOriginal_7a9f0(&ref);
        if (expected && cmd && expected == cmd) {
            ref = TOREPresentableReference(caller);
            Class presentableClass = TOREPresentationOriginal_7a924(&ref);
            if (presentableClass && [presentable isKindOfClass:presentableClass]) {
                id controller = [presentable valueForKey:@"notificationViewController"];
                id request = [controller valueForKey:@"notificationRequest"];
                BOOL resident = TOREPresentationOriginal_29a48(request);
                NSString *identifier = TOREIslandNonemptyString(
                    [(id<TOREIslandPresentationRequest>)request notificationIdentifier]);
                if (TOREPresentationOriginal_21370(resident ? @"resident.dismiss" : @"notification.dismiss",
                                                   identifier ?: @"dismiss"))
                    [[TOREIslandManagerState sharedManager] dismissRequest:request];
            }
        }
    }
    // Exactly once on EVERY normal path, after manager dismissal; no enabled gate.
    TOREOrigDismiss(self, cmd, presentable, reason, animatedBits, userInfo);
}

// 0x2f238: original FIRST and exactly once; no master-enabled gate.
static BOOL TOREHookSuppress(id self, SEL cmd, id element, uintptr_t chromeBits) {
    BOOL original = TOREOrigSuppress(self, cmd, element, chromeBits);
    return TOREIslandShouldSuppressNativeElement(element, original, NULL);
}

static BOOL TOREConsume(NSString *event) { // 0x329cc
    id element = [[TOREIslandManagerState sharedManager] manualExpandedResidentElement];
    return TOREIslandConsumeResidentCollapse(event, element,
        ^BOOL(NSString *operation, NSString *identifier) {
            return TOREPresentationOriginal_21370(operation, identifier);
        });
}
@protocol TOREIslandCollapseElement <TOREIslandOriginalElementSelectors>
- (BOOL)isResident;
- (BOOL)isResidentLayout;
- (long long)layoutMode;
- (NSString *)residentKey;
- (UIView *)leadingView;
@end

// A manager entry alone does not prove this controller is closing our card.
// Bind cleanup to the visible NI content in this aperture's primary container.
static id<TOREIslandCollapseElement> TORETransientCardInPrimaryContainer(id controller) {
    if (![NSThread isMainThread]) return nil;
    SEL primary = NSSelectorFromString(@"_primaryContainerView");
    if (![controller respondsToSelector:primary]) return nil;
    id container = ((id (*)(id, SEL))objc_msgSend)(controller, primary);
    if (![container isKindOfClass:UIView.class]) return nil;
    TOREIslandManagerState *manager = [TOREIslandManagerState sharedManager];
    id<TOREIslandCollapseElement> element = (id)manager.currentElement;
    Class islandClass = (__bridge Class)(void *)&TOREOriginalNIIslandElementSymbol;
    if (![element isKindOfClass:islandClass] || [element isResident] ||
        [element isResidentLayout] || [element diagnosticResidentLayoutManuallyExpanded] ||
        [element layoutMode] != 3) return nil;
    NSString *group = [element residentGroupIdentifier];
    if (!group.length || manager.activeElementsByIdentifier[group] != element ||
        manager.persistentElementsByIdentifier[group]) return nil;
    UIView *view = [element leadingView];
    if (![view isKindOfClass:UIView.class] || ![view isDescendantOfView:container]) return nil;
    while (view) {
        if (view.hidden || view.alpha <= 0.0) return nil;
        if (view == container) return element;
        view = view.superview;
    }
    return nil;
}

static BOOL TOREHookCollapse(id self, SEL cmd) { // 0x2f9a8
    if (TOREConsume(@"_collapseExpandedElementIfPossible")) return YES;
    TOREIslandManagerState *manager = [TOREIslandManagerState sharedManager];
    id<TOREIslandCollapseElement> element = TORETransientCardInPrimaryContainer(self);
    NSString *group = [element residentGroupIdentifier];
    id assertion = group.length ? manager.activeAssertionsByIdentifier[group] : nil;
    BOOL collapsed = TOREOrigCollapse(self, cmd);
    // Native collapse only changes aperture presentation. It does not release
    // our registration assertion; otherwise the same message survives until
    // the transient timer. Preserve the native BOOL and never close a newer card.
    if (collapsed && element && assertion &&
        manager.activeElementsByIdentifier[group] == element &&
        manager.activeAssertionsByIdentifier[group] == assertion &&
        TOREPresentationOriginal_21370(@"interaction.notification",
                                      [element residentKey] ?: @"element")) {
        [manager invalidateElement:element reason:@"ordinary notification card closed"];
    }
    return collapsed;
}
static BOOL TOREHookTap(id self, SEL cmd, id action) { // 0x2fa0c
    if (TOREConsume(@"_handleContainerTapAction")) return YES;
    return TOREOrigTap(self, cmd, action);
}
static BOOL TOREHookResize(id self, SEL cmd, id action) { // 0x2fa98
    if (TOREConsume(@"_handleContainerResizeAction")) return YES;
    return TOREOrigResize(self, cmd, action);
}
static BOOL TOREHookURL(id self, SEL cmd, id application, NSURL *url) { // 0x2fb24
    if (![[url.scheme lowercaseString] isEqualToString:@"notificationisland"])
        return TOREOrigURL(self, cmd, application, url);
    NSString *title = nil, *message = nil;
    for (NSURLQueryItem *item in [NSURLComponents componentsWithURL:url
                                     resolvingAgainstBaseURL:NO].queryItems) {
        if ([item.name isEqualToString:@"title"]) title = item.value;
        else if ([item.name isEqualToString:@"message"]) message = item.value;
    }
    // Last duplicate query item wins; an empty last value uses the fallback.
    [[TOREIslandManagerState sharedManager] showTitle:title.length ? title : @"通知"
        message:message.length ? message : @"来自通知上岛"];
    return YES;
}

void TOREIslandNotificationPreferencesDidChange(void) { // global block 0x325a8
    TOREIslandPreferencesChangedBody((id<TOREIslandManagerDependency>)[TOREIslandManagerState sharedManager],
        [NIOrientationService sharedInstance], ^BOOL(id request) {
            return TOREPresentationOriginal_28ec4(request);
        }, ^{ TOREPresentationOriginal_21534(nil); });
}

void TOREIslandNotificationOrientationDidChange(NSInteger orientation, double duration) {
    (void)duration; // block 0x323f4 ignores d0, but MUST receive it with its real ABI
    TOREIslandRememberOrientation(orientation);
    dispatch_block_t update = ^{ // 0x32468
        NSUInteger current = (NSUInteger)TOREIslandOrientation([NIOrientationService sharedInstance]);
        if (current - (NSUInteger)3 > (NSUInteger)1) return;
        TOREIslandManagerState *manager = [TOREIslandManagerState sharedManager];
        BOOL changed = NO;
        if (TOREIslandDisabledInLandscape(NO, [NIOrientationService sharedInstance]) &&
            manager.activeElementsByIdentifier.count) {
            [manager invalidateAllTransientElementsWithReason:
                @"ordinary notification island disabled in SpringBoard landscape"];
            changed = YES;
        }
        if (TOREIslandDisabledInLandscape(YES, [NIOrientationService sharedInstance]) &&
            manager.persistentElementsByIdentifier.count) {
            [manager invalidateAllPersistentElementsWithReason:
                @"persistent notification island disabled in SpringBoard landscape"];
            changed = YES;
        }
        if (changed) TOREPresentationOriginal_21534(nil);
    };
    if ([NSThread isMainThread]) update();
    else dispatch_async(dispatch_get_main_queue(), update);
}

static void TOREPreferencesCallback(CFNotificationCenterRef center, void *observer,
    CFStringRef name, const void *object, CFDictionaryRef info) {
    (void)center; (void)observer; (void)name; (void)object; (void)info;
    // 0x2e260 always enqueues, including when already on main.
    dispatch_async(dispatch_get_main_queue(), ^{ TOREIslandNotificationPreferencesDidChange(); });
}
static void TORETestCallback(CFNotificationCenterRef center, void *observer,
    CFStringRef name, const void *object, CFDictionaryRef info) {
    (void)center; (void)observer; (void)name; (void)object; (void)info;
    CFPropertyListRef raw = CFPreferencesCopyAppValue(CFSTR("dynamicIslandTestRequest"),
        (__bridge CFStringRef)TOREIslandDomain);
    NSDictionary *request = nil;
    // Original removes an existing value even when its type is invalid.
    if (raw) {
        if (CFGetTypeID(raw) == CFDictionaryGetTypeID()) request = [(__bridge NSDictionary *)raw copy];
        CFRelease(raw);
        CFPreferencesSetAppValue(CFSTR("dynamicIslandTestRequest"), NULL,
                                (__bridge CFStringRef)TOREIslandDomain);
        CFPreferencesAppSynchronize((__bridge CFStringRef)TOREIslandDomain);
    }
    if (!request) return;
    NSString *title = TOREIslandNonemptyString(request[@"title"]);
    NSString *message = TOREIslandNonemptyString(request[@"message"]);
    BOOL resident = [request[@"resident"] boolValue];
    NSString *identifier = TOREIslandNonemptyString(request[@"requestIdentifier"]);
    if (resident && !identifier.length) identifier = @"notificationisland-test-notification-persistent";
    // 0x2e554 invokes the manager directly on the receiving thread; manager
    // presentation owns its main-queue dispatch. Do not double-dispatch here.
    [[TOREIslandManagerState sharedManager] showTestTitle:title.length ? title : @"通知常驻测试"
        message:message.length ? message : @"这是一条通知常驻测试"
        resident:resident requestIdentifier:identifier];
}
static void TOREStopCallback(CFNotificationCenterRef center, void *observer,
    CFStringRef name, const void *object, CFDictionaryRef info) {
    (void)center; (void)observer; (void)name; (void)object; (void)info;
    dispatch_async(dispatch_get_main_queue(), ^{
        [[TOREIslandManagerState sharedManager] invalidateTestResident];
    });
}

// Preflight is stricter than the original Logos installer: missing classes,
// methods or ABI mismatches are errors, never a reported successful injection.
static BOOL TOREMethodABI(Class cls, SEL selector, unsigned count, BOOL booleanReturn,
                           const char *argumentKinds) {
    Method method = class_getInstanceMethod(cls, selector);
    if (!method || method_getNumberOfArguments(method) != count) return NO;
    char type[128] = {0};
    method_getReturnType(method, type, sizeof(type));
    if (booleanReturn ? !strchr("Bc", type[0]) : type[0] != 'v') return NO;
    for (unsigned i = 2; i < count; ++i) {
        method_getArgumentType(method, i, type, sizeof(type));
        char *base = type;
        while (*base && strchr("rnNoORV", *base)) ++base;
        if (argumentKinds[i-2] == '@' ? *base != '@' : !strchr("BcCsSiIlLqQ", *base)) return NO;
    }
    return YES;
}
NSUInteger TOREIslandNotificationInstalledHookCount(void) {
    uint32_t mask=TOREInstalledMask; NSUInteger count=0;
    while (mask) { count += mask & 1u; mask >>= 1; }
    return count;
}
BOOL TOREIslandInstallNotificationHooks(void) {
    if (![[NSBundle mainBundle].bundleIdentifier isEqualToString:@"com.apple.springboard"]) return NO;
    Class banner = NSClassFromString(@"BNContentViewController");
    Class aperture = NSClassFromString(@"SBSystemApertureViewController");
    Class springboard = NSClassFromString(@"SpringBoard");
    struct { Class cls; SEL sel; IMP hook; IMP *orig; unsigned argc; BOOL returnsBool; const char *kinds; } hooks[] = {
        {banner, @selector(_addPresentable:withTransitioningDelegate:incrementingTier:), (IMP)TOREHookAdd, (IMP *)&TOREOrigAdd, 5, NO, "@@i"},
        {banner, @selector(_dismissPresentable:withReason:animated:userInfo:), (IMP)TOREHookDismiss, (IMP *)&TOREOrigDismiss, 6, NO, "@@i@"},
        {aperture, @selector(_shouldSuppressElement:allowsSuppressionForSystemChromeSuppression:), (IMP)TOREHookSuppress, (IMP *)&TOREOrigSuppress, 4, YES, "@i"},
        {aperture, @selector(_collapseExpandedElementIfPossible), (IMP)TOREHookCollapse, (IMP *)&TOREOrigCollapse, 2, YES, ""},
        {aperture, @selector(_handleContainerTapAction:), (IMP)TOREHookTap, (IMP *)&TOREOrigTap, 3, YES, "@"},
        {aperture, @selector(_handleContainerResizeAction:), (IMP)TOREHookResize, (IMP *)&TOREOrigResize, 3, YES, "@"},
        {springboard, @selector(application:handleOpenURL:), (IMP)TOREHookURL, (IMP *)&TOREOrigURL, 4, YES, "@@"}
    };
    for (NSUInteger i = 0; i < 7; ++i) {
        uint32_t bit=(uint32_t)1u << i;
        if (TOREInstalledMask & bit) continue;
        Method method=hooks[i].cls ? class_getInstanceMethod(hooks[i].cls,hooks[i].sel) : NULL;
        if (!hooks[i].cls || !method) {
            NSLog(@"[NotificationIsland] hook %lu unavailable: class=%@ selector=%@",(unsigned long)i,
                hooks[i].cls ? NSStringFromClass(hooks[i].cls) : @"<missing>",
                NSStringFromSelector(hooks[i].sel));
            continue;
        }
        if (!TOREMethodABI(hooks[i].cls,hooks[i].sel,hooks[i].argc,
                            hooks[i].returnsBool,hooks[i].kinds)) {
            char encoding[128]={0}; method_getTypeEncoding(method) ? strlcpy(encoding,method_getTypeEncoding(method),sizeof(encoding)) : 0;
            NSLog(@"[NotificationIsland] hook %lu ABI mismatch: %@ %@ type=%s",(unsigned long)i,
                NSStringFromClass(hooks[i].cls),NSStringFromSelector(hooks[i].sel),encoding);
            continue;
        }
        MSHookMessageEx(hooks[i].cls,hooks[i].sel,hooks[i].hook,hooks[i].orig);
        if (!*hooks[i].orig) {
            NSLog(@"[NotificationIsland] hook %lu failed: %@ %@",(unsigned long)i,
                NSStringFromClass(hooks[i].cls),NSStringFromSelector(hooks[i].sel));
            continue;
        }
        TOREInstalledMask |= bit;
        NSLog(@"[NotificationIsland] hook %lu installed: %@ %@",(unsigned long)i,
            NSStringFromClass(hooks[i].cls),NSStringFromSelector(hooks[i].sel));
    }
    NSLog(@"[NotificationIsland] notification hooks installed=%lu/7 mask=0x%02lx",
        (unsigned long)TOREIslandNotificationInstalledHookCount(),(unsigned long)TOREInstalledMask);
    return TOREInstalledMask == 0x7fu;
}

__attribute__((constructor)) static void TORENotificationConstructor(void) {
    @autoreleasepool {
        // Required injection scope. Original ctor's orientation work was gated;
        // original observer/Logos installers were separate initializers. Apply
        // SpringBoard gating to ALL of them rather than loading into other apps.
        if (![[NSBundle mainBundle].bundleIdentifier isEqualToString:@"com.apple.springboard"]) return;
        NIOrientationService *orientation = [NIOrientationService sharedInstance];
        if (orientation) {
            TOREIslandRememberOrientation([orientation activeInterfaceOrientation]);
            [orientation TOJBMETHOD126:@"DynamicIslandNotification"];
            [orientation TOJBMETHOD006:^(NSInteger value, double duration) {
                TOREIslandNotificationOrientationDidChange(value, duration);
            } forIdentifier:@"DynamicIslandNotification"];
        }
        CFNotificationCenterRef center = CFNotificationCenterGetDarwinNotifyCenter();
        CFNotificationCenterAddObserver(center, NULL, TOREPreferencesCallback,
            CFSTR("com.local.trollopenisland.notificationisland-updated"), NULL,
            CFNotificationSuspensionBehaviorDeliverImmediately);
        CFNotificationCenterAddObserver(center, NULL, TORETestCallback,
            CFSTR("com.local.trollopenisland.notificationisland-testNotification"), NULL,
            CFNotificationSuspensionBehaviorDeliverImmediately);
        CFNotificationCenterAddObserver(center, NULL, TOREStopCallback,
            CFSTR("com.local.trollopenisland.notificationisland-stopPersistentNotificationTest"), NULL,
            CFNotificationSuspensionBehaviorDeliverImmediately);
        BOOL complete=TOREIslandInstallNotificationHooks();
        NSUInteger installed=TOREIslandNotificationInstalledHookCount();
        if (!complete)
            NSLog(@"[NotificationIsland] notification entry partial; installed=%lu/7 mask=0x%02x",
                (unsigned long)installed,TOREInstalledMask);
        else NSLog(@"[NotificationIsland] notification entry installed: 7/7");
    }
}
