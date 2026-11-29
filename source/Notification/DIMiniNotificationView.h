#import <UIKit/UIKit.h>

// Recovered metadata storage is preserved below; NI-only repair state is marked.
@interface NINotificationView : UIView <UIGestureRecognizerDelegate> {
@protected
    long long _style;
    UIImageView *_iconView;
    UILabel *_timeLabel;
    UILabel *_appNameLabel;
    UILabel *_titleLabel;
    UILabel *_messageLabel;
    UILabel *_scrollLabel;
    UIScrollView *_scrollView;
    BOOL _scrollAnimationStarted;
    BOOL _scrollAnimationPending;
    BOOL _didLogFirstLayout;
    void (^_interactionHandler)(long long interaction);
    UITapGestureRecognizer *_tapGestureRecognizer;
    UILongPressGestureRecognizer *_longPressGestureRecognizer;
    UIPanGestureRecognizer *_panGestureRecognizer;
    BOOL _gestureActionDelivered;
    BOOL _residentLayout;
    BOOL _niPreparingPresentation; // Standalone first-frame reentrancy guard.
}
// Explicit spelling of the actually implemented getter selector.
@property (readonly, nonatomic, getter=isResidentLayout) BOOL residentLayout;
- (id)initWithStyle:(long long)style icon:(id)icon appName:(id)name time:(id)time title:(id)title message:(id)message;
- (void)setInteractionHandler:(void (^)(long long interaction))handler;
- (BOOL)isResidentLayout;
- (void)updateResidentCount:(long long)count;
- (void)updateIcon:(id)icon;
- (void)resetMessageScrollToStart;
// Standalone display fix: prepare owned content before aperture registration.
- (void)ni_prepareForPresentation;
- (void)setResidentLayout:(BOOL)layout count:(long long)count animated:(BOOL)animated;
- (void)installInteractionRecognizers;
- (void)deliverInteraction:(long long)interaction;
- (void)handleTapGesture:(id)gesture;
- (void)handleLongPressGesture:(id)gesture;
- (void)handlePanGesture:(id)gesture;
- (BOOL)gestureRecognizer:(id)recognizer shouldReceiveTouch:(id)touch;
- (BOOL)gestureRecognizer:(id)recognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(id)other;
- (CGSize)intrinsicContentSize;
- (void)buildStandardLayoutWithMessage:(id)message;
- (void)buildCompactLayoutWithMessage:(id)message;
- (void)buildMiniLayoutWithMessage:(id)message;
- (void)installLargeIconConstraints;
- (void)installHeaderConstraints;
- (void)layoutSubviews;
@end
