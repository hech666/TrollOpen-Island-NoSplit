#import "TOREIslandNativeLyrics.h"
#import "TOREIslandOriginalResolver.h"
#import <objc/message.h>
#import <objc/runtime.h>
#import <CoreFoundation/CoreFoundation.h>
#import <ptrauth.h>
#include <dlfcn.h>
#include <string.h>

extern void MSHookMessageEx(Class, SEL, IMP, IMP *);
#define TORE_LR ptrauth_strip(__builtin_return_address(0), ptrauth_key_return_address)
// Literal pairs/token are from original 140820, not inferred selector names.
static TOREPresentationProtectedReference TORELyricsRef(uint32_t token, void *caller) {
    uint64_t a=0,b=0;
    switch (token) {
        case 214:a=0x6d2b9f40a8c517e3ULL;b=0xb0517acd3e2968f4ULL;break;
        case 215:a=0xc91e47b2d6038af5ULL;b=0x58f0a4c71d2e963bULL;break;
        case 216:a=0xa4d6c2e8197b503fULL;b=0x0f83b7d25a6e194cULL;break;
        case 217:a=0xe7815b03c24d96afULL;b=0x3a6f0d9bc815427eULL;break;
        case 218:a=0x19c4a7e2f8603d5bULL;b=0xd5731b9e024ca68fULL;break;
        case 221:a=0xb2d70e4a9c6138f5ULL;b=0x065fa8c31e2b947dULL;break;
        case 222:a=0x5e19c4a7f3028db6ULL;b=0xc8b6712d0f4593aeULL;break;
        default:break;
    }
    return TOREPresentationOriginal_7a764(a,b,token,0,caller);
}
static Class TORELyricsClass(uint32_t token, void *caller) {
    TOREPresentationProtectedReference r=TORELyricsRef(token,caller);
    return TOREPresentationOriginal_7a924(&r);
}
static SEL TORELyricsSelector(uint32_t token, void *caller) {
    TOREPresentationProtectedReference r=TORELyricsRef(token,caller);
    return TOREPresentationOriginal_7a9f0(&r);
}
static BOOL TORELyricsGuard(id object,SEL command,uint32_t token,void *caller) {
    Class cls=TORELyricsClass(token,caller);
    if (!object || !cls || ![object isKindOfClass:cls]) return NO;
    SEL resolved=TORELyricsSelector(token,caller);
    return command && resolved && command==resolved;
}
static char TORELyricsLabelKey, TORELyricsWeakKey, TORELyricsOwnedKey;
static __weak id TORELyricsCurrent;
static BOOL TORELyricsUpdating;
static NILyricsState *TORELyricsState(void) {
    static NILyricsState *state; static dispatch_once_t once;
    dispatch_once(&once,^{ state=[[NILyricsState alloc] initWithAuthorization:TORELyricsR5Authorization()]; });
    return state;
}
// 35540,35728,357f4. Only KVC catches exceptions; native getter is not rewritten.
static id TORELyricsGet(id object,SEL selector) {
    return object && selector && [object respondsToSelector:selector] ?
        ((id (*)(id,SEL))objc_msgSend)(object,selector):nil;
}
static id TORELyricsKVC(id object,NSString *key) {
    if (!object || !key.length) return nil;
    @try { return [object valueForKey:key]; } @catch (__unused NSException *e) { return nil; }
}
static id TORELyricsGetterOrKVC(id object,NSString *key) {
    return TORELyricsGet(object,NSSelectorFromString(key)) ?: TORELyricsKVC(object,key);
}
static id TORELyricsController(id object) { return TORELyricsGetterOrKVC(object,@"elementViewController"); }
static id TORELyricsProvider(id object) {
    // 35610 calls 355d0 FIRST; provider belongs to that controller, not object.
    return TORELyricsGetterOrKVC(TORELyricsController(object),@"elementViewProvider");
}
static id TORELyricsWeakValue(id object) {
    id box=objc_getAssociatedObject(object,&TORELyricsWeakKey);
    return [box isKindOfClass:NILyricsWeakReference.class] ? [(NILyricsWeakReference *)box value]:nil;
}
static void TORELyricsAssociateWeak(UIView *host,id element) {
    if (!host) return;
    NILyricsWeakReference *box=[NILyricsWeakReference new];box.value=element;
    objc_setAssociatedObject(host,&TORELyricsWeakKey,box,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
static NSString *TORELyricsIdentifier(id object) {
    return TOJBRLyricsExtract(TORELyricsGet(object,TORELyricsSelector(222,TORE_LR)));
}
static BOOL TORELyricsNowPlaying(id object) {
    NSString *identifier=TORELyricsIdentifier(object); if (!identifier.length) return NO;
    static NSString *known; static dispatch_once_t once;
    dispatch_once(&once,^{
        NSString *__unsafe_unretained *p=(NSString *__unsafe_unretained *)dlsym(RTLD_DEFAULT,"systemApertureElementIdentifierNowPlaying");
        if (p && [*p isKindOfClass:NSString.class]) known=[*p copy];
        if (!known.length) known=@"systemApertureElementIdentifierNowPlaying";
    });
    return [identifier isEqualToString:known] ||
        [identifier isEqualToString:@"systemApertureElementIdentifierNowPlaying"] ||
        [identifier containsString:@"systemApertureElementIdentifierNowPlaying"];
}
static BOOL TORELyricsScene(id object) {
    Class cls=TORELyricsClass(214,TORE_LR); return cls && [object isKindOfClass:cls];
}
static BOOL TORELyricsHost(id object) {
    if (![object isKindOfClass:UIView.class]) return NO;
    Class cls=TORELyricsClass(218,TORE_LR); return cls && [object isKindOfClass:cls];
}
static id TORELyricsOwner(UIView *host) {
    id element=TORELyricsProvider(host);
    if (TORELyricsScene(element) && TORELyricsNowPlaying(element)) return element;
    element=TORELyricsWeakValue(host);
    return TORELyricsScene(element) && TORELyricsNowPlaying(element) ? element:nil;
}
static NSInteger TORELyricsMode(id element) {
    id value=TORELyricsKVC(element,@"layoutMode");
    return [value respondsToSelector:@selector(integerValue)] ? [value integerValue]:NSIntegerMin;
}
static UIView *TORELyricsLabelOn(id object) {
    id label=objc_getAssociatedObject(object,&TORELyricsLabelKey);
    if ([label isKindOfClass:UIView.class]) return label;
    label=TORELyricsGet(object,NSSelectorFromString(@"nbxLabel"));
    return [label isKindOfClass:UIView.class] ? label:nil;
}
static UIView *TORELyricsFindLabel(id object) {
    UIView *label=TORELyricsLabelOn(object);if (label) return label;
    NSMutableArray *sources=[NSMutableArray array];
    id controller=TORELyricsController(object), provider=TORELyricsProvider(object);
    if (controller) [sources addObject:controller];
    if (provider && provider!=controller) [sources addObject:provider];
    id weak=TORELyricsWeakValue(object);
    if (weak && ![sources containsObject:weak]) [sources addObject:weak];
    for (id source in sources) { label=TORELyricsLabelOn(source);if (label) return label; }
    return nil;
}
static BOOL TORELyricsOwns(UIView *label) {
    id value=objc_getAssociatedObject(label,&TORELyricsOwnedKey);
    return [value respondsToSelector:@selector(boolValue)] && [value boolValue];
}
static void TORELyricsWriteText(UIView *label,NSString *text) {
    SEL setter=TORELyricsSelector(217,TORE_LR);
    if (setter && [label respondsToSelector:setter])
        ((void (*)(id,SEL,id))objc_msgSend)(label,setter,text?:@"");
}
static void TORELyricsHide(id element,BOOL clear) {
    UIView *label=TORELyricsFindLabel(element);
    if (!TORELyricsOwns(label)) return;
    if (clear) TORELyricsWriteText(label,nil);
    label.hidden=YES;
}
static BOOL TORELyricsVisibleMode(NSInteger mode) { return mode==2 || mode==NSIntegerMin; }
// 36f64 / 3672c: capability-checked optional setters use their REAL ABI.
static void TORELyricsSetObject(id object,SEL selector,id value) {
    if ([object respondsToSelector:selector]) ((void (*)(id,SEL,id))objc_msgSend)(object,selector,value);
}
static void TORELyricsStyle(UIView *label,TOJBRLyricsSettings s) {
    SEL sel=NSSelectorFromString(@"setScrollSpeed:");
    if ([label respondsToSelector:sel]) ((void (*)(id,SEL,float))objc_msgSend)(label,sel,s.scrollSpeed);
    sel=NSSelectorFromString(@"setScrolltotrail:");
    if ([label respondsToSelector:sel]) ((void (*)(id,SEL,BOOL))objc_msgSend)(label,sel,YES);
    TORELyricsSetObject(label,NSSelectorFromString(@"setTextColor:"),UIColor.whiteColor);
    TORELyricsSetObject(label,NSSelectorFromString(@"setFont:"),[UIFont boldSystemFontOfSize:s.fontSize]);
    sel=NSSelectorFromString(@"setTextAlignment:");
    if ([label respondsToSelector:sel]) ((void (*)(id,SEL,NSInteger))objc_msgSend)(label,sel,NSTextAlignmentCenter);
}
static void TORELyricsPaint(UIView *label,UIView *host) {
    TOJBRLyricsSettings s=TOJBRLyricsReadSettings();
    TORELyricsStyle(label,s); label.frame=NILyricsLabelFrame(host.bounds,s);
    TORELyricsWriteText(label,TORELyricsState().text);label.hidden=NO;
    [host bringSubviewToFront:label];
}
static void TORELyricsRefresh(void) {
    if (!NSThread.isMainThread) { dispatch_async(dispatch_get_main_queue(),^{TORELyricsRefresh();});return; }
    id element=TORELyricsCurrent; UIView *label=TORELyricsFindLabel(element);if (!label) return;
    NSString *identity=TORELyricsIdentifier(element);
    if (!TORELyricsR5Gate(@"relayout",identity?:@"lyrics") ||
        !TOJBRLyricsReadSettings().enabled || !TORELyricsState().text.length ||
        !TORELyricsVisibleMode(TORELyricsMode(element))) { TORELyricsHide(element,YES);return; }
    UIView *host=label.superview;
    if (!TORELyricsHost(host) || TORELyricsOwner(host)!=element) return;
    TORELyricsPaint(label,host);
    SEL layout=TORELyricsSelector(218,TORE_LR);
    if (!layout) return;
    if ([host respondsToSelector:layout]) ((void (*)(id,SEL))objc_msgSend)(host,layout);
    if ([host.superview respondsToSelector:layout]) ((void (*)(id,SEL))objc_msgSend)(host.superview,layout);
}
static void TORELyricsEnsureHost(UIView *host) {
    if (TORELyricsUpdating || ![host isKindOfClass:UIView.class]) return;
    TORELyricsUpdating=YES;
    @try {
        id element=TORELyricsOwner(host);NSInteger mode=TORELyricsMode(element);
        if (!element || !TORELyricsR5Gate(@"layout",TORELyricsIdentifier(element)?:@"lyrics") ||
            !TOJBRLyricsReadSettings().enabled || !TORELyricsState().text.length ||
            !TORELyricsVisibleMode(mode)) { TORELyricsHide(element,NO);return; }
        UIView *label=TORELyricsFindLabel(element);
        if (!label) {
            Class cls=TORELyricsClass(217,TORE_LR);SEL setter=TORELyricsSelector(217,TORE_LR);
            if (!cls || ![cls isSubclassOfClass:UIView.class] || !setter) return;
            label=[[cls alloc] initWithFrame:CGRectZero];
            if (!label || ![label respondsToSelector:setter]) return;
            TORELyricsStyle(label,TOJBRLyricsReadSettings());
            objc_setAssociatedObject(label,&TORELyricsOwnedKey,(__bridge id)kCFBooleanTrue,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            // 38050..380a8 re-resolves owner, then weak fallback, before binding.
            id owner=TORELyricsOwner(host)?:TORELyricsWeakValue(host);
            if (owner) {
                objc_setAssociatedObject(owner,&TORELyricsLabelKey,label,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                TORELyricsSetObject(owner,NSSelectorFromString(@"setNbxLabel:"),label);
            }
        }
        if (label.superview!=host) { [label removeFromSuperview];[host addSubview:label]; }
        TORELyricsPaint(label,host);TORELyricsCurrent=element;
    } @finally { TORELyricsUpdating=NO; }
}
static BOOL TORELyricsSpringBoard(void) {
    return [NSBundle.mainBundle.bundleIdentifier isEqualToString:@"com.apple.springboard"] || NSClassFromString(@"SpringBoard")!=Nil;
}
static void TORELyricsPoll(void) {
    if (!TORELyricsSpringBoard()) return;
    if (!TORELyricsR5Gate(@"poll",@"now-playing")) { TORELyricsHide(TORELyricsCurrent,YES);return; }
    typedef void (*TORELyricsMRGetInfo)(dispatch_queue_t,void (^)(CFDictionaryRef));
    static TORELyricsMRGetInfo get; static dispatch_once_t once;
    dispatch_once(&once,^{
        void *handle=dlopen("/System/Library/PrivateFrameworks/MediaRemote.framework/MediaRemote",5);
        get=(TORELyricsMRGetInfo)dlsym(handle?:RTLD_DEFAULT,"MRMediaRemoteGetNowPlayingInfo");
    });
    if (get) get(dispatch_get_main_queue(),^(CFDictionaryRef info){
        if ([TORELyricsState() consumeNowPlayingDictionary:(__bridge id)info]==TOJBRLyricsRefresh) TORELyricsRefresh();
    });
}
static void TORELyricsSchedule(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW,NSEC_PER_SEC),dispatch_get_main_queue(),^{
        TORELyricsPoll();TORELyricsSchedule();
    });
}
static void TORELyricsPrefs(CFNotificationCenterRef center,void *observer,CFStringRef name,
                           const void *object,CFDictionaryRef userInfo) {
    (void)center;(void)observer;(void)name;(void)object;(void)userInfo;TORELyricsRefresh();
}
static void TORELyricsStart(void) {
    static dispatch_once_t once;
    dispatch_once(&once,^{
        (void)TORELyricsState();
        NSNotificationCenter *center=NSNotificationCenter.defaultCenter;
        // NSNotificationCenter retains the tokens for this process lifetime.
        [center addObserverForName:@"com.local.trollopenisland.notificationisland.lyrics" object:nil
             queue:NSOperationQueue.mainQueue usingBlock:^(NSNotification *n){
            TOJBRLyricsEffect effect=[TORELyricsState() consumeNotificationUserInfo:n.userInfo];
            if (effect==TOJBRLyricsHide) TORELyricsHide(TORELyricsCurrent,NO);
            else if (effect==TOJBRLyricsRefresh) TORELyricsRefresh();
        }];
        [center addObserverForName:@"com.local.trollopenisland.notificationisland-updated" object:nil
             queue:NSOperationQueue.mainQueue usingBlock:^(__unused NSNotification *n){TORELyricsRefresh();}];
        CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),NULL,
            TORELyricsPrefs,CFSTR("com.local.trollopenisland.notificationisland-updated"),NULL,
            CFNotificationSuspensionBehaviorDeliverImmediately);
        if (TORELyricsSpringBoard()) {TORELyricsPoll();TORELyricsSchedule();}
    });
}
// Typed IMPs are mandatory: CGRect and directional insets are 4-double HFAs,
// NOT x8/sret. In outsets, suggested=d0..d3 and maximum=d4..d7; mode=x2.
static void (*TORELyricsOrigAppear)(id,SEL,BOOL);
static CGRect (*TORELyricsOrigFrame)(id,SEL,id);
static NSDirectionalEdgeInsets (*TORELyricsOrigOutsets)(id,SEL,NSInteger,NSDirectionalEdgeInsets,NSDirectionalEdgeInsets);
static void (*TORELyricsOrigMode)(id,SEL,NSInteger,NSInteger);

static void TORELyricsAppear(id object,SEL command,BOOL animated) {
    void *caller=TORE_LR;TORELyricsOrigAppear(object,command,animated);
    if (!TORELyricsGuard(object,command,221,caller) || !TORELyricsR5Gate(@"lifecycle",@"aperture")) return;
    TORELyricsPoll();TORELyricsRefresh();
}
static CGRect TORELyricsFrame(id element,SEL command,id view) {
    void *caller=TORE_LR;CGRect original=TORELyricsOrigFrame(element,command,view);
    if (!TORELyricsGuard(element,command,214,caller) || !TORELyricsR5Gate(@"frame",@"scene") ||
        !TORELyricsNowPlaying(element) || ![view isKindOfClass:UIView.class]) return original;
    UIView *host=[view superview];if (!TORELyricsHost(host)) return original;
    id old=TORELyricsCurrent;if (old && old!=element) TORELyricsHide(old,NO);
    TORELyricsCurrent=element;TORELyricsAssociateWeak(host,element);
    NSInteger mode=TORELyricsMode(element);
    if (TOJBRLyricsReadSettings().enabled && TORELyricsState().text.length && TORELyricsVisibleMode(mode))
        TORELyricsEnsureHost(host);
    else TORELyricsHide(element,NO);
    // 34558 saves d0..d3, 346d0 restores them. Never change the native CGRect.
    return original;
}
static NSDirectionalEdgeInsets TORELyricsOutsets(id element,SEL command,NSInteger mode,
                                NSDirectionalEdgeInsets suggested,NSDirectionalEdgeInsets maximum) {
    void *caller=TORE_LR;
    NSDirectionalEdgeInsets original=TORELyricsOrigOutsets(element,command,mode,suggested,maximum);
    if (!TORELyricsGuard(element,command,215,caller) || !TORELyricsR5Gate(@"outsets",@"scene")) return original;
    TOJBRLyricsSettings settings=TOJBRLyricsReadSettings();
    if (!settings.enabled || !TORELyricsState().text.length || !TORELyricsNowPlaying(element)) return original;
    NSInteger actual=TORELyricsMode(element);if (actual!=NSIntegerMin) mode=actual;
    if (!TORELyricsVisibleMode(mode)) return original;
    UIEdgeInsets changed=TOJBRLyricsOutsets(UIEdgeInsetsMake(original.top,original.leading,original.bottom,original.trailing),settings);
    return NSDirectionalEdgeInsetsMake(changed.top,changed.left,changed.bottom,changed.right);
}
static void TORELyricsSetMode(id element,SEL command,NSInteger mode,NSInteger reason) {
    void *caller=TORE_LR;TORELyricsOrigMode(element,command,mode,reason);
    if (!TORELyricsGuard(element,command,216,caller) || !TORELyricsR5Gate(@"layout-mode",@"scene") ||
        !TORELyricsNowPlaying(element)) return;
    NSInteger actual=TORELyricsMode(element);if (actual!=NSIntegerMin) mode=actual;
    TORELyricsCurrent=element;
    if (!TOJBRLyricsReadSettings().enabled || !TORELyricsState().text.length || !TORELyricsVisibleMode(mode))
        TORELyricsHide(element,NO);
}
// Live method types must agree before any replacement is installed. Private
// methods are not defined by our code and are NEVER added to an arbitrary UIView.
static BOOL TORELyricsTypes(Class cls,SEL selector,const char *result,NSArray<NSString *> *arguments) {
    Method method=class_getInstanceMethod(cls,selector);if (!method) return NO;
    NSMethodSignature *s=[NSMethodSignature signatureWithObjCTypes:method_getTypeEncoding(method)];
    if (!s || strcmp(s.methodReturnType,result) || s.numberOfArguments!=arguments.count+2) return NO;
    for (NSUInteger i=0;i<arguments.count;++i) {
        const char *got=[s getArgumentTypeAtIndex:i+2];NSString *want=arguments[i];
        if ([want isEqualToString:@"BOOL"]) { if (strcmp(got,"B") && strcmp(got,"c")) return NO; }
        else if (strcmp(got,want.UTF8String)) return NO;
    }
    return YES;
}
void TORELyricsR5Install(void) {
    static dispatch_once_t once;
    dispatch_once(&once,^{
        Class controller=objc_getClass("SBSystemApertureViewController");
        Class scene=objc_getClass("SBSystemApertureSceneElement");
        SEL appear=NSSelectorFromString(@"viewWillAppear:");
        SEL frame=NSSelectorFromString(@"_frameInSceneContainerForView:");
        SEL outsets=NSSelectorFromString(@"preferredEdgeOutsetsForLayoutMode:suggestedOutsets:maximumOutsets:");
        SEL mode=NSSelectorFromString(@"setLayoutMode:reason:");
        NSString *insets=@(@encode(NSDirectionalEdgeInsets)),*integer=@(@encode(NSInteger));
        NSUInteger installed=0,failed=0;
        if (TORELyricsTypes(controller,appear,@encode(void),@[@"BOOL"])) {
            MSHookMessageEx(controller,appear,(IMP)TORELyricsAppear,(IMP *)&TORELyricsOrigAppear);
            if (TORELyricsOrigAppear) installed|=1u; else failed|=1u;
        } else failed|=1u;
        if (TORELyricsTypes(scene,frame,@encode(CGRect),@[@"@"])) {
            MSHookMessageEx(scene,frame,(IMP)TORELyricsFrame,(IMP *)&TORELyricsOrigFrame);
            if (TORELyricsOrigFrame) installed|=2u; else failed|=2u;
        } else failed|=2u;
        if (TORELyricsTypes(scene,outsets,@encode(NSDirectionalEdgeInsets),@[integer,insets,insets])) {
            MSHookMessageEx(scene,outsets,(IMP)TORELyricsOutsets,(IMP *)&TORELyricsOrigOutsets);
            if (TORELyricsOrigOutsets) installed|=4u; else failed|=4u;
        } else failed|=4u;
        if (TORELyricsTypes(scene,mode,@encode(void),@[integer,integer])) {
            MSHookMessageEx(scene,mode,(IMP)TORELyricsSetMode,(IMP *)&TORELyricsOrigMode);
            if (TORELyricsOrigMode) installed|=8u; else failed|=8u;
        } else failed|=8u;
        NSLog(@"[NotificationIsland] lyrics hook mask=0x%lx failed=0x%lx",(unsigned long)installed,(unsigned long)failed);
        if (installed!=0x0fu) {
            NSLog(@"[NotificationIsland] lyric polling disabled: native hook set incomplete");
            return;
        }
        if (NSThread.isMainThread) TORELyricsStart();
        else dispatch_async(dispatch_get_main_queue(),^{TORELyricsStart();});
    });
}
__attribute__((constructor)) static void TORELyricsR5Constructor(void) { TORELyricsR5Install(); }
