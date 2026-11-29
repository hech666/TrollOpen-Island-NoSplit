#import "TOREIslandOriginalCoreFlow.h"
#import "TOREIslandOriginalPolicy.h"
#import <objc/message.h>

// Address-labelled compatibility bridge: standalone event configuration only.
// Check types before sending length; empty/nil context retains its usual default.
BOOL TOREOriginal_021370(NSString *event, id context) {
    if (context && ![context isKindOfClass:NSString.class]) return NO;
    NSString *effectiveContext = [context length] ? context : @"dynamic-island";
    return TOREIslandAllowsEvent(event, effectiveContext);
}

// 0x21534..0x21a80. Literal arrays at 13f6c0 / 13f6d8 / 13f6f0.
// Real unprotected selector literals are retained, not guessed substitutes for
// the separate protected registration resolver used by presentTitle:.
void TOREOriginal_021534(id element) {
    id application = [UIApplication sharedApplication];
    SEL controllerGetter = NSSelectorFromString(@"systemApertureControllerForMainDisplay");
    if (![application respondsToSelector:controllerGetter]) return;
    id originalController = ((id (*)(id,SEL))objc_msgSend)(application,controllerGetter);
    if (!originalController) return; // original nil path skips fallback search
    SEL primary = NSSelectorFromString(@"_primaryContainerView");
    id controller = nil;
    if ([originalController respondsToSelector:primary]) {
        controller = originalController;
    } else {
        for (NSString *key in @[@"viewController", @"apertureViewController",
                @"systemApertureViewController", @"_viewController",
                @"_systemApertureViewController"]) {
            id candidate = TOREOriginal_0205d0(originalController, key);
            if ([candidate respondsToSelector:primary]) { controller = candidate; break; }
        }
        if (!controller) {
            for (NSString *name in @[@"SBSystemApertureViewController",
                    @"SBUISystemApertureViewController", @"SAUIElementViewController"]) {
                Class cls = NSClassFromString(name);
                for (NSString *getterName in @[@"sharedInstance", @"sharedController"]) {
                    SEL getter = NSSelectorFromString(getterName);
                    if (cls && [cls respondsToSelector:getter]) {
                        id candidate = ((id (*)(id,SEL))objc_msgSend)(cls,getter);
                        if ([candidate respondsToSelector:primary]) { controller = candidate; break; }
                    }
                }
                if (controller) break;
            }
        }
    }
    if (!controller) return;
    id manager = TOREOriginal_0205d0(controller, @"systemApertureManager");
    if (element) {
        SEL selector = NSSelectorFromString(@"preferredLayoutModeDidInvalidateForLayoutSpecifier:");
        if ([manager respondsToSelector:selector])
            ((void (*)(id,SEL,id))objc_msgSend)(manager,selector,element);
        selector = NSSelectorFromString(@"preferredPromotionDidInvalidateForLayoutSpecifier:");
        if ([manager respondsToSelector:selector])
            ((void (*)(id,SEL,id))objc_msgSend)(manager,selector,element);
    }
    SEL selector = NSSelectorFromString(@"invalidatePromotedElements");
    if ([manager respondsToSelector:selector])
        ((void (*)(id,SEL))objc_msgSend)(manager,selector);
    selector = NSSelectorFromString(@"_reevaluatePromotedElements");
    if ([manager respondsToSelector:selector])
        ((void (*)(id,SEL))objc_msgSend)(manager,selector);
    selector = NSSelectorFromString(@"_invalidatePreferencesForReason:");
    if ([controller respondsToSelector:selector])
        ((void (*)(id,SEL,NSInteger))objc_msgSend)(controller,selector,8);
    if ([controller respondsToSelector:primary]) {
        id view = ((id (*)(id,SEL))objc_msgSend)(controller,primary);
        SEL needsLayout = @selector(setNeedsLayout);
        if ([view respondsToSelector:needsLayout])
            ((void (*)(id,SEL))objc_msgSend)(view,needsLayout);
    }
}
