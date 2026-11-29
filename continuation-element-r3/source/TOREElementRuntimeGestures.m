#import "DIMiniElement.h"

/* Original arm64e 0x20694..0x20fdc. Only diagnostic sampling/NSLog omitted.
 * This is Element's HOST recognizer, not the notification view's recognizer:
 * cancelsTouchesInView is YES and simultaneous recognition is NO here.
 */
@implementation NIIslandElement (TORERuntimeGestures)
- (void)installRuntimeLongPressOnHostView:(id)view { // 0x20694..0x20ae0
    if (![self isResidentLayout]) {
        if (!view || !_miniResidentLayoutManuallyExpanded) return;
    } else if (!view) {
        return;
    }
    if (_miniRuntimeInteractionHost == view && _miniRuntimeLongPressGestureRecognizer) return;
    [self removeRuntimeLongPress];
    UILongPressGestureRecognizer *recognizer = [[UILongPressGestureRecognizer alloc]
        initWithTarget:self action:@selector(handleRuntimeLongPress:)];
    recognizer.minimumPressDuration = 0.55; // original double at 0xffcd8
    recognizer.allowableMovement = 30.0;
    recognizer.cancelsTouchesInView = YES;
    recognizer.delaysTouchesBegan = NO;
    recognizer.delegate = self;
    [(UIView *)view addGestureRecognizer:recognizer];
    _miniRuntimeInteractionHost = view; // original objc_storeWeak
    _miniRuntimeLongPressGestureRecognizer = recognizer;
}
- (void)removeRuntimeLongPress { // 0x20ae0..0x20d38
    if (_miniRuntimeLongPressGestureRecognizer.view) {
        [_miniRuntimeLongPressGestureRecognizer.view removeGestureRecognizer:_miniRuntimeLongPressGestureRecognizer];
    }
    _miniRuntimeLongPressGestureRecognizer = nil;
    _miniRuntimeInteractionHost = nil;
}
- (void)handleRuntimeLongPress:(id)gesture { // 0x20d38..0x20fd4
    if ([(UIGestureRecognizer *)gesture state] != UIGestureRecognizerStateBegan) return;
    if (![self isResidentLayout] && !_miniResidentLayoutManuallyExpanded) return;
    [self handleIslandInteraction:2];
}
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)recognizer
    shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)other { // 0x20fd4..0x20fdc
    (void)recognizer;
    (void)other;
    return NO; // original literal mov w0,#0; ret
}
@end
