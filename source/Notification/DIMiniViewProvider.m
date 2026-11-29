#import "DIMiniViewProvider.h"

NSString * const DIMiniConfirmedClientIdentifier = @"com.local.trollopenisland.notificationisland.client"; // CFString 0x1308b0
NSString * const DIMiniConfirmedLeadingAccessibilityIdentifier = @"MiniIsland.notification.resident.leading";
NSString * const DIMiniConfirmedTrailingAccessibilityIdentifier = @"MiniIsland.notification.resident.trailing";

// 0x1351c: diagnostic formatting only; non-UIView values are described as <nil>.
NSString *TOREViewDescription(id object) {
    if (![object isKindOfClass:UIView.class]) return @"<nil>";
    UIView *view = object;
    NSString *className = NSStringFromClass([object class]);
    NSString *frame = NSStringFromCGRect(view.frame);
    NSString *bounds = NSStringFromCGRect(view.bounds);
    CGFloat alpha = view.alpha;
    BOOL hidden = view.hidden, user = view.userInteractionEnabled;
    UIView *superviewForPresence = view.superview;
    NSString *superClass = superviewForPresence ? NSStringFromClass([view.superview class]) : @"<nil>";
    return [NSString stringWithFormat:@"%@(%p) frame=%@ bounds=%@ alpha=%.2f hidden=%d user=%d super=%@ gestures=%lu",
            className, (__bridge void *)object, frame, bounds, (double)alpha,
            (int)hidden, (int)user, superClass, (unsigned long)view.gestureRecognizers.count];
}

// 0x13408. This standalone source has a module-local diagnostic sequence;
// it is not the original dylib-wide counter at VA 0x1547b0.
void TOREProviderDiagnostic(NSString *event, NSDictionary *fields) {
    static NSUInteger sequence;
    NSUInteger current = ++sequence; // Original increment is likewise non-atomic.
    NSDate *date = [NSDate date];
    NSTimeInterval timestamp = date.timeIntervalSince1970;
    BOOL mainThread = NSThread.isMainThread;
    NSLog(@"[MiniIslandDiag #%lu t=%.3f main=%d] %@ %@", (unsigned long)current,
          timestamp, (int)mainThread, event ?: @"<unknown>", fields ?: @{});
}

@implementation NIIdentifier
@synthesize clientIdentifier = _clientIdentifier, elementIdentifier = _elementIdentifier;
// 0x12edc, copy ownership also confirmed by the setters at 0x12fac and 0x12fbc.
- (instancetype)initWithElementIdentifier:(NSString *)identifier {
    if ((self = [super init])) {
        _clientIdentifier = [DIMiniConfirmedClientIdentifier copy];
        _elementIdentifier = [identifier copy];
    }
    return self;
}
// 0x12fa4..0x12fc4: synthesized nonatomic copy accessors and ARC cleanup.
@end

@implementation NIViewProvider
@synthesize element = _element, contentContainer = _contentContainer, view = _view;
// 0x13008: super init followed by a strong-store into the view ivar.
- (instancetype)initWithView:(UIView *)view {
    if ((self = [super init])) _view = view;
    return self;
}
// 0x13098.
- (id)providedView { return _view; }

// 0x1309c..0x13408 is NOT a synthesized setter: it stores then builds a diagnostic.
// There is no view attachment, layout request, aperture registration or native action here.
- (void)setContentContainer:(id)container {
    _contentContainer = container; // 0x130e4..0x130ec
    NSString *providerText = [NSString stringWithFormat:@"%@(%p)",
                              NSStringFromClass([self class]), (__bridge void *)self];
    id elementForPresence = [self element];
    NSString *elementText = elementForPresence
        ? [NSString stringWithFormat:@"%p", (__bridge void *)[self element]] : @"<nil>";
    NSString *viewText = TOREViewDescription([self view]);
    NSString *containerText = container
        ? [NSString stringWithFormat:@"%@(%p)", NSStringFromClass([container class]),
                                     (__bridge void *)container] : @"<nil>";
    TOREProviderDiagnostic(@"viewProvider.setContentContainer", @{
        @"provider": providerText, @"element": elementText,
        @"view": viewText, @"container": containerText
    });
}
// 0x137ac..0x1384c: weak element, strong view/container getters and ARC cleanup.
@end
