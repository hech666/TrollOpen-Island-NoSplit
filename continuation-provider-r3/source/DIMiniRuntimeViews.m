#import "DIMiniRuntimeViews.h"
#import <QuartzCore/QuartzCore.h>
#import <math.h>

// 17f18..180ec. Drawing is reconstructed source, not execution of the Mach-O.
UIImage *TOREProviderRuntimeIcon(UIImage *image) {
    if (!image) return nil;
    CGSize s=image.size;
    if (s.width<=24.0 && s.height<=24.0) return image;
    CGFloat dw=s.width<1.0 ? 1.0 : s.width;
    CGFloat dh=s.height<1.0 ? 1.0 : s.height;
    CGFloat a=24.0/dw, b=24.0/dh;
    CGFloat factor=a<b ? a : b;
    CGFloat originalScale=image.scale;
    CGFloat scale=originalScale>0 ? image.scale : [UIScreen mainScreen].scale;
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(24,24),NO,scale);
    CGFloat w=fmax(floor(s.width*factor),1.0);
    CGFloat h=fmax(floor(s.height*factor),1.0);
    [image drawInRect:CGRectMake((24-w)*0.5,(24-h)*0.5,w,h)];
    UIImage *result=UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return result ?: image;
}

@implementation DIMiniRuntimeLeadingView
// 17a88..17f18. Initial/intrinsic size is 185 x 36.3, not the icon's size.
- (id)initWithIcon:(id)icon {
    self=[super initWithFrame:CGRectMake(0,0,185.0,36.3)];
    if (self) {
        self.backgroundColor=[UIColor clearColor];
        self.opaque=NO; self.userInteractionEnabled=NO; self.clipsToBounds=NO;
        self.accessibilityIdentifier=@"MiniIsland.notification.resident.leading";
        _iconView=[[UIImageView alloc] initWithImage:TOREProviderRuntimeIcon(icon)];
        _iconView.translatesAutoresizingMaskIntoConstraints=NO;
        _iconView.contentMode=UIViewContentModeScaleAspectFit;
        _iconView.layer.cornerRadius=8.0;
        _iconView.clipsToBounds=YES;
        [self addSubview:_iconView];
        [NSLayoutConstraint activateConstraints:@[
            [_iconView.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:8.0], //17c84
            [_iconView.centerYAnchor constraintEqualToAnchor:self.centerYAnchor], //17cc8
            [_iconView.widthAnchor constraintEqualToConstant:24.0], //17cf4
            [_iconView.heightAnchor constraintEqualToConstant:24.0] //17d20
        ]];
    }
    return self;
}
// 180ec..18408, diagnostics omitted. No delegate setter exists in this IMP.
- (void)setInteractionHandler:(void (^)(long long))handler {
    _interactionHandler=[handler copy];
    if (!_tapGestureRecognizer) {
        _tapGestureRecognizer=[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleResidentTap:)];
        [self addGestureRecognizer:_tapGestureRecognizer];
    }
    if (!_longPressGestureRecognizer) {
        _longPressGestureRecognizer=[[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(handleResidentLongPress:)];
        _longPressGestureRecognizer.minimumPressDuration=0.55;
        _longPressGestureRecognizer.allowableMovement=30.0;
        [self addGestureRecognizer:_longPressGestureRecognizer];
        [_tapGestureRecognizer requireGestureRecognizerToFail:_longPressGestureRecognizer];
    }
    _tapGestureRecognizer.cancelsTouchesInView=NO;
    _longPressGestureRecognizer.cancelsTouchesInView=NO;
    self.userInteractionEnabled=_interactionHandler!=nil;
}
- (void)handleResidentTap:(id)tap { //18408..18590, state3 -> action1
    if ([(UIGestureRecognizer *)tap state]==UIGestureRecognizerStateEnded && _interactionHandler) _interactionHandler(1);
}
- (void)handleResidentLongPress:(id)press { //18590..18770, state1 -> action2
    if ([(UIGestureRecognizer *)press state]==UIGestureRecognizerStateBegan && _interactionHandler) _interactionHandler(2);
}
- (BOOL)gestureRecognizer:(id)recognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(id)other { //18770
    return recognizer==_tapGestureRecognizer || other==_tapGestureRecognizer || recognizer==_longPressGestureRecognizer || other==_longPressGestureRecognizer;
}
- (void)updateIcon:(id)icon { _iconView.image=TOREProviderRuntimeIcon(icon); } //187b4
- (CGSize)intrinsicContentSize { return CGSizeMake(185.0,36.3); } //18828
@end

@implementation DIMiniRuntimeTrailingView
// 188b8..19148. Literal labels and vertical split are preserved, not redesigned.
- (id)init {
    self=[super initWithFrame:CGRectMake(0,5.0,38.0,26.0)];
    if (self) {
        self.backgroundColor=[UIColor clearColor];
        self.opaque=NO; self.userInteractionEnabled=NO; self.clipsToBounds=NO;
        self.accessibilityIdentifier=@"MiniIsland.notification.resident.trailing";
        _countLabel=[UILabel new];
        _countLabel.translatesAutoresizingMaskIntoConstraints=NO;
        _countLabel.textColor=[UIColor whiteColor];
        _countLabel.font=[UIFont boldSystemFontOfSize:13.0];
        _countLabel.textAlignment=NSTextAlignmentCenter;
        _countLabel.numberOfLines=1;
        _countLabel.adjustsFontSizeToFitWidth=YES;
        _countLabel.minimumScaleFactor=0.65;
        _messageLabel=[UILabel new];
        _messageLabel.translatesAutoresizingMaskIntoConstraints=NO;
        id languages=[[NSUserDefaults standardUserDefaults] objectForKey:@"AppleLanguages"];
        id first=[languages isKindOfClass:[NSArray class]] ? [languages firstObject] : nil;
        // Original 263cc accepts only a nonempty NSString, otherwise nil.
        NSString *language=([first isKindOfClass:[NSString class]] && [first length]) ? first : nil;
        _messageLabel.text=[language hasPrefix:@"zh"] ? @"消息" : @"Msg";
        _messageLabel.textColor=[UIColor lightGrayColor];
        _messageLabel.font=[UIFont boldSystemFontOfSize:10.0];
        _messageLabel.textAlignment=NSTextAlignmentCenter;
        _messageLabel.numberOfLines=1;
        _messageLabel.adjustsFontSizeToFitWidth=YES;
        _messageLabel.minimumScaleFactor=0.65;
        [self addSubview:_countLabel];
        [self addSubview:_messageLabel];
        [NSLayoutConstraint activateConstraints:@[
            [_countLabel.topAnchor constraintEqualToAnchor:self.topAnchor], //18c94
            [_countLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-8.0], //18cdc
            [_countLabel.widthAnchor constraintEqualToConstant:25.0], //18d08
            [_countLabel.bottomAnchor constraintEqualToAnchor:_messageLabel.topAnchor], //18d4c
            [_messageLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-8.0], //18d98
            [_messageLabel.widthAnchor constraintEqualToConstant:25.0], //18dc8
            [_messageLabel.bottomAnchor constraintEqualToAnchor:self.bottomAnchor] //18e0c
        ]];
        [self updateCount:1];
    }
    return self;
}
// 19148..19218. Count <=1 clamps to1, never0. Accessibility is on countLabel.
- (void)updateCount:(long long)count {
    _countLabel.text=[NSString stringWithFormat:@"%ld",(long)(count>1 ? count : 1)];
    _countLabel.accessibilityValue=_countLabel.text;
    [self setNeedsLayout];
}
// 19218..19534. Same business sequence as leading, different original ivars.
- (void)setInteractionHandler:(void (^)(long long))handler {
    _interactionHandler=[handler copy];
    if (!_tapGestureRecognizer) {
        _tapGestureRecognizer=[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleResidentTap:)];
        [self addGestureRecognizer:_tapGestureRecognizer];
    }
    if (!_longPressGestureRecognizer) {
        _longPressGestureRecognizer=[[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(handleResidentLongPress:)];
        _longPressGestureRecognizer.minimumPressDuration=0.55;
        _longPressGestureRecognizer.allowableMovement=30.0;
        [self addGestureRecognizer:_longPressGestureRecognizer];
        [_tapGestureRecognizer requireGestureRecognizerToFail:_longPressGestureRecognizer];
    }
    _tapGestureRecognizer.cancelsTouchesInView=NO;
    _longPressGestureRecognizer.cancelsTouchesInView=NO;
    self.userInteractionEnabled=_interactionHandler!=nil;
}
- (void)handleResidentTap:(id)tap { //19534..196bc
    if ([(UIGestureRecognizer *)tap state]==UIGestureRecognizerStateEnded && _interactionHandler) _interactionHandler(1);
}
- (void)handleResidentLongPress:(id)press { //196bc..1989c
    if ([(UIGestureRecognizer *)press state]==UIGestureRecognizerStateBegan && _interactionHandler) _interactionHandler(2);
}
- (BOOL)gestureRecognizer:(id)recognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(id)other { //1989c
    return recognizer==_tapGestureRecognizer || other==_tapGestureRecognizer || recognizer==_longPressGestureRecognizer || other==_longPressGestureRecognizer;
}
- (CGSize)intrinsicContentSize { return CGSizeMake(38.0,26.0); } //198e0
@end
