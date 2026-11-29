#import "DIMiniNotificationView.h"
#import <QuartzCore/QuartzCore.h>
#include "TOREIslandPanPredicate.h"
#import <float.h>
#import <math.h>
#import <dispatch/dispatch.h>

// Address-named reconstruction dependencies, intentionally declarations only.
// Integrator may share the parent's recovered diagnostics; do not replace with no-ops.
#import "TOREIslandDiagnostics.h"

// Only prepare this notification's owned subtree, never a system window or
// capture surface. Do not flush the process-wide Core Animation transaction.
static void NIPrepareNotificationLayerTree(UIView *view) {
    // Images already have their layer contents; force only owned text leaves.
    if ([view isKindOfClass:UILabel.class]) {
        [view setNeedsDisplay];
        [view.layer displayIfNeeded];
    }
    for (UIView *child in view.subviews) NIPrepareNotificationLayerTree(child);
}

@implementation NINotificationView
@dynamic residentLayout;

// 0x1384c..0x13ea0; normal path ends at 0x13e18; remainder is ARC EH cleanup.
- (id)initWithStyle:(long long)style icon:(id)icon appName:(id)name time:(id)time title:(id)title message:(id)message {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _style = style;
        self.clipsToBounds = YES;
        self.backgroundColor = [UIColor clearColor];
        self.userInteractionEnabled = YES;
        self.isAccessibilityElement = YES;
        self.accessibilityIdentifier = @"MiniIsland.notification";
        self.accessibilityLabel = [title length] ? title : @"通知";
        self.accessibilityHint = @"点击打开通知，长按分屏，下拉显示快捷回复";
        _iconView = [[UIImageView alloc] initWithImage:icon];
        _iconView.translatesAutoresizingMaskIntoConstraints = NO;
        _iconView.contentMode = UIViewContentModeScaleAspectFit;
        _iconView.layer.cornerRadius = style == 2 ? 5.0 : 8.0;
        _iconView.clipsToBounds = YES;
        [self addSubview:_iconView];

        _timeLabel = [UILabel new];
        _timeLabel.text = [time length] ? time : @"--:--";
        _timeLabel.textColor = [UIColor lightGrayColor];
        CGFloat smallFontSize = style == 2 ? 10.0 : 11.0;
        _timeLabel.font = [UIFont boldSystemFontOfSize:smallFontSize];
        _timeLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _timeLabel.textAlignment = NSTextAlignmentRight;
        _timeLabel.numberOfLines = 1;
        _timeLabel.lineBreakMode = NSLineBreakByTruncatingTail;

        _appNameLabel = [UILabel new];
        _appNameLabel.text = [name length] ? name : @"通知";
        _appNameLabel.textColor = [UIColor lightGrayColor];
        _appNameLabel.font = [UIFont systemFontOfSize:smallFontSize];
        _appNameLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _appNameLabel.textAlignment = NSTextAlignmentLeft;
        _appNameLabel.numberOfLines = 1;
        _appNameLabel.lineBreakMode = NSLineBreakByTruncatingTail;

        _titleLabel = [UILabel new];
        _titleLabel.text = [title length] ? title : @"通知";
        _titleLabel.textColor = [UIColor whiteColor];
        _titleLabel.font = [UIFont boldSystemFontOfSize:12.0];
        _titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _titleLabel.numberOfLines = 1;
        _titleLabel.lineBreakMode = NSLineBreakByTruncatingTail;
        id body = [message length] ? message : @" ";
        if (_style == 1) [self buildCompactLayoutWithMessage:body];
        else if (_style == 0) [self buildStandardLayoutWithMessage:body];
        else [self buildMiniLayoutWithMessage:body];
        [self installInteractionRecognizers]; // original call; intentionally no guessed body here
    }
    return self;
}

// Pre-layout at the provider's real intrinsic size, before registerElement: can
// animate the aperture shell. Labels must not wait for the delayed marquee to
// cause their first display. This does not disable or detect screen recording.
- (void)ni_prepareForPresentation {
    if (_niPreparingPresentation || [self isResidentLayout] || CGRectIsEmpty(self.bounds)) return;
    _niPreparingPresentation = YES;
    [UIView performWithoutAnimation:^{
        [CATransaction begin];
        [CATransaction setDisableActions:YES];
        [self setNeedsLayout];
        [self layoutIfNeeded];
        NIPrepareNotificationLayerTree(self);
        [CATransaction commit];
    }];
    _niPreparingPresentation = NO;
}
- (void)didMoveToWindow {
    [super didMoveToWindow];
    if (self.window) [self ni_prepareForPresentation];
}

// 0x151c0..0x1521c. Unknown styles differ from init dispatch: default size is standard.
- (CGSize)intrinsicContentSize {
    if (_style == 1) return CGSizeMake(300.0, 76.0);
    if (_style == 2) return CGSizeMake(220.0, 42.0);
    return CGSizeMake(360.0, 64.0);
}

// 0x1521c..0x15988. Eight local constraints in this exact order.
- (void)buildStandardLayoutWithMessage:(id)message {
    _scrollView = [UIScrollView new];
    _scrollView.translatesAutoresizingMaskIntoConstraints = NO;
    _scrollView.showsHorizontalScrollIndicator = NO;
    _scrollView.clipsToBounds = YES;
    _scrollView.bounces = NO;
    _scrollView.alwaysBounceHorizontal = NO;
    _scrollView.contentInset = UIEdgeInsetsZero;
    _scrollView.scrollIndicatorInsets = UIEdgeInsetsZero;
    _scrollLabel = [UILabel new];
    _scrollLabel.text = [message stringByReplacingOccurrencesOfString:@"\n" withString:@" "];
    _scrollLabel.textColor = [UIColor whiteColor];
    _scrollLabel.font = [UIFont systemFontOfSize:12.0];
    _scrollLabel.textAlignment = NSTextAlignmentLeft;
    _scrollLabel.numberOfLines = 1;
    _scrollLabel.lineBreakMode = NSLineBreakByClipping;
    [_scrollView addSubview:_scrollLabel];
    [self addSubview:_timeLabel];
    [self addSubview:_appNameLabel];
    [self addSubview:_titleLabel];
    [self addSubview:_scrollView];
    [self installLargeIconConstraints];
    [self installHeaderConstraints];
    [NSLayoutConstraint activateConstraints:@[
        [_titleLabel.leadingAnchor constraintEqualToAnchor:_iconView.trailingAnchor constant:10.0], // 15484
        [_titleLabel.topAnchor constraintEqualToAnchor:_appNameLabel.bottomAnchor constant:15.0], // 154cc
        [_titleLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-10.0], // 15514
        [_titleLabel.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-15.0], // 1555c
        [_scrollView.leadingAnchor constraintEqualToAnchor:_iconView.trailingAnchor constant:10.0], // 155a4
        [_scrollView.topAnchor constraintEqualToAnchor:_titleLabel.bottomAnchor constant:-1.0], // 155ec
        [_scrollView.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-10.0], // 15634
        [_scrollView.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:1.0] // 1567c
    ]];
}

// 0x15988..0x16064. Font 14, seven constraints; NO title.bottom constraint.
- (void)buildCompactLayoutWithMessage:(id)message {
    _scrollView = [UIScrollView new];
    _scrollView.translatesAutoresizingMaskIntoConstraints = NO;
    _scrollView.showsHorizontalScrollIndicator = NO;
    _scrollView.clipsToBounds = YES;
    _scrollView.bounces = NO;
    _scrollView.alwaysBounceHorizontal = NO;
    _scrollView.contentInset = UIEdgeInsetsZero;
    _scrollView.scrollIndicatorInsets = UIEdgeInsetsZero;
    _scrollLabel = [UILabel new];
    _scrollLabel.text = [message stringByReplacingOccurrencesOfString:@"\n" withString:@" "];
    _scrollLabel.textColor = [UIColor whiteColor];
    _scrollLabel.font = [UIFont systemFontOfSize:14.0];
    _scrollLabel.textAlignment = NSTextAlignmentLeft;
    _scrollLabel.numberOfLines = 1;
    _scrollLabel.lineBreakMode = NSLineBreakByClipping;
    [_scrollView addSubview:_scrollLabel];
    [self addSubview:_timeLabel];
    [self addSubview:_appNameLabel];
    [self addSubview:_titleLabel];
    [self addSubview:_scrollView];
    [self installLargeIconConstraints];
    [self installHeaderConstraints];
    [NSLayoutConstraint activateConstraints:@[
        [_titleLabel.leadingAnchor constraintEqualToAnchor:_iconView.trailingAnchor constant:10.0], // 15bf0
        [_titleLabel.topAnchor constraintEqualToAnchor:_appNameLabel.bottomAnchor constant:15.0], // 15c38
        [_titleLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-10.0], // 15c80
        [_scrollView.leadingAnchor constraintEqualToAnchor:_iconView.trailingAnchor constant:10.0], // 15cc8
        [_scrollView.topAnchor constraintEqualToAnchor:_titleLabel.bottomAnchor constant:-1.0], // 15d10
        [_scrollView.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-10.0], // 15d58
        [_scrollView.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:1.0] // 15da0
    ]];
}

// 0x16064..0x16bf4. Mini does not add titleLabel and does not call either helper.
- (void)buildMiniLayoutWithMessage:(id)message {
    _scrollView = [UIScrollView new];
    _scrollView.translatesAutoresizingMaskIntoConstraints = NO;
    _scrollView.showsHorizontalScrollIndicator = NO;
    _scrollView.clipsToBounds = YES;
    _scrollView.bounces = NO;
    _scrollView.alwaysBounceHorizontal = NO;
    _scrollView.contentInset = UIEdgeInsetsZero;
    _scrollView.scrollIndicatorInsets = UIEdgeInsetsZero;
    _scrollLabel = [UILabel new];
    _scrollLabel.text = [message stringByReplacingOccurrencesOfString:@"\n" withString:@" "];
    _scrollLabel.textColor = [UIColor whiteColor];
    _scrollLabel.font = [UIFont systemFontOfSize:12.0];
    _scrollLabel.textAlignment = NSTextAlignmentLeft;
    _scrollLabel.numberOfLines = 1;
    _scrollLabel.lineBreakMode = NSLineBreakByClipping;
    [_scrollView addSubview:_scrollLabel];
    [self addSubview:_timeLabel];
    [self addSubview:_appNameLabel];
    [self addSubview:_scrollView];
    [NSLayoutConstraint activateConstraints:@[
        [_iconView.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:2.0], // 162a4
        [_iconView.centerYAnchor constraintEqualToAnchor:self.centerYAnchor], // 162e8
        [_iconView.widthAnchor constraintEqualToConstant:20.0], // 16314
        [_iconView.heightAnchor constraintEqualToAnchor:_iconView.widthAnchor], // 16358
        [_scrollView.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:30.0], // 163a0
        [_scrollView.topAnchor constraintEqualToAnchor:_iconView.bottomAnchor], // 163e4
        [_scrollView.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-7.0], // 1642c
        [_scrollView.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:1.0], // 16474
        [_appNameLabel.leadingAnchor constraintEqualToAnchor:_iconView.trailingAnchor constant:7.0], // 164bc
        [_appNameLabel.topAnchor constraintEqualToAnchor:self.topAnchor constant:6.0], // 16504
        [_appNameLabel.bottomAnchor constraintEqualToAnchor:self.topAnchor constant:18.0], // 1654c
        [_appNameLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-180.0], // 16598
        [_timeLabel.leadingAnchor constraintEqualToAnchor:_appNameLabel.trailingAnchor constant:63.0], // 165e4
        [_timeLabel.topAnchor constraintEqualToAnchor:_appNameLabel.topAnchor constant:-6.0], // 1662c
        [_timeLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-5.0], // 16678
        [_timeLabel.bottomAnchor constraintEqualToAnchor:self.topAnchor constant:18.0] // 166c0
    ]];
}

// 0x16bf4..0x16ed4, four constraints. 0x4047000000000000 is 46.0, not 48.
- (void)installLargeIconConstraints {
    [NSLayoutConstraint activateConstraints:@[
        [_iconView.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:2.0], // 16c74
        [_iconView.centerYAnchor constraintEqualToAnchor:self.centerYAnchor], // 16cb8
        [_iconView.widthAnchor constraintEqualToConstant:46.0], // 16ce8
        [_iconView.heightAnchor constraintEqualToAnchor:_iconView.widthAnchor] // 16d2c
    ]];
}

// 0x16ed4..0x17448. Unusual -180/63 are literal pool values, not approximations.
- (void)installHeaderConstraints {
    [NSLayoutConstraint activateConstraints:@[
        [_appNameLabel.leadingAnchor constraintEqualToAnchor:_iconView.trailingAnchor constant:10.0], // 16f60
        [_appNameLabel.topAnchor constraintEqualToAnchor:self.topAnchor constant:4.0], // 16fa8
        [_appNameLabel.bottomAnchor constraintEqualToAnchor:self.topAnchor constant:18.0], // 16ff0
        [_appNameLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-180.0], // 1703c
        [_timeLabel.leadingAnchor constraintEqualToAnchor:_appNameLabel.trailingAnchor constant:63.0], // 17094
        [_timeLabel.topAnchor constraintEqualToAnchor:_appNameLabel.topAnchor], // 170d8
        [_timeLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-11.0], // 17120
        [_timeLabel.bottomAnchor constraintEqualToAnchor:self.topAnchor constant:18.0] // 17168
    ]];
}

// 0x13f14..0x13f28, 0x13f28..0x13f2c, 0x13f2c..0x13f40.
- (BOOL)isResidentLayout { return _residentLayout; }
- (void)updateResidentCount:(long long)count { } // Original is a single RET; no count badge.
- (void)updateIcon:(id)icon { [_iconView setImage:icon]; }

// 0x13f40..0x14010. The nil-scroll branch does not change either flag.
- (void)resetMessageScrollToStart {
    if (!_scrollView) return;
    [_scrollView.layer removeAllAnimations];
    [_scrollView setContentOffset:CGPointZero animated:NO];
    _scrollAnimationStarted = NO;
    _scrollAnimationPending = NO;
    [_scrollView setNeedsLayout];
    [self setNeedsLayout];
}

// 0x14010..0x14300, changes block 0x14300..0x14518.
// Count is diagnostic-only; resident mode fades every direct child, not a badge.
- (void)setResidentLayout:(BOOL)layout count:(long long)count animated:(BOOL)animated {
    TOREProviderDiagnostic(@"notificationView.setResidentLayout", @{
        @"view": TOREViewDescription(self), @"oldResident": @(_residentLayout),
        @"newResident": @(layout), @"count": @(count), @"animated": @(animated)
    });
    if (_residentLayout == layout) {
        TOREProviderDiagnostic(@"notificationView.setResidentLayout.noChange", nil);
        return;
    }
    _residentLayout = layout;
    void (^changes)(void) = ^{
        if (!layout) [self resetMessageScrollToStart]; // 14334..14340
        for (UIView *child in self.subviews) child.alpha = layout ? 0.0 : 1.0; // 143b0..143bc
        TOREProviderDiagnostic(@"notificationView.setResidentLayout.changesApplied", @{
            @"view": TOREViewDescription(self), @"resident": @(layout)
        });
        [self invalidateIntrinsicContentSize];
        [self setNeedsLayout];
    };
    if (animated) [UIView animateWithDuration:0.35 delay:0.0 options:(UIViewAnimationOptions)6 animations:changes completion:nil];
    else changes();
}

// 0x17448..0x17710; delayed weak block 0x17710..0x1794c;
// animation block 0x1794c..0x1796c; 1796c/17978 are weak capture copy/dispose.
- (void)layoutSubviews {
    [super layoutSubviews];
    if (!_didLogFirstLayout && self.window && CGRectGetWidth(self.bounds) > 1.0 && CGRectGetHeight(self.bounds) > 1.0) {
        _didLogFirstLayout = YES;
        NSLog(@"[NotificationIsland] notification view laid out: %@ bounds=%@ window=%@",
              self.accessibilityIdentifier, NSStringFromCGRect(self.bounds), self.window);
    }
    if (!_scrollView || !_scrollLabel) return;
    CGFloat height = fmax(CGRectGetHeight(_scrollView.bounds), 15.0);
    CGSize fitting = [_scrollLabel sizeThatFits:CGSizeMake(DBL_MAX, height)];
    _scrollLabel.frame = CGRectMake(0.0, 0.0, ceil(fitting.width) + 1.0, height);
    _scrollView.contentSize = CGSizeMake(CGRectGetWidth(_scrollLabel.frame), height);
    // The original sends these getters even though their results are unused here.
    (void)[_scrollView contentSize];
    (void)CGRectGetWidth(_scrollView.bounds);
    // Offscreen first-frame preparation must not start a visible animation.
    if (!self.window || [self isResidentLayout] || _scrollAnimationStarted) return;
    _scrollView.contentOffset = CGPointZero;
    if (_scrollAnimationStarted || _scrollAnimationPending || !(CGRectGetWidth(_scrollView.bounds) > 0.0)) return;
    _scrollAnimationPending = YES;
    __weak NINotificationView *weakSelf = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 250000000LL), dispatch_get_main_queue(), ^{
        NINotificationView *view = weakSelf;
        if (!view || !view->_scrollView || !view->_scrollLabel) return;
        view->_scrollAnimationPending = NO;
        if (!view.window || [view isResidentLayout]) return;
        CGFloat h = fmax(CGRectGetHeight(view->_scrollView.bounds), 15.0);
        CGSize s = [view->_scrollLabel sizeThatFits:CGSizeMake(DBL_MAX, h)];
        view->_scrollLabel.frame = CGRectMake(0.0, 0.0, ceil(s.width) + 1.0, h);
        view->_scrollView.contentSize = CGSizeMake(CGRectGetWidth(view->_scrollLabel.frame), h);
        CGFloat contentWidth = view->_scrollView.contentSize.width;
        CGFloat viewportWidth = CGRectGetWidth(view->_scrollView.bounds);
        [view->_scrollView setContentOffset:CGPointZero animated:NO];
        CGFloat distance = fmax(contentWidth - viewportWidth, 0.0);
        view->_scrollAnimationStarted = YES; // set even when distance <= 2
        if (!(distance > 2.0)) return;
        CGFloat duration = fmax(distance * 0.0625 > 10.0 ? 10.0 : distance * 0.0625, 3.5);
        UIViewAnimationOptions options = view->_style == 0 ? (UIViewAnimationOptions)0x1a : (UIViewAnimationOptions)0x30002;
        [UIView animateWithDuration:duration delay:0.75 options:options animations:^{
            view->_scrollView.contentOffset = CGPointMake(distance, 0.0);
        } completion:nil];
    });
}

// Interaction methods from 0x13ea0 and 0x14518..0x151c0.
// Diagnostic-only sampling from this group is intentionally omitted.


// 0x13ea0..0x13f14: copy is a real message send, not an invented property.
- (void)setInteractionHandler:(void (^)(long long interaction))handler {
    _interactionHandler = [handler copy];
}

// 0x14518..0x1475c. No "already installed" early return exists in the bytes.
- (void)installInteractionRecognizers {
    _tapGestureRecognizer = [[UITapGestureRecognizer alloc]
        initWithTarget:self action:@selector(handleTapGesture:)];
    _longPressGestureRecognizer = [[UILongPressGestureRecognizer alloc]
        initWithTarget:self action:@selector(handleLongPressGesture:)];
    _longPressGestureRecognizer.minimumPressDuration = 0.55; // [0xffcd8]
    _longPressGestureRecognizer.allowableMovement = 30.0;
    _panGestureRecognizer = [[UIPanGestureRecognizer alloc]
        initWithTarget:self action:@selector(handlePanGesture:)];
    _panGestureRecognizer.minimumNumberOfTouches = 1;
    _panGestureRecognizer.maximumNumberOfTouches = 1;

    for (UIGestureRecognizer *recognizer in @[
        _tapGestureRecognizer, _longPressGestureRecognizer, _panGestureRecognizer
    ]) {
        recognizer.delegate = self;
        recognizer.cancelsTouchesInView = NO;
        [self addGestureRecognizer:recognizer];
    }
}

// 0x1475c..0x14974. Flag is set BEFORE invoking; nil handler does not consume it.
- (void)deliverInteraction:(long long)interaction {
    if (_gestureActionDelivered || !_interactionHandler) {
        return;
    }
    _gestureActionDelivered = YES;
    // Direct synchronous ivar block invoke, one signed 64-bit argument.
    // No new block or local handler snapshot/capture is present in the original.
    _interactionHandler(interaction);
}

// Method 0x14974..0x14ae4; 0x14ae4..0x14b58 is a separate diagnostic helper.
- (void)handleTapGesture:(UITapGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateEnded) { // literal 3
        [self deliverInteraction:1];
    }
}

// 0x14b58..0x14cc8.
- (void)handleLongPressGesture:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) { // literal 1
        [self deliverInteraction:2];
    }
}

// 0x14cc8..0x14f7c. Diagnostic sampling omitted; business reads kept in order.
- (void)handlePanGesture:(UIPanGestureRecognizer *)gesture {
    if (gesture.state != UIGestureRecognizerStateBegan &&
        gesture.state != UIGestureRecognizerStateChanged) { // literals 1 / 2
        return;
    }
    CGPoint translation = [gesture translationInView:self];
    CGPoint velocity = [gesture velocityInView:self];
    if (TOREIslandPanPasses(translation.x, translation.y, velocity.y)) {
        [self deliverInteraction:3];
    }
}

// 0x14f7c..0x15114. YES is proved by 0x1509c (mov w0,#1), not a default.
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)recognizer
      shouldReceiveTouch:(UITouch *)touch {
    (void)recognizer; // Used only by the omitted diagnostic class-name field.
    if (touch.phase == UITouchPhaseBegan) { // literal 0 at 0x14fc8..0x14fdc
        _gestureActionDelivered = NO;
    }
    // No touch.view, UIControl test, ancestor walk or hitTest: call exists here.
    return YES;
}

// 0x15114..0x151c0. Either operand must be one of OUR three ivar identities.
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)recognizer
    shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)other {
    return recognizer == _tapGestureRecognizer
        || recognizer == _longPressGestureRecognizer
        || recognizer == _panGestureRecognizer
        || other == _tapGestureRecognizer
        || other == _longPressGestureRecognizer
        || other == _panGestureRecognizer;
}

@end
