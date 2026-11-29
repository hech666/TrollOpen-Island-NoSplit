#import "DIMiniElement.h"
#import "TOREElementNativeHelpers.h"
#import <objc/message.h>

/* Local ABI declarations, not backend implementations. Parent must remove the
 * old id-typed CGSize declaration from its merged class interface. */
@protocol TOREElementLayoutProviderABI <NSObject>
- (void)updateLayoutConstraintsForResidentState;
- (UIView *)notificationView;
- (UIView *)runtimeLeadingView;
- (UIView *)runtimeTrailingView;
- (UIView *)runtimeMinimalView;
- (void)setMinimalPresentationActive:(BOOL)active;
- (id)leadingView;
- (id)minimalView;
- (id)trailingView;
- (void)layoutHostContainerViewWillLayoutSubviews:(UIView *)view;
- (void)layoutResidentRuntimeViews;
- (NSDirectionalEdgeInsets)preferredEdgeOutsetsForLayoutMode:(long long)mode suggestedOutsets:(NSDirectionalEdgeInsets)suggested maximumOutsets:(NSDirectionalEdgeInsets)maximum;
@end
@interface SBSystemApertureProvidedContentElement (TOREOriginalLayoutSuperclassABI)
- (void)setLayoutMode:(long long)mode reason:(long long)reason;
@end

@implementation DIMiniElement (TORELayout)
- (void)refreshResidentLayoutCount { // 0x1fb48..0x1fc80
    if (!_miniResidentLayout) return;
    id provider = _miniContentProvider;
    if ([provider isKindOfClass:[DIMiniLayoutProvider class]])
        [provider updateResidentCount:TOREOriginal_01fc80([self notificationRequest])];
}
- (void)requestResidentLayoutRefresh { // 0x1fe34..0x205d0
    id<TOREElementLayoutProviderABI> provider = _miniContentProvider;
    if (![provider isKindOfClass:[DIMiniLayoutProvider class]]) return;
    [provider updateLayoutConstraintsForResidentState];
    // Original deliberately re-queries each view/superview for layoutIfNeeded.
    [[provider notificationView].superview setNeedsLayout];
    [[provider notificationView].superview layoutIfNeeded];
    [[provider runtimeLeadingView].superview setNeedsLayout];
    [[provider runtimeLeadingView].superview layoutIfNeeded];
    [[provider runtimeTrailingView].superview setNeedsLayout];
    [[provider runtimeTrailingView].superview layoutIfNeeded];
    [[provider runtimeMinimalView].superview setNeedsLayout];
    [[provider runtimeMinimalView].superview layoutIfNeeded];
    for (id host in @[_miniLayoutHost ?: [NSNull null], _miniElementHost ?: [NSNull null]]) {
        if (host == [NSNull null]) continue;
        UIView *view = nil;
        if ([host isKindOfClass:[UIView class]]) view = host;
        else {
            id candidate = TOREOriginal_0205d0(host, @"view");
            if ([candidate isKindOfClass:[UIView class]]) view = TOREOriginal_0205d0(host, @"view");
        }
        if (![self isResidentLayout] && view) [self layoutHostContainerViewWillLayoutSubviews:view];
        // Original NSConstantArray 0x13f690 -> 0x13db18: first supported ONLY.
        for (NSString *name in @[@"requestLayout", @"requestLayoutUpdate", @"setNeedsLayout", @"layoutIfNeeded"]) {
            SEL selector = NSSelectorFromString(name);
            if ([host respondsToSelector:selector]) {
                ((void (*)(id, SEL))objc_msgSend)(host, selector);
                break;
            }
        }
    }
}
- (void)setLayoutMode:(long long)mode reason:(long long)reason { // 0x22a50..0x22d34
    if (!TOREOriginal_021370(@"notification.layout", [self residentKey] ?: @"element")) return;
    long long accepted = _miniResidentLayout
        ? (((unsigned long long)mode - 1ULL <= 2ULL) ? mode : 2) : 3;
    _miniLayoutMode = accepted;
    id<TOREElementLayoutProviderABI> provider = _miniContentProvider;
    if ([provider isKindOfClass:[DIMiniLayoutProvider class]]) [provider setMinimalPresentationActive:accepted == 1];
    [super setLayoutMode:accepted reason:reason];
}
- (id)leadingView { // 0x244ec..0x2458c
    if ([self usesNativeStaticProvider] && ![self isResidentLayout]) return [self nativeLeadingView];
    return [(id<TOREElementLayoutProviderABI>)[self miniContentProvider] leadingView];
}
- (id)minimalView { // 0x2458c..0x24620
    id<TOREElementLayoutProviderABI> provider = [self miniContentProvider];
    return [provider isKindOfClass:[DIMiniLayoutProvider class]] ? [provider minimalView] : nil;
}
- (id)detachedMinimalView { return nil; } // 0x24620 mov x0,#0; ret
- (id)trailingView { return [(id<TOREElementLayoutProviderABI>)[self miniContentProvider] trailingView]; } // 0x24628
// 0x2435c is just ret: input CGSize in d0/d1 is returned unchanged.
- (CGSize)sizeThatFitsSize:(CGSize)size forProvidedView:(id)view inLayoutMode:(long long)mode {
    (void)view; (void)mode;
    return size;
}
- (NSDirectionalEdgeInsets)preferredEdgeOutsetsForLayoutMode:(long long)mode suggestedOutsets:(NSDirectionalEdgeInsets)suggested maximumOutsets:(NSDirectionalEdgeInsets)maximum { // 0x24360
    if (![self isResidentLayout] && [self usesNativeStaticProvider]) {
        if (_miniStyle == 1) return NSDirectionalEdgeInsetsMake(-2.0, suggested.leading, -49.0, suggested.trailing);
        if (_miniStyle == 2) return NSDirectionalEdgeInsetsMake(-2.0, -75.0, -20.0, -75.0);
        return NSDirectionalEdgeInsetsMake(-2.0, -120.0, -33.0, -120.0);
    }
    return [(id<TOREElementLayoutProviderABI>)[self miniContentProvider] preferredEdgeOutsetsForLayoutMode:mode suggestedOutsets:suggested maximumOutsets:maximum];
}
- (void)layoutHostContainerViewWillLayoutSubviews:(id)view { // 0x23368..0x235b4
    [self syncStaticContentProvider];
    if ([self usesNativeStaticProvider] && ![self isResidentLayout]) {
        extern void TOREElementNativeLayout(UIView *, UIView *, long long, BOOL *, UIView *__strong *);
        TOREElementNativeLayout([self nativeLeadingView], view, [self styleForMiniElement], &_miniNativeConstraintsInstalled, &_miniNativeLayoutContainer);
    } else {
        [(id<TOREElementLayoutProviderABI>)[self miniContentProvider] layoutHostContainerViewWillLayoutSubviews:view];
    }
}
// Exact original encoding: v48@0:8{CGSize=dd}16@32@40, NOT id for size.
- (void)contentProviderWillTransitionToSize:(CGSize)size inContainerView:(id)view transitionCoordinator:(id)coordinator { // 0x23a04..0x23dc0
    (void)size; (void)coordinator; // used only by omitted original diagnostic fields
    [self syncStaticContentProvider];
    if ([self usesNativeStaticProvider] && ![self isResidentLayout]) {
        extern void TOREElementNativeLayout(UIView *, UIView *, long long, BOOL *, UIView *__strong *);
        TOREElementNativeLayout([self nativeLeadingView], view, [self styleForMiniElement], &_miniNativeConstraintsInstalled, &_miniNativeLayoutContainer);
        return;
    }
    if ([self isResident] || [self isResidentLayout] || ![view isKindOfClass:[UIView class]]) return;
    id<TOREElementLayoutProviderABI> provider = _miniContentProvider;
    if (![provider isKindOfClass:[DIMiniLayoutProvider class]] || !provider) return;
    [provider layoutHostContainerViewWillLayoutSubviews:view];
    [(UIView *)view setNeedsLayout];
    [(UIView *)view layoutIfNeeded];
    [[provider notificationView] setNeedsLayout];
    [[provider notificationView] layoutIfNeeded];
}
@end

#include <math.h>
@implementation DIMiniElement (TORELayoutDid)
- (void)layoutHostContainerViewDidLayoutSubviews:(id)view { // 0x23dc0..0x2435c
    id<TOREElementLayoutProviderABI> provider = [self miniContentProvider];
    if ([self isResidentLayout] && [provider isKindOfClass:[DIMiniLayoutProvider class]]) {
        UIView *trailing = [provider runtimeTrailingView];
        if (!trailing.superview && [view isKindOfClass:[UIView class]]) {
            [(UIView *)view addSubview:trailing];
            trailing.translatesAutoresizingMaskIntoConstraints = YES;
            CGRect bounds = [(UIView *)view bounds];
            double width = CGRectGetWidth(trailing.frame) > 0.0 ? CGRectGetWidth(trailing.frame) : 38.0;
            double height = CGRectGetHeight(trailing.frame) > 0.0 ? CGRectGetHeight(trailing.frame) : 26.0;
            // Original fmaxnm and fcsel: no centering or guessed padding.
            double x = fmax(CGRectGetWidth(bounds) - width, 0.0);
            double y = fmax(CGRectGetHeight(bounds) - height, 0.0);
            if (y > 5.0) y = 5.0;
            trailing.frame = CGRectMake(x, y, width, height);
        }
        [provider layoutResidentRuntimeViews];
        return;
    }
    if ([self usesNativeStaticProvider] && ![self isResidentLayout]) {
        id leading = [self nativeLeadingView];
        SEL selector = NSSelectorFromString(@"setHoldScrolling:");
        if ([leading respondsToSelector:selector]) ((void (*)(id, SEL, BOOL))objc_msgSend)(leading, selector, NO);
        return;
    }
    if (_miniStyle != 1) [provider layoutHostContainerViewWillLayoutSubviews:view];
}
@end
