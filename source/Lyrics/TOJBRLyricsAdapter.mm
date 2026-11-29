#import "TOJBRLyrics.h"
#import <CoreFoundation/CoreFoundation.h>
#include <dlfcn.h>
#include <limits.h>

static void PrefsChanged(CFNotificationCenterRef center, void *observer, CFStringRef name,
                         const void *object, CFDictionaryRef userInfo) {
    [(__bridge NILyricsAdapter *)observer refresh];
}

@implementation NILyricsAdapter {
    TOJBRLyricsAuthorization _authorization;
    NILyricsState *_state;
    NILyricsLabel *_label;
    __weak UIView *_host;
    NSInteger _mode;
    BOOL _recognized, _started;
    NSUInteger _generation;
    id _lyricsObserver, _prefsObserver;
}
@synthesize state=_state, label=_label;
- (instancetype)initWithAuthorization:(TOJBRLyricsAuthorization)authorization {
    if ((self=[super init])) {
        _authorization=[authorization copy];
        _state=[[NILyricsState alloc] initWithAuthorization:authorization];
        _label=[[NILyricsLabel alloc] initWithFrame:CGRectZero]; _label.hidden=YES;
        _mode=NSIntegerMin;
    }
    return self;
}
// Original 0x33908 uses these two LOCAL notifications on NSOperationQueue.mainQueue.
// Only preference changes additionally have a Darwin observer. Lyrics are NOT Darwin IPC.
- (void)start {
    if (_started) return; _started=YES; ++_generation;
    __weak NILyricsAdapter *weakSelf=self;
    NSNotificationCenter *c=NSNotificationCenter.defaultCenter;
    _lyricsObserver=[c addObserverForName:@"com.local.trollopenisland.notificationisland.lyrics" object:nil
                                  queue:NSOperationQueue.mainQueue usingBlock:^(NSNotification *n) {
        NILyricsAdapter *self=weakSelf; if (!self) return;
        TOJBRLyricsEffect effect=[self->_state consumeNotificationUserInfo:n.userInfo];
        if (effect==TOJBRLyricsHide) self->_label.hidden=YES;
        else if (effect==TOJBRLyricsRefresh) [self refresh];
    }];
    _prefsObserver=[c addObserverForName:@"com.local.trollopenisland.notificationisland-updated" object:nil
                                 queue:NSOperationQueue.mainQueue usingBlock:^(NSNotification *n) {
        [weakSelf refresh];
    }];
    CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),(__bridge void *)self,
        PrefsChanged,CFSTR("com.local.trollopenisland.notificationisland-updated"),NULL,
        CFNotificationSuspensionBehaviorDeliverImmediately);
    // 0x34158 process condition. Not a permission or device-authorization test.
    if ([NSBundle.mainBundle.bundleIdentifier isEqualToString:@"com.apple.springboard"]
        || NSClassFromString(@"SpringBoard")) [self pollAndSchedule:_generation];
}
- (void)stop {
    _started=NO; ++_generation;
    NSNotificationCenter *c=NSNotificationCenter.defaultCenter;
    if (_lyricsObserver) [c removeObserver:_lyricsObserver];
    if (_prefsObserver) [c removeObserver:_prefsObserver];
    _lyricsObserver=nil; _prefsObserver=nil;
    CFNotificationCenterRemoveObserver(CFNotificationCenterGetDarwinNotifyCenter(),
        (__bridge void *)self,CFSTR("com.local.trollopenisland.notificationisland-updated"),NULL);
}
- (void)dealloc { [self stop]; }
// 0x34208 + 0x37830 + 0x34288/379ac: immediate query, then recursive 1-second delay.
// This explicit lifetime-controlled adapter is not an original constructor/hook installation.
- (void)pollAndSchedule:(NSUInteger)generation {
    if (!_started || generation!=_generation) return;
    NSUInteger maximum=0;
    if (_authorization && _authorization(@"lyrics.poll",@"now-playing",&maximum)) {
        typedef void (*MRGetInfo)(dispatch_queue_t,void (^)(CFDictionaryRef));
        static MRGetInfo getInfo; static dispatch_once_t once;
        dispatch_once(&once,^{
            void *handle=dlopen("/System/Library/PrivateFrameworks/MediaRemote.framework/MediaRemote",5);
            getInfo=(MRGetInfo)dlsym(handle?:RTLD_DEFAULT,"MRMediaRemoteGetNowPlayingInfo");
        });
        __weak NILyricsAdapter *weakSelf=self;
        if (getInfo) getInfo(dispatch_get_main_queue(),^(CFDictionaryRef info) {
            NILyricsAdapter *self=weakSelf; if (!self) return;
            if ([self->_state consumeNowPlayingDictionary:(__bridge id)info]==TOJBRLyricsRefresh) [self refresh];
        });
    }
    __weak NILyricsAdapter *weakSelf=self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW,NSEC_PER_SEC),dispatch_get_main_queue(),^{
        [weakSelf pollAndSchedule:generation];
    });
}
- (void)bindHost:(UIView *)host layoutMode:(NSInteger)mode nowPlaying:(BOOL)recognized {
    if (_host!=host) [_label removeFromSuperview];
    _host=host; _mode=mode; _recognized=recognized; [self refresh];
}
// Independent equivalent of the VERIFIED style/frame/text subset (0x36f64/3672c).
// Unknown native receiver/selector checks, nbxLabel ownership and aperture invalidation
// are deliberately NOT invented. Bind a separately verified host before calling.
- (void)refresh {
    if (!NSThread.isMainThread) {
        __weak NILyricsAdapter *weakSelf=self;
        dispatch_async(dispatch_get_main_queue(),^{ [weakSelf refresh]; }); return;
    }
    UIView *host=_host;
    NSUInteger maximum=0;
    BOOL permitted=_authorization && _authorization(@"lyrics.layout",@"lyrics",&maximum);
    TOJBRLyricsSettings s=TOJBRLyricsReadSettings();
    BOOL show=permitted && _recognized && host && s.enabled && _state.text.length
              && (_mode==2 || _mode==NSIntegerMin);
    if (!show) { _label.text=@""; _label.hidden=YES; return; }
    if (_label.superview!=host) { [_label removeFromSuperview]; [host addSubview:_label]; }
    _label.scrollSpeed=s.scrollSpeed; _label.scrolltotrail=YES;
    _label.textColor=UIColor.whiteColor; _label.font=[UIFont boldSystemFontOfSize:s.fontSize];
    _label.textAlignment=NSTextAlignmentCenter;
    _label.frame=NILyricsLabelFrame(host.bounds,s); _label.text=_state.text; _label.hidden=NO;
    [host bringSubviewToFront:_label];
}
@end
