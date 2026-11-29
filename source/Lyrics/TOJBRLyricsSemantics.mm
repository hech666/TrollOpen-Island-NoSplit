#import "TOJBRLyrics.h"
#include <dlfcn.h>
#include <math.h>

// 0x36aac: DOMAIN is the outer loop; keys are the inner loop. First non-nil wins.
static id First(NSArray<NSUserDefaults *> *stores, NSArray<NSString *> *keys) {
    for (NSUserDefaults *store in stores) for (NSString *key in keys) {
        id value=[store objectForKey:key]; if (value) return value;
    }
    return nil;
}
static NSArray<NSUserDefaults *> *Stores(BOOL compatibility) {
    NSMutableArray *a=[NSMutableArray array];
    NSUserDefaults *d=[[NSUserDefaults alloc] initWithSuiteName:@"com.charlieleung.trollopenjbprefs"];
    if (d) [a addObject:d];
    if (compatibility) {
        d=[[NSUserDefaults alloc] initWithSuiteName:@"com.xybp888.ApertureInSB"];
        if (d) [a addObject:d];
    }
    [a addObject:NSUserDefaults.standardUserDefaults]; return a;
}
static double Number(NSArray *stores, NSArray *keys, double fallback) {
    id v=First(stores,keys); return [v respondsToSelector:@selector(doubleValue)]?[v doubleValue]:fallback;
}
static double Clamp(double x, double lo, double hi) { return fmin(hi,fmax(lo,x)); }
// 0x36438, 0x36f64, 0x37164, 0x37268, 0x372dc, 0x3672c, 0x34af8.
// Convenience snapshot: original routines reread defaults at each call site.
TOJBRLyricsSettings TOJBRLyricsReadSettings(void) {
    TOJBRLyricsSettings s={};
    id enabled=First(Stores(NO),@[@"LyricsEnabled",@"isEnableShowLyrics"]);
    s.enabled=enabled?[enabled boolValue]:YES;
    NSArray *stores=Stores(YES);
    s.scrollSpeed=(float)(5.0*Clamp(Number(stores,@[@"LyricsScrollSpeed",@"aplyrispeed"],16),4,40));
    s.fontSize=Clamp(Number(stores,@[@"LyricsFontSize",@"aplyrifont"],13),8,48);
    id current=First(stores,@[@"LyricsWidth"]);
    if ([current respondsToSelector:@selector(doubleValue)]) s.width=fmax(100,[current doubleValue]);
    else {
        id legacy=First(stores,@[@"aplyriwidth"]);
        s.width=[legacy respondsToSelector:@selector(doubleValue)]?fmax(100,[legacy doubleValue]+125):225;
    }
    s.offsetY=Clamp(Number(stores,@[@"LyricsOffsetY",@"aplyrioffsety"],0),-60,60);
    s.height=Clamp(Number(stores,@[@"LyricsHeight",@"aplyriheight"],30),-20,120);
    return s;
}
// 0x3672c: fixed-height single lyric line, bottom anchored, not vertically centered.
CGRect TOJBRLyricsLabelFrame(CGRect bounds, TOJBRLyricsSettings s) {
    CGFloat h=fmax(14,ceil(s.fontSize+2));
    return CGRectMake((CGRectGetWidth(bounds)-s.width)*0.5,
                      CGRectGetHeight(bounds)-h+s.offsetY,s.width,h);
}
// 0x3494c: caller must already pass native receiver/selector/NowPlaying/policy/mode gates.
// Suggested and maximum outsets only go to the native original; this arithmetic ignores them.
UIEdgeInsets TOJBRLyricsOutsets(UIEdgeInsets original, TOJBRLyricsSettings s) {
    CGFloat horizontal=(s.width-150)*0.5;
    original.left-=horizontal; original.right-=horizontal;
    if (s.height<0) original.top-=fabs(s.height); else original.bottom-=s.height;
    return original;
}
// 0x36154 and 0x358b8: preserve internal newlines; no LRC parsing or timing engine.
static NSString *Trim(id value) {
    if (![value isKindOfClass:NSString.class]) return nil;
    NSString *s=[value stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    return s.length?s:nil;
}
NSString *TOJBRLyricsExtract(id value) {
    if ([value isKindOfClass:NSString.class]) return Trim(value);
    if ([value isKindOfClass:NSAttributedString.class]) return TOJBRLyricsExtract([value string]);
    if ([value isKindOfClass:NSDictionary.class]) {
        for (NSString *key in @[@"text",@"string",@"lyrics",@"LyricsText",@"content",@"value"]) {
            NSString *s=TOJBRLyricsExtract([value objectForKey:key]); if (s.length) return s;
        }
    }
    if ([value isKindOfClass:NSArray.class]) {
        NSMutableArray *lines=[NSMutableArray array];
        for (id item in value) { NSString *s=TOJBRLyricsExtract(item); if (s.length) [lines addObject:s]; }
        return Trim([lines componentsJoinedByString:@"\n"]);
    }
    return nil;
}
// 0x35c80; unknown-key fallback depends on Foundation dictionary enumeration order.
NSString *TOJBRLyricsFindDictionaryText(id dictionary) {
    if (![dictionary isKindOfClass:NSDictionary.class]) return nil;
    for (NSString *key in @[@"lyrics",@"LyricsText",@"lyricsText",@"lyric",@"currentLyrics",@"lyricsContent",@"MPMediaItemPropertyLyrics"]) {
        NSString *s=TOJBRLyricsExtract(dictionary[key]); if (s.length) return s;
    }
    for (id key in dictionary) if ([[[key description] lowercaseString] containsString:@"lyric"]) {
        NSString *s=TOJBRLyricsExtract(dictionary[key]); if (s.length) return s;
    }
    return nil;
}
// 0x37874: use exported CFString* when available, otherwise literal title/artist/album.
static NSString *MRField(NSDictionary *d, const char *symbol, NSString *fallback) {
    NSString *__unsafe_unretained *p=(NSString *__unsafe_unretained *)dlsym(RTLD_DEFAULT,symbol);
    NSString *key=(p && [*p isKindOfClass:NSString.class])?*p:fallback;
    return TOJBRLyricsExtract(d[key]);
}

@implementation TOJBRLyricsState {
    TOJBRLyricsAuthorization _authorization;
    NSString *_text, *_identity, *_previousTitle, *_previousArtist, *_selectedChannel;
    NSUInteger _emptyResponses;
}
@synthesize text=_text;
- (instancetype)initWithAuthorization:(TOJBRLyricsAuthorization)authorization {
    if ((self=[super init])) _authorization=[authorization copy]; return self;
}
- (BOOL)accept:(NSString *)operation context:(NSString *)context limit:(NSUInteger *)limit {
    return _authorization && _authorization(operation,context,limit);
}
// 0x35090; `_text` and empty-response count are NOT part of this helper.
- (void)resetHistory { _identity=nil; _previousTitle=nil; _previousArtist=nil; _selectedChannel=nil; }
// 0x35fc8: detect which metadata channel changes, not necessarily an actual lyric key.
- (NSString *)selectTitle:(NSString *)title artist:(NSString *)artist {
    BOOL tc=title.length && _previousTitle.length && ![title isEqualToString:_previousTitle];
    BOOL ac=artist.length && _previousArtist.length && ![artist isEqualToString:_previousArtist];
    if (tc!=ac) _selectedChannel=tc?@"title":@"artist";
    else if (!_selectedChannel.length) _selectedChannel=title.length?@"title":@"artist";
    _previousTitle=[title copy]; _previousArtist=[artist copy];
    return _selectedChannel?:@"title";
}
// 0x33a90. Empty ordinary updates leave existing text intact.
- (TOJBRLyricsEffect)consumeNotificationUserInfo:(id)userInfo {
    NSUInteger maximum=0;
    if (![self accept:@"lyrics.payload" context:@"lyrics-notification" limit:&maximum]) {
        _text=nil; return TOJBRLyricsHide;
    }
    if (![userInfo isKindOfClass:NSDictionary.class]) return TOJBRLyricsNoEffect;
    NSDictionary *d=userInfo;
    if ([d[@"clearLyrics"] boolValue]) { _text=nil; [self resetHistory]; return TOJBRLyricsRefresh; }
    NSString *title=TOJBRLyricsExtract(d[@"title"]), *artist=TOJBRLyricsExtract(d[@"artist"]);
    NSString *s=nil;
    if (title.length || artist.length) {
        NSString *channel=[self selectTitle:title artist:artist];
        s=[channel isEqualToString:@"artist"]?artist:title;
        if (!s.length) s=TOJBRLyricsFindDictionaryText(d);
    } else s=TOJBRLyricsFindDictionaryText(d);
    if ([d[@"stop"] boolValue] && !s.length) {
        _text=nil; [self resetHistory]; return TOJBRLyricsRefresh;
    }
    if (s.length && [self accept:@"commit" context:@"com.apple.springboard" limit:&maximum]) {
        // Notification path explicitly skips truncation if the supplied maximum is zero.
        if (maximum && s.length>maximum) s=[s substringToIndex:maximum];
        _text=[s copy];
    }
    return TOJBRLyricsRefresh;
}
// 0x3744c. Poll and notification paths share text/history; neither is an LRC source.
- (TOJBRLyricsEffect)consumeNowPlayingDictionary:(id)dictionary {
    NSUInteger maximum=0;
    if (![self accept:@"lyrics.poll" context:@"now-playing" limit:&maximum]) return TOJBRLyricsNoEffect;
    if (![dictionary isKindOfClass:NSDictionary.class] || ![dictionary count]) {
        if (++_emptyResponses<2) return TOJBRLyricsNoEffect;
        BOOL hadText=_text.length!=0; _text=nil; [self resetHistory];
        return hadText?TOJBRLyricsRefresh:TOJBRLyricsNoEffect;
    }
    _emptyResponses=0;
    NSDictionary *d=dictionary;
    NSString *title=MRField(d,"kMRMediaRemoteNowPlayingInfoTitle",@"title");
    NSString *artist=MRField(d,"kMRMediaRemoteNowPlayingInfoArtist",@"artist");
    NSString *album=MRField(d,"kMRMediaRemoteNowPlayingInfoAlbum",@"album");
    BOOL useTitle=[[self selectTitle:title artist:artist] isEqualToString:@"title"];
    NSString *s=useTitle?title:artist;
    NSString *identity=useTitle?(album?:artist):(title?:album?:artist);
    if (!s.length) s=TOJBRLyricsFindDictionaryText(d);
    if (![self accept:@"commit" context:@"com.apple.springboard" limit:&maximum]) return TOJBRLyricsNoEffect;
    // Unlike notification path, a zero maximum DOES truncate poll text to empty.
    if (s.length>maximum) s=[s substringToIndex:maximum];
    BOOL identityChanged=identity.length && _identity.length && ![identity isEqualToString:_identity];
    if (identityChanged) _text=nil;
    _identity=identity.length?[identity copy]:nil;
    if (s.length && ![s isEqualToString:_text]) { _text=[s copy]; return TOJBRLyricsRefresh; }
    return identityChanged?TOJBRLyricsRefresh:TOJBRLyricsNoEffect;
}
@end
