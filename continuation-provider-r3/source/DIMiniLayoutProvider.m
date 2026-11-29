#import "DIMiniLayoutProvider.h"
#import <QuartzCore/QuartzCore.h>
#import <math.h>

// Diagnostics-only formatting/logging is omitted in r3. Business getters/setters,
// view mutations, constraints, rebinding and ordering below come from original IMPs.
@implementation NILayoutProvider
@synthesize actionContentViewProvider=_actionContentViewProvider;
@synthesize leadingContentViewProvider=_leadingContentViewProvider;
@synthesize minimalContentViewProvider=_minimalContentViewProvider;
@synthesize primaryContentViewProvider=_primaryContentViewProvider;
@synthesize secondaryContentViewProvider=_secondaryContentViewProvider;
@synthesize trailingContentViewProvider=_trailingContentViewProvider;
@synthesize notificationView=_notificationView, nativeLeadingView=_nativeLeadingView;
@synthesize style=_style, layoutContainer=_layoutContainer;
@synthesize layoutConstraintsInstalled=_layoutConstraintsInstalled;
@synthesize notificationViewConstraints=_notificationViewConstraints;
@synthesize runtimeLeadingView=_runtimeLeadingView, runtimeMinimalView=_runtimeMinimalView;
@synthesize runtimeDetachedMinimalView=_runtimeDetachedMinimalView;
@synthesize runtimeTrailingView=_runtimeTrailingView;
@synthesize normalViewProvider=_normalViewProvider;
@synthesize runtimeLeadingProvider=_runtimeLeadingProvider;
@synthesize runtimeMinimalProvider=_runtimeMinimalProvider;
@synthesize runtimeTrailingProvider=_runtimeTrailingProvider;
@synthesize minimalPresentationActive=_minimalPresentationActive;
@synthesize residentStableContainerWidth=_residentStableContainerWidth;

// 19980..199a4 forwards with nativeLeadingView:nil.
- (id)initWithStyle:(long long)style icon:(id)icon appName:(id)name time:(id)time title:(id)title message:(id)message {
    return [self initWithStyle:style icon:icon appName:name time:time title:title message:message nativeLeadingView:nil];
}
// 199a4..1a0f4. Minimal and detached minimal are distinct UIImageViews.
- (id)initWithStyle:(long long)style icon:(id)icon appName:(id)name time:(id)time title:(id)title message:(id)message nativeLeadingView:(id)view {
    self=[super init];
    if (self) {
        _style=style; _nativeLeadingView=view;
        _notificationView=[[NINotificationView alloc] initWithStyle:style icon:icon appName:name time:time title:title message:message];
        UIView *normal=_notificationView ?: _nativeLeadingView;
        self.normalViewProvider=[[NIViewProvider alloc] initWithView:normal];
        CGSize size=[_notificationView intrinsicContentSize];
        _notificationView.frame=(CGRect){CGPointZero,size};
        [_notificationView ni_prepareForPresentation];
        self.runtimeLeadingView=[[NIRuntimeLeadingView alloc] initWithIcon:icon];
        self.runtimeTrailingView=[NIRuntimeTrailingView new];
        self.runtimeMinimalView=[[UIImageView alloc] initWithImage:TOREProviderRuntimeIcon(icon)];
        self.runtimeMinimalView.frame=CGRectMake(0,0,24,24);
        self.runtimeMinimalView.translatesAutoresizingMaskIntoConstraints=NO;
        self.runtimeMinimalView.contentMode=UIViewContentModeScaleAspectFit;
        self.runtimeMinimalView.layer.cornerRadius=8;
        self.runtimeMinimalView.clipsToBounds=YES;
        self.runtimeMinimalView.accessibilityIdentifier=@"MiniIsland.notification.resident.minimal";
        self.runtimeDetachedMinimalView=[[UIImageView alloc] initWithImage:TOREProviderRuntimeIcon(icon)];
        self.runtimeDetachedMinimalView.frame=self.runtimeMinimalView.frame;
        self.runtimeDetachedMinimalView.translatesAutoresizingMaskIntoConstraints=NO;
        self.runtimeDetachedMinimalView.contentMode=UIViewContentModeScaleAspectFit;
        self.runtimeDetachedMinimalView.layer.cornerRadius=8;
        self.runtimeDetachedMinimalView.clipsToBounds=YES;
        self.runtimeDetachedMinimalView.accessibilityIdentifier=@"MiniIsland.notification.resident.detachedMinimal";
        self.runtimeLeadingProvider=[[NIViewProvider alloc] initWithView:self.runtimeLeadingView];
        self.runtimeMinimalProvider=[[NIViewProvider alloc] initWithView:self.runtimeMinimalView];
        self.runtimeTrailingProvider=[[NIViewProvider alloc] initWithView:self.runtimeTrailingView];
        self.leadingContentViewProvider=self.normalViewProvider;
        self.primaryContentViewProvider=self.normalViewProvider;
        self.minimalContentViewProvider=self.normalViewProvider;
        self.trailingContentViewProvider=nil;
    }
    return self;
}
// 1a0f4..1a2fc. Resident non-minimal returns before the final nil-trailing setter.
- (void)setMinimalPresentationActive:(BOOL)active {
    _minimalPresentationActive=active;
    if (active) {
        self.leadingContentViewProvider=nil;
        self.primaryContentViewProvider=nil;
        self.minimalContentViewProvider=self.runtimeMinimalProvider;
        self.secondaryContentViewProvider=nil;
    } else {
        self.minimalContentViewProvider=nil;
        self.secondaryContentViewProvider=nil;
        if ([self.notificationView isResidentLayout]) {
            self.leadingContentViewProvider=self.runtimeLeadingProvider;
            self.primaryContentViewProvider=self.runtimeLeadingProvider;
            self.trailingContentViewProvider=self.runtimeTrailingProvider;
            return;
        }
        self.leadingContentViewProvider=self.normalViewProvider;
        self.primaryContentViewProvider=self.normalViewProvider;
        self.minimalContentViewProvider=self.normalViewProvider;
    }
    self.trailingContentViewProvider=nil;
}
// 1a2fc..1ae88; 1ae88..1b01c is a diagnostic-only provider formatter.
- (void)setResidentLayoutState:(BOOL)state count:(long long)count {
    [self.notificationView setResidentLayout:state count:count animated:NO];
    if (state) {
        [self.runtimeTrailingView updateCount:count];
        NIViewProvider *old=self.runtimeTrailingProvider;
        NIViewProvider *replacement=[[NIViewProvider alloc] initWithView:self.runtimeTrailingView];
        replacement.element=old.element;
        self.runtimeTrailingProvider=replacement; // always rebind, not an identity-preserving update
        self.leadingContentViewProvider=self.runtimeLeadingProvider;
        self.primaryContentViewProvider=self.runtimeLeadingProvider;
        self.minimalContentViewProvider=self.minimalPresentationActive ? self.runtimeMinimalProvider : nil;
        self.secondaryContentViewProvider=nil;
        self.trailingContentViewProvider=self.runtimeTrailingProvider;
    } else {
        self.residentStableContainerWidth=0;
        [self detachRuntimeViews];
        self.leadingContentViewProvider=self.normalViewProvider;
        self.primaryContentViewProvider=self.normalViewProvider;
        [self setMinimalPresentationActive:NO];
        self.minimalContentViewProvider=nil;
        self.secondaryContentViewProvider=nil;
        self.trailingContentViewProvider=nil;
    }
}
// 1b01c..1b384. Does not deactivate notification constraints or clear their array.
- (void)detachRuntimeViews {
    NSArray *views=@[self.runtimeLeadingView ?: (id)[NSNull null],
                     self.runtimeTrailingView ?: (id)[NSNull null],
                     self.runtimeMinimalView ?: (id)[NSNull null],
                     self.runtimeDetachedMinimalView ?: (id)[NSNull null]];
    for (id item in views) if ([item isKindOfClass:[UIView class]] && [item superview]) [item removeFromSuperview];
    self.layoutContainer=nil;
    self.layoutConstraintsInstalled=NO;
}
// 1b384..1b9a0: only trailing frame is changed. Preserve small handoff containers.
- (void)layoutResidentRuntimeViews {
    if (![self.notificationView isResidentLayout]) return;
    UIView *container=self.runtimeTrailingView.superview;
    if (!container) return;
    CGRect old=self.runtimeTrailingView.frame;
    CGFloat width=CGRectGetWidth(old)>0 ? CGRectGetWidth(old) : 38.0;
    CGFloat height=CGRectGetHeight(old)>0 ? CGRectGetHeight(old) : 26.0;
    CGFloat cw=CGRectGetWidth(container.bounds);
    if (cw < 185.0) return;
    if (self.residentStableContainerWidth<=0 || cw < self.residentStableContainerWidth) self.residentStableContainerWidth=cw;
    CGFloat effective=cw < self.residentStableContainerWidth ? cw : self.residentStableContainerWidth;
    CGFloat y=old.origin.y<0 ? 0 : old.origin.y;
    CGFloat maxY=fmax(CGRectGetHeight(container.bounds)-height,0);
    y=y<maxY ? y : maxY;
    self.runtimeTrailingView.frame=CGRectMake(fmax(effective-width,0),y,width,height);
}
- (void)updateResidentCount:(long long)count { [self.runtimeTrailingView updateCount:count]; } //1b9a0
- (void)updateIcon:(id)icon { //1bb80; nil input leaves all images unchanged
    if (!icon) return;
    [self.notificationView updateIcon:icon];
    [self.runtimeLeadingView updateIcon:icon];
    UIImage *minimal=TOREProviderRuntimeIcon(icon);
    self.runtimeMinimalView.image=minimal;
    self.runtimeDetachedMinimalView.image=TOREProviderRuntimeIcon(icon);
}
- (id)leadingView { //1bcd8
    if ([self.notificationView isResidentLayout]) return self.runtimeLeadingView;
    return self.notificationView ?: self.nativeLeadingView;
}
- (id)minimalView { return self.minimalPresentationActive ? self.runtimeMinimalView : nil; } //1bda8
- (id)detachedMinimalView { return nil; } //1bdf8: original mov x0,0; ret
- (id)trailingView { //1be00
    if (![self.notificationView isResidentLayout] || self.minimalPresentationActive) return nil;
    return self.runtimeTrailingView;
}
// 1be90..1c7e4. Host constraints are not runtime icon/label constraints.
- (void)updateLayoutConstraintsForResidentState {
    if ([self.notificationView isResidentLayout]) {
        [NSLayoutConstraint deactivateConstraints:self.notificationViewConstraints ?: @[]];
        self.notificationViewConstraints=nil;
        if (self.notificationView.superview) [self.notificationView removeFromSuperview];
        self.layoutContainer=nil;
        self.layoutConstraintsInstalled=NO;
        return;
    }
    UIView *view=self.notificationView ?: self.nativeLeadingView;
    UIView *container=view.superview;
    if (!view || !container) return;
    // The host callback may already have overwritten layoutContainer. Check the
    // actual active constraint endpoints, including same-host remove/re-add.
    NSArray<NSLayoutConstraint *> *old=self.notificationViewConstraints;
    BOOL valid=old.count==4 && self.layoutContainer==container;
    for (NSLayoutConstraint *constraint in old) {
        if (!constraint.active || constraint.firstItem!=view || constraint.secondItem!=container) {
            valid=NO;
            break;
        }
    }
    if (valid) return;
    [NSLayoutConstraint deactivateConstraints:old ?: @[]];
    self.notificationViewConstraints=nil;
    self.layoutContainer=container;
    self.layoutConstraintsInstalled=YES;
    view.translatesAutoresizingMaskIntoConstraints=NO;
    CGFloat vertical=self.style==1 ? 6.0 : 5.0;
    CGFloat horizontal=self.style==2 ? 10.0 : 15.0;
    self.notificationViewConstraints=@[
        [view.topAnchor constraintEqualToAnchor:container.topAnchor constant:vertical], //1c3a0
        [view.leadingAnchor constraintEqualToAnchor:container.leadingAnchor constant:horizontal], //1c3e8
        [view.trailingAnchor constraintEqualToAnchor:container.trailingAnchor constant:-horizontal], //1c430
        [view.bottomAnchor constraintEqualToAnchor:container.bottomAnchor constant:self.style==1 ? -6.0 : -5.0] //1c48c
    ];
    [NSLayoutConstraint activateConstraints:self.notificationViewConstraints];
}
// 1c7e4..1ce10. Does not steal an already-attached view from another superview.
- (void)layoutHostContainerViewWillLayoutSubviews:(id)host {
    if ([self.notificationView isResidentLayout]) {
        [self updateLayoutConstraintsForResidentState];
        return;
    }
    UIView *view=self.notificationView ?: self.nativeLeadingView;
    if (!host || !view) return;
    if (!view.superview) [host addSubview:view];
    UIView *container=view.superview ?: host;
    if (!self.layoutConstraintsInstalled || self.layoutContainer!=container) {
        self.layoutContainer=container;
        self.layoutConstraintsInstalled=YES;
        view.translatesAutoresizingMaskIntoConstraints=NO;
    }
    [self updateLayoutConstraintsForResidentState];
}
// 1ce10..1d3e8. maximumOutsets is ignored in the original. Mode1 resident
// returns suggested unchanged; normal compact preserves its suggested sides.
- (NSDirectionalEdgeInsets)preferredEdgeOutsetsForLayoutMode:(long long)mode suggestedOutsets:(NSDirectionalEdgeInsets)suggested maximumOutsets:(NSDirectionalEdgeInsets)maximum {
    if ([self.notificationView isResidentLayout]) {
        if (mode==1) return suggested;
        return NSDirectionalEdgeInsetsMake(0,-38,0,-38);
    }
    if (self.style==1) return NSDirectionalEdgeInsetsMake(-2,suggested.leading,-49,suggested.trailing);
    if (self.style==2) return NSDirectionalEdgeInsetsMake(-2,-75,-20,-75);
    return NSDirectionalEdgeInsetsMake(-2,-120,-33,-120);
}
// These are real tiny policies, not placeholders: 1d3e8 mov w0,1;ret.
- (BOOL)isInteractiveDismissalEnabled { return YES; }
- (BOOL)isMinimalPresentationPossible { //1d3f0..1d46c
    return [self.notificationView isResidentLayout] && self.runtimeMinimalView!=nil;
}
@end
