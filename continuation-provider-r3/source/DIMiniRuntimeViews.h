#pragma once
#import <UIKit/UIKit.h>
// Original shared image helper 0x17f18..0x180ec (renamed, not a new behavior).
FOUNDATION_EXPORT UIImage *TOREProviderRuntimeIcon(UIImage *image);

@interface DIMiniRuntimeLeadingView : UIView {
    UIImageView *_iconView;
    void (^_interactionHandler)(long long);
    UITapGestureRecognizer *_tapGestureRecognizer;
    UILongPressGestureRecognizer *_longPressGestureRecognizer;
}
- (id)initWithIcon:(id)icon;
- (void)setInteractionHandler:(void (^)(long long))handler;
- (void)handleResidentTap:(id)tap;
- (void)handleResidentLongPress:(id)press;
- (BOOL)gestureRecognizer:(id)recognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(id)other;
- (void)updateIcon:(id)icon;
- (CGSize)intrinsicContentSize;
@end

@interface DIMiniRuntimeTrailingView : UIView {
    UILabel *_countLabel;
    UILabel *_messageLabel;
    void (^_interactionHandler)(long long);
    UITapGestureRecognizer *_tapGestureRecognizer;
    UILongPressGestureRecognizer *_longPressGestureRecognizer;
}
- (id)init;
- (void)updateCount:(long long)count;
- (void)setInteractionHandler:(void (^)(long long))handler;
- (void)handleResidentTap:(id)tap;
- (void)handleResidentLongPress:(id)press;
- (BOOL)gestureRecognizer:(id)recognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(id)other;
- (CGSize)intrinsicContentSize;
@end
