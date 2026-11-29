#import <UIKit/UIKit.h>

// Original helper 0x235b4..0x23a04, complete business body.
// Reuses actual superview if already attached; does not forcibly reparent.
void TOREElementNativeLayout(UIView *leading, UIView *host, long long style,
                             BOOL *installed, UIView *__strong *storedContainer) {
    if (!leading || !host) return;
    if (!leading.superview) [host addSubview:leading];
    UIView *container = leading.superview ?: host;
    if (installed) {
        if (storedContainer && *installed && *storedContainer == container) return;
        *installed = YES;
    }
    if (storedContainer) *storedContainer = container;
    leading.translatesAutoresizingMaskIntoConstraints = NO;
    double side = style == 2 ? 10.0 : 15.0;
    double top = style == 1 ? 6.0 : 5.0;
    double bottom = style == 1 ? -6.0 : -5.0;
    [NSLayoutConstraint activateConstraints:@[
        [leading.topAnchor constraintEqualToAnchor:container.topAnchor constant:top],
        [leading.leadingAnchor constraintEqualToAnchor:container.leadingAnchor constant:side],
        [leading.trailingAnchor constraintEqualToAnchor:container.trailingAnchor constant:-side],
        [leading.bottomAnchor constraintEqualToAnchor:container.bottomAnchor constant:bottom]
    ]];
}
