#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
// Independent semantic reconstruction, not the original buildable project.
// Original ARM64E VAs and unresolved/native-policy boundaries are in LYRICS-REPORT.md.
@interface TOJBRLyricsWeakReference : NSObject
@property(nonatomic, weak, nullable) id value; // DILyricsWeakReference 0x32c90/32cbc/32cc8
@end

@interface TOJBRLyricsLabel : UIView {
@private
    UILabel *_textLabel;
    NSString *_Nullable _text;
    UIFont *_font;
    UIColor *_textColor;
    NSTextAlignment _textAlignment;
    float _scrollSpeed;
    BOOL _scrolltotrail, _isAnimating;
    double _animationDuration;
    CGSize _lastLayoutSize;
    NSString *_Nullable _lastLayoutText;
    UIFont *_Nullable _lastLayoutFont;
    float _lastLayoutScrollSpeed;
    BOOL _lastLayoutScrolltotrail, _hasLayoutSnapshot;
}
@property(nonatomic, copy, nullable) NSString *text;
@property(nonatomic, strong) UIFont *font;
@property(nonatomic, strong) UIColor *textColor;
@property(nonatomic) NSTextAlignment textAlignment;
@property(nonatomic) float scrollSpeed;
@property(nonatomic) BOOL scrolltotrail;
@property(nonatomic) BOOL isAnimating;
@property(nonatomic) double animationDuration; // Stored, but not used by recovered animation.
- (void)updateTextGeometryAndAnimation;
- (void)setText:(nullable NSString *)text animtype:(NSUInteger)type;
- (void)setScrollText:(nullable NSString *)text animtype:(NSUInteger)type;
- (void)setFadeText:(nullable NSString *)text;
- (void)scrollLabelIfNeeded:(nullable id)invocation;
@end

typedef struct {
    BOOL enabled;
    float scrollSpeed; // Runtime point/s, UI preference multiplied by 5.
    CGFloat fontSize, width, offsetY, height;
} TOJBRLyricsSettings;
FOUNDATION_EXPORT TOJBRLyricsSettings TOJBRLyricsReadSettings(void);
FOUNDATION_EXPORT CGRect TOJBRLyricsLabelFrame(CGRect hostBounds, TOJBRLyricsSettings s);
FOUNDATION_EXPORT UIEdgeInsets TOJBRLyricsOutsets(UIEdgeInsets original, TOJBRLyricsSettings s);
FOUNDATION_EXPORT NSString *_Nullable TOJBRLyricsExtract(id _Nullable value);
FOUNDATION_EXPORT NSString *_Nullable TOJBRLyricsFindDictionaryText(id _Nullable dictionary);

typedef NS_ENUM(NSUInteger, TOJBRLyricsEffect) {
    TOJBRLyricsNoEffect, TOJBRLyricsRefresh, TOJBRLyricsHide
};
// This callback is an explicit independent integration boundary, NOT recovered authorization.
// No callback => fail closed. No original policy/UDID checks are patched or reimplemented.
// "lyrics.payload" / "lyrics.poll" correspond to 0x34df0 action tags;
// "commit" abstracts the unresolved 0x7c928 + 0x7cd4c acceptance/length stage.
typedef BOOL (^TOJBRLyricsAuthorization)(NSString *operation, NSString *context,
                                      NSUInteger *maximumLength);
@interface TOJBRLyricsState : NSObject
@property(nonatomic, readonly, copy, nullable) NSString *text;
- (instancetype)initWithAuthorization:(nullable TOJBRLyricsAuthorization)authorization;
- (TOJBRLyricsEffect)consumeNotificationUserInfo:(nullable id)userInfo;
- (TOJBRLyricsEffect)consumeNowPlayingDictionary:(nullable id)dictionary;
@end

// Explicit host adapter. No constructor, MSHookMessageEx, native class substitution,
// protected selector resolver, original dylib loading, authorization or UDID bypass.
@interface TOJBRLyricsAdapter : NSObject
@property(nonatomic, readonly) TOJBRLyricsState *state;
@property(nonatomic, readonly) TOJBRLyricsLabel *label;
- (instancetype)initWithAuthorization:(nullable TOJBRLyricsAuthorization)authorization;
- (void)start; // Local lyrics/prefs notifications; MR polling only in a SpringBoard process.
- (void)stop;
// Host and identity are supplied by a separately authorized integration, not guessed.
- (void)bindHost:(nullable UIView *)host layoutMode:(NSInteger)mode nowPlaying:(BOOL)recognized;
- (void)refresh;
@end
NS_ASSUME_NONNULL_END
