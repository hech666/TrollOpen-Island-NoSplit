#import "TOREIslandRemainingSupport.h"
#import "TOREIslandEventFilter.h"
#import "TOREIslandPreferences.h"
#import <objc/message.h>
#import <dispatch/dispatch.h>
#include <stdint.h>

/* Existing Helpers/r3 own these canonical strong definitions. */
extern NSString *TOREOriginal_0263cc(id value);
extern id TOREOriginal_0205d0(id object, NSString *key);
extern id TOREOriginal_030358(NSString *preferenceKey);
extern void TOREProviderDiagnostic(NSString *event, NSDictionary *fields);
extern NSString *TOREViewDescription(id object);

/* Confirmed classref151e60 -> class152f40 -> ro145c10 name NIOrientationService.
 * Import the real hook module class; never redefine it or dynamically hide a
 * missing custom class. Its original getter3a010 registers an observer first.
 */
#import "TOREIslandOriginalOrientation.h"

long long TOREOriginal_01fc80(id request) { // 1fc80..1fe34
    NSString *section = TOREOriginal_0263cc(
        ((id (*)(id, SEL))objc_msgSend)(request, @selector(sectionIdentifier)));
    if (!section.length) return 1;
    Class applicationClass = NSClassFromString(@"SBApplicationController");
    id controller = nil;
    id application = nil;
    SEL shared = @selector(sharedInstance);
    if (applicationClass && [applicationClass respondsToSelector:shared])
        controller = ((id (*)(id, SEL))objc_msgSend)(applicationClass, shared);
    SEL lookup = NSSelectorFromString(@"applicationWithBundleIdentifier:");
    if (controller && [controller respondsToSelector:lookup])
        application = ((id (*)(id, SEL, id))objc_msgSend)(controller, lookup, section);
    id badge = TOREOriginal_0205d0(application, @"badgeValue");
    long long count = [badge respondsToSelector:@selector(integerValue)]
        ? (long long)[badge integerValue] : 0;
    return count > 1 ? count : 1;
}

id TORECleanupOriginal_3153c(void) {
    // Existing canonical preference reader keeps CF/domain/default behavior.
    // Existing Runtime normalizer retains first occurrences and maps legacy8->1.
    return TOREIslandNormalizeBlockedEvents(
        TOREOriginal_030358(@"TOJBNotificationIslandBlockedEvents"));
}

id TORECleanupOriginal_31c68(void) {
    // Original once block31e64 stores the exact constant array13f8b8.
    static dispatch_once_t once;
    static NSArray<NSDictionary *> *table;
    dispatch_once(&once, ^{ table = TOREIslandEventTable(); });
    return table;
}

long long TOREPresentationOriginal_322d0(void) {
    id service = [NIOrientationService sharedInstance];
    SEL selector = NSSelectorFromString(@"activeInterfaceOrientation");
    if (service && [service respondsToSelector:selector]) {
        long long value = ((long long (*)(id, SEL))objc_msgSend)(service, selector);
        // ARM64 SUB/CMP uses natural unsigned wrap, including INT64_MIN.
        if (((uint64_t)value - 1ULL) <= 2ULL) {
            TOREIslandRememberOrientation((NSInteger)value);
            return value;
        }
    }
    // Read the existing Runtime cache without requerying a service, and without
    // executing its signed (value-1) expression on an invalid integer.
    return (long long)TOREIslandOrientation(nil);
}

/* All FIVE descriptors are12c540(size32,flags50000000,signature v12@?0B8).
 * The chained invoke addresses below are verified one-instruction RET bodies
 * (c0035fd6), each bounded by LC_FUNCTION_STARTS. They are genuinely empty,
 * not diagnostic-based guesses. BOOL-typed literals preserve descriptor ABI.
 */
id TOREOriginalBlock_12c560 = (__bridge id)(__bridge void *)^(BOOL finished) { (void)finished; }; //308ac
id TOREOriginalBlock_12c580 = (__bridge id)(__bridge void *)^(BOOL finished) { (void)finished; }; //308b0
id TOREOriginalBlock_12c5a0 = (__bridge id)(__bridge void *)^(BOOL finished) { (void)finished; }; //30950
void (^TOREOriginalBlock_12c5c0)(BOOL) = ^(BOOL finished) { (void)finished; }; //31474
void (^TOREOriginalBlock_12c630)(BOOL) = ^(BOOL finished) { (void)finished; }; //31538

void TOREIslandOriginalDiagnostic_0x13408(NSString *event, NSDictionary *fields) {
    // Verified log format, time, main flag, nil defaults and non-atomic sequence.
    // Reuse the provider's SAME sequence instead of creating another counter.
    TOREProviderDiagnostic(event, fields);
}

#import "DIMiniLayoutProvider.h"

static id SupportObject(id receiver, NSString *selectorName) {
    return ((id (*)(id, SEL))objc_msgSend)(receiver, NSSelectorFromString(selectorName));
}
static BOOL SupportBool(id receiver, NSString *selectorName) {
    return ((BOOL (*)(id, SEL))objc_msgSend)(receiver, NSSelectorFromString(selectorName));
}
static NSInteger SupportInteger(id receiver, NSString *selectorName) {
    return ((NSInteger (*)(id, SEL))objc_msgSend)(receiver, NSSelectorFromString(selectorName));
}

// 14ae4: six literal states at12c770; all other signed values format as %ld.
static NSString *SupportGestureState(NSInteger state) {
    if ((NSUInteger)state < 6) {
        return @[@"possible", @"began", @"changed", @"ended", @"cancelled", @"failed"][(NSUInteger)state];
    }
    return [NSString stringWithFormat:@"%ld", (long)state];
}

// 1ae88: optional providedView/element selectors, exact diagnostic format.
static NSString *SupportProviderDescription(id provider) {
    if (!provider) return @"<nil>";
    id view = nil;
    id element = nil;
    if ([provider respondsToSelector:NSSelectorFromString(@"providedView")])
        view = SupportObject(provider, @"providedView");
    if ([provider respondsToSelector:NSSelectorFromString(@"element")])
        element = SupportObject(provider, @"element");
    NSString *className = NSStringFromClass([provider class]);
    NSString *viewText = TOREViewDescription(view);
    return [NSString stringWithFormat:@"%@(%p) element=%p view=%@", className,
            (__bridge void *)provider, (__bridge void *)element, viewText];
}

// 1d8a4..1e3cc: full normal path, not a business stub or a no-op logger.
void TOREIslandOriginalElementDiagnostic_0x1d8a4(NSString *event, id element, NSDictionary *fields) {
    NSMutableDictionary *details = [NSMutableDictionary dictionary];
    if (element) {
        id firstProvider = SupportObject(element, @"miniContentProvider");
        id provider = [firstProvider isKindOfClass:[NILayoutProvider class]]
            ? SupportObject(element, @"miniContentProvider") : nil;
        details[@"element"] = [NSString stringWithFormat:@"%p", (__bridge void *)element];
        details[@"key"] = SupportObject(element, @"residentKey") ?: @"<nil>";
        details[@"resident"] = @(SupportBool(element, @"isResident"));
        details[@"residentLayout"] = @(SupportBool(element, @"isResidentLayout"));
        details[@"manuallyExpanded"] = @(SupportBool(element, @"diagnosticResidentLayoutManuallyExpanded"));
        details[@"layoutMode"] = @(SupportInteger(element, @"layoutMode"));
        details[@"minMode"] = @(SupportInteger(element, @"minimumSupportedLayoutMode"));
        details[@"preferredMode"] = @(SupportInteger(element, @"preferredLayoutMode"));
        details[@"maxMode"] = @(SupportInteger(element, @"maximumSupportedLayoutMode"));
        // Presence and value are deliberately separate original reads.
        id requestPresence = SupportObject(element, @"notificationRequest");
        details[@"notificationRequest"] = requestPresence
            ? [NSString stringWithFormat:@"%p", (__bridge void *)SupportObject(element, @"notificationRequest")]
            : @"<nil>";
        details[@"layoutHost"] = TOREViewDescription(SupportObject(element, @"diagnosticLayoutHost"));
        details[@"elementHost"] = TOREViewDescription(SupportObject(element, @"diagnosticElementHost"));
        details[@"runtimeInteractionHost"] = TOREViewDescription(SupportObject(element, @"diagnosticRuntimeInteractionHost"));
        id gesturePresence = SupportObject(element, @"diagnosticRuntimeLongPressGestureRecognizer");
        if (gesturePresence) {
            id pointerGesture = SupportObject(element, @"diagnosticRuntimeLongPressGestureRecognizer");
            id stateGesture = SupportObject(element, @"diagnosticRuntimeLongPressGestureRecognizer");
            NSString *state = SupportGestureState(SupportInteger(stateGesture, @"state"));
            id viewGesture = SupportObject(element, @"diagnosticRuntimeLongPressGestureRecognizer");
            id view = SupportObject(viewGesture, @"view");
            NSString *viewText = TOREViewDescription(view);
            details[@"runtimeLongPress"] = [NSString stringWithFormat:@"%p state=%@ view=%@",
                (__bridge void *)pointerGesture, state, viewText];
        } else {
            details[@"runtimeLongPress"] = @"<nil>";
        }
        if (provider) {
            details[@"provider"] = [NSString stringWithFormat:@"%p", (__bridge void *)provider];
            details[@"notificationView"] = TOREViewDescription(SupportObject(provider, @"notificationView"));
            // Original rereads notificationView before asking for its superview.
            id notificationView = SupportObject(provider, @"notificationView");
            details[@"notificationSuperview"] = TOREViewDescription(SupportObject(notificationView, @"superview"));
            details[@"runtimeLeading"] = TOREViewDescription(SupportObject(provider, @"runtimeLeadingView"));
            details[@"runtimeTrailing"] = TOREViewDescription(SupportObject(provider, @"runtimeTrailingView"));
            details[@"runtimeMinimal"] = TOREViewDescription(SupportObject(provider, @"runtimeMinimalView"));
            details[@"layoutContainer"] = TOREViewDescription(SupportObject(provider, @"layoutContainer"));
            details[@"normalProvider"] = SupportProviderDescription(SupportObject(provider, @"normalViewProvider"));
            details[@"leadingProvider"] = SupportProviderDescription(SupportObject(provider, @"leadingContentViewProvider"));
            details[@"primaryProvider"] = SupportProviderDescription(SupportObject(provider, @"primaryContentViewProvider"));
            details[@"minimalProvider"] = SupportProviderDescription(SupportObject(provider, @"minimalContentViewProvider"));
            details[@"trailingProvider"] = SupportProviderDescription(SupportObject(provider, @"trailingContentViewProvider"));
        }
    }
    // Extra fields overwrite defaults, even when element is nil (1e1ac..1e1c4).
    if (fields.count) [details addEntriesFromDictionary:fields];
    TOREIslandOriginalDiagnostic_0x13408(event, details);
}
