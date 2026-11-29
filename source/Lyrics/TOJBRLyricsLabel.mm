#import "TOJBRLyrics.h"
#import <objc/message.h>
#include <float.h>
#include <math.h>

@implementation TOJBRLyricsWeakReference
@end

@implementation TOJBRLyricsLabel
@synthesize text=_text, font=_font, textColor=_textColor, textAlignment=_textAlignment;
@synthesize scrollSpeed=_scrollSpeed, scrolltotrail=_scrolltotrail;
@synthesize animationDuration=_animationDuration, isAnimating=_isAnimating;

// DILyricsDoubleScrollLabel initWithFrame: 0x32cd0
- (instancetype)initWithFrame:(CGRect)frame {
    if ((self=[super initWithFrame:frame])) {
        self.clipsToBounds=YES;
        _scrollSpeed=16.0f; _scrolltotrail=YES; _animationDuration=0.5;
        _font=[UIFont boldSystemFontOfSize:13];
        _textColor=UIColor.whiteColor; _textAlignment=NSTextAlignmentCenter;
        _textLabel=[[UILabel alloc] initWithFrame:self.bounds];
        _textLabel.numberOfLines=1;
        _textLabel.backgroundColor=UIColor.clearColor;
        _textLabel.font=_font; _textLabel.textColor=_textColor;
        _textLabel.textAlignment=_textAlignment;
        _textLabel.lineBreakMode=NSLineBreakByClipping;
        [self addSubview:_textLabel];
    }
    return self;
}
// 0x32f10
- (void)layoutSubviews { [super layoutSubviews]; [self updateTextGeometryAndAnimation]; }
// 0x32f5c; block invoke 0x3333c and completion 0x333a4.
- (void)updateTextGeometryAndAnimation {
    if (_hasLayoutSnapshot && CGSizeEqualToSize(_lastLayoutSize,self.bounds.size)
        && [_lastLayoutText isEqualToString:_text] && [_lastLayoutFont isEqual:_font]
        && _lastLayoutScrollSpeed==_scrollSpeed && _lastLayoutScrolltotrail==_scrolltotrail) return;
    _lastLayoutSize=self.bounds.size; _lastLayoutText=[_text copy]; _lastLayoutFont=_font;
    _lastLayoutScrollSpeed=_scrollSpeed; _lastLayoutScrolltotrail=_scrolltotrail;
    _hasLayoutSnapshot=YES;
    [_textLabel.layer removeAllAnimations];
    _textLabel.transform=CGAffineTransformIdentity; _isAnimating=NO;
    CGFloat width=fmax(1.0,CGRectGetWidth(self.bounds));
    CGFloat height=fmax(1.0,CGRectGetHeight(self.bounds));
    CGFloat measured=[_textLabel sizeThatFits:CGSizeMake(DBL_MAX,height)].width;
    _textLabel.frame=CGRectMake(0,0,fmax(width,ceil(measured)),height);
    BOOL overflow=measured>width+0.5;
    _textLabel.textAlignment=overflow?NSTextAlignmentLeft:_textAlignment;
    if (!_scrolltotrail || !overflow || !_text.length) return;
    CGFloat distance=measured-width;
    // 0x33214 uses compare/select, not fmaxnm: preserve NaN until duration's fmax.
    double speed=(double)_scrollSpeed;
    double effectiveSpeed=speed<1.0?1.0:speed;
    NSTimeInterval duration=fmax(0.25,distance/effectiveSpeed);
    NSTimeInterval delay=fmin(0.8,fmax(0.25,duration*0.2));
    _isAnimating=YES;
    // Exact recovered mask 0x30004: linear + beginFromCurrentState.
    // NO repeat, NO autoreverse; despite the original class name, only ONE UILabel.
    [UIView animateWithDuration:duration delay:delay
                        options:UIViewAnimationOptionCurveLinear|UIViewAnimationOptionBeginFromCurrentState
                     animations:^{ self->_textLabel.transform=CGAffineTransformMakeTranslation(-distance,0); }
                     completion:^(BOOL finished) { self->_isAnimating=NO; }];
}
// 0x333bc / 0x333d0: non-string becomes @""; same text does not invalidate.
- (void)setText:(NSString *)text {
    NSString *s=[text isKindOfClass:NSString.class]?text:@"";
    if ([_text isEqualToString:s]) return;
    _text=[s copy]; _textLabel.text=_text; _hasLayoutSnapshot=NO; [self setNeedsLayout];
}
// 0x334d8 / 0x334dc / 0x334e0: compatibility aliases, animtype is ignored.
- (void)setText:(NSString *)text animtype:(NSUInteger)type { [self setText:text]; }
- (void)setScrollText:(NSString *)text animtype:(NSUInteger)type { [self setText:text animtype:type]; }
- (void)setFadeText:(NSString *)text { [self setText:text]; }
// 0x334e4: not a C-block invocation; checks an ObjC `invoke` selector.
- (void)scrollLabelIfNeeded:(id)invocation {
    [self updateTextGeometryAndAnimation];
    SEL sel=NSSelectorFromString(@"invoke");
    if ([invocation respondsToSelector:sel]) ((void(*)(id,SEL))objc_msgSend)(invocation,sel);
}
// 0x33574 / 0x335ac: these invalidate even for identical assignments.
- (void)setScrolltotrail:(BOOL)value { _scrolltotrail=value; _hasLayoutSnapshot=NO; [self setNeedsLayout]; }
- (void)setScrollSpeed:(float)value { _scrollSpeed=value; _hasLayoutSnapshot=NO; [self setNeedsLayout]; }
// 0x335e4: nil fallback is regular system font, unlike the bold initializer.
- (void)setFont:(UIFont *)font {
    _font=font?:[UIFont systemFontOfSize:13]; _textLabel.font=_font;
    _hasLayoutSnapshot=NO; [self setNeedsLayout];
}
// 0x336cc / 0x33798
- (void)setTextColor:(UIColor *)color { _textColor=color?:UIColor.whiteColor; _textLabel.textColor=_textColor; }
- (void)setTextAlignment:(NSTextAlignment)value {
    _textAlignment=value; _textLabel.textAlignment=value; _hasLayoutSnapshot=NO; [self setNeedsLayout];
}
// Remaining property accessors and ARC destruction correspond to 0x33598..0x33864.
@end
