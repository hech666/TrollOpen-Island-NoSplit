#import "TOREIslandOriginalHelpers.h"
#import <CoreFoundation/CoreFoundation.h>
#import <objc/message.h>
#import <objc/runtime.h>
#import <dispatch/dispatch.h>

// 205d0..20694. Key length is OUTSIDE the typed catch. LSDA f6494 type1
// resolves via indirect pcrel sdata4 entry f64b0 ->140ff0 -> NSException.
id TOREOriginal_0205d0(id object, NSString *key) {
    if (!object || ![key length]) return nil;
    @try { return [object valueForKey:key]; }
    @catch (NSException *exception) { (void)exception; return nil; }
}

// 308b4..30950: no ObjC catch in the original. Only no-argument object getters.
id TOREOriginal_0308b4(id object, SEL selector) {
    if (!object || !selector || ![object respondsToSelector:selector]) return nil;
    return ((id (*)(id,SEL))objc_msgSend)(object,selector);
}

// 2ff1c..2ffd0: only UIImage / UIImageView, not arbitrary image selectors.
UIImage *TOREOriginal_02ff1c(id object) {
    if ([object isKindOfClass:[UIImage class]]) return object;
    if ([object isKindOfClass:[UIImageView class]]) return [(UIImageView *)object image];
    return nil;
}

// 3015c..30358. Literal constant array13f6a8; maximum inclusive depth5.
static UIImage *TOREImageFromViewDepth(id object, unsigned long long depth) {
    if (depth>5) return nil;
    UIImage *direct=TOREOriginal_02ff1c(object);
    if (direct) return direct;
    if (![object isKindOfClass:[UIView class]]) return nil;
    for (NSString *key in @[@"image",@"iconView",@"imageView",@"_imageView",@"headView"]) {
        id candidate=TOREOriginal_0205d0(object,key);
        if (candidate && candidate!=object) {
            UIImage *image=TOREImageFromViewDepth(candidate,depth+1);
            if (image) return image;
        }
    }
    return nil;
}
UIImage *TOREOriginal_02fee8(id object) { return TOREImageFromViewDepth(object,0); } //2fee8
UIImage *TOREOriginal_02ffd0(id object) { //2ffd0..3015c: first successful view image
    if (![object isKindOfClass:[NSArray class]]) return nil;
    for (id item in object) {
        UIImage *image=TOREOriginal_02fee8(item);
        if (image) return image;
    }
    return nil;
}

// 30954..30c48. Exact array order13f720/13f738 and bulletin key1302f0.
NSString *TOREOriginal_030954(id request) {
    NSString *result=nil;
    for (NSString *key in @[@"sectionIdentifier",@"sectionID",@"bundleIdentifier",@"publisherBundleIdentifier",@"appBundleIdentifier"]) {
        result=TOREOriginal_0263cc(TOREOriginal_0205d0(request,key));
        if ([result length]) break;
    }
    if (![result length]) {
        id bulletin=TOREOriginal_0205d0(request,@"bulletin");
        for (NSString *key in @[@"sectionID",@"sectionIdentifier",@"bundleIdentifier",@"publisherBundleIdentifier"]) {
            result=TOREOriginal_0263cc(TOREOriginal_0205d0(bulletin,key));
            if ([result length]) break;
        }
    }
    return result;
}
// 30c48..30f18: unlike section helper, no-match explicitly returns nil.
NSString *TOREOriginal_030c48(id request) {
    for (NSString *key in @[@"notificationIdentifier",@"requestIdentifier",@"publisherBulletinID",@"bulletinID"]) {
        NSString *value=TOREOriginal_0263cc(TOREOriginal_0205d0(request,key));
        if ([value length]) return value;
    }
    id bulletin=TOREOriginal_0205d0(request,@"bulletin");
    for (NSString *key in @[@"publisherBulletinID",@"bulletinID",@"recordID"]) {
        NSString *value=TOREOriginal_0263cc(TOREOriginal_0205d0(bulletin,key));
        if ([value length]) return value;
    }
    return nil;
}

// 30358..30544. Canonical original preference read, including actual defaults.
id TOREOriginal_030358(NSString *key) {
    if (![key length]) return nil;
    CFPropertyListRef copied=CFPreferencesCopyAppValue((__bridge CFStringRef)key,CFSTR("com.local.trollopenisland.notificationisland"));
    if (copied) {
        id result=[(__bridge id)copied copy];
        CFRelease(copied);
        return result;
    }
    id result=[[[NSUserDefaults standardUserDefaults] persistentDomainForName:@"com.local.trollopenisland.notificationisland"][key] copy];
    if (result) return result;
    if ([key isEqualToString:@"MiniIslandTapAction"]) return @"nativeDefault";
    if ([key isEqualToString:@"MiniIslandLongPressAction"]) return @"nativeQuickReply"; // NoSplit release default only.
    if ([key isEqualToString:@"MiniIslandSwipeDownAction"]) return @"nativeQuickReply";
    return nil;
}
// 31efc..322d0. Ordered deduplicated ARRAY, not NSSet. Nil preference is an
// immutable empty array; other inputs run through a mutable result array.
NSArray<NSString *> *TOREOriginal_031efc(NSString *preferenceKey) {
    id raw=TOREOriginal_030358(preferenceKey);
    if (!raw) return @[];
    NSArray *items;
    if ([raw isKindOfClass:[NSArray class]]) items=raw;
    else if ([raw isKindOfClass:[NSString class]]) items=@[raw];
    else items=@[];
    NSCharacterSet *separators=[NSCharacterSet characterSetWithCharactersInString:@",;\r\n"];
    NSMutableArray<NSString *> *result=[NSMutableArray array];
    for (id item in items) {
        if (![item isKindOfClass:[NSString class]]) continue;
        for (NSString *piece in [item componentsSeparatedByCharactersInSet:separators]) {
            NSString *value=[piece stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
            if ([value length] && ![result containsObject:value]) [result addObject:value];
        }
    }
    return result;
}

// 31478..3152c, original dynamically looked-up class/selector only.
static id TORENotificationDispatcherRoot(void) {
    Class cls=objc_getClass("SpringBoard");
    id application=(id)cls;
    if (cls) {
        SEL shared=sel_registerName("sharedApplication");
        application=[(id)cls respondsToSelector:shared] ? ((id (*)(id,SEL))objc_msgSend)((id)cls,shared) : nil;
    }
    return TOREOriginal_0308b4(application,sel_registerName("notificationDispatcher"));
}
id TOREOriginal_030774(void) { //30774..307e8
    return TOREOriginal_0308b4(TORENotificationDispatcherRoot(),sel_registerName("bannerDestination"));
}
id TOREOriginal_0307e8(id destination) { //307e8..3085c: incoming x0 is unused
    (void)destination;
    return TOREOriginal_0308b4(TORENotificationDispatcherRoot(),sel_registerName("dispatcher"));
}
id TOREOriginal_03073c(id request) { //3073c..30774
    return TOREOriginal_0308b4(request,sel_registerName("defaultAction"));
}
// 3085c..308ac. Original delayed global block at12c610 invokes308ac (RET).
// The bss byte is deliberately NOT reset by this callback.
BOOL TOREOriginalGlobal_154760=NO;
BOOL TOREOriginal_012ed0(void) { return TOREOriginalGlobal_154760; } //12ed0..12edc
void TOREOriginal_03152c(void) { TOREOriginalGlobal_154760=NO; } //3152c..31538
void TOREOriginal_03085c(void) {
    TOREOriginalGlobal_154760=YES;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW,2000000000LL),dispatch_get_main_queue(), ^{});
}
BOOL TOREOriginal_0306c4(id controller) { //306c4..3073c
    SEL selector=sel_registerName("_executeDefaultAction:");
    BOOL supported=[controller respondsToSelector:selector];
    if (supported) {
        TOREOriginal_03085c();
        ((void (*)(id,SEL,BOOL))objc_msgSend)(controller,selector,YES);
    }
    return supported; // actual responds result; not the invoked method's result
}

// 30fec..3126c. Only NSURL candidates are accepted; no string coercion.
NSURL *TOREOriginal_030fec(id request) {
    id candidate=nil;
    if (request) {
        id bulletin=TOREOriginal_0308b4(request,sel_registerName("bulletin"));
        id actions=TOREOriginal_0308b4(bulletin,sel_registerName("actions"));
        NSDictionary *dictionary=[actions isKindOfClass:[NSDictionary class]] ? actions : nil;
        NSArray *array=[actions isKindOfClass:[NSArray class]] ? actions : nil;
        id defaultAction=dictionary[@"default"];
        candidate=defaultAction ?: [array firstObject];
    }
    id url=TOREOriginal_0308b4(candidate,sel_registerName("launchURL"));
    if (![url isKindOfClass:[NSURL class]]) {
        candidate=TOREOriginal_03073c(request);
        url=TOREOriginal_0308b4(candidate,sel_registerName("launchURL"));
    }
    return [url isKindOfClass:[NSURL class]] ? url : nil;
}
BOOL TOREOriginal_030f18(id request) { //30f18..30fec
    NSString *scheme=[[TOREOriginal_030fec(request) scheme] lowercaseString];
    if ([scheme isEqualToString:@"photos"]) return YES;
    return [scheme isEqualToString:@"photos-redirect"];
}

// 312bc..31474. Both withdrawal routes may run. This has no success return.
void TOREOriginal_0312bc(id request) {
    if (!request) return;
    id banner=TOREOriginal_030774();
    SEL withdrawRequest=sel_registerName("withdrawNotificationRequest:");
    if (banner && [banner respondsToSelector:withdrawRequest])
        ((void (*)(id,SEL,id))objc_msgSend)(banner,withdrawRequest,request);
    id dispatcher=TOREOriginal_0307e8(nil);
    id target;
    if (dispatcher) {
        SEL withdraw=sel_registerName("withdrawNotificationWithRequest:");
        if ([dispatcher respondsToSelector:withdraw])
            ((void (*)(id,SEL,id))objc_msgSend)(dispatcher,withdraw,request);
        target=dispatcher;
    } else target=banner;
    SEL clear=sel_registerName("destination:requestsClearingNotificationRequests:");
    if (target && [target respondsToSelector:clear]) {
        NSSet *requests=[NSSet setWithObject:request];
        ((void (*)(id,SEL,id,id))objc_msgSend)(target,clear,banner ?: target,requests);
    }
}
