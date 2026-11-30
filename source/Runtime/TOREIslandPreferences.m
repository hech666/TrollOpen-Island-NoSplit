#import "TOREIslandPreferences.h"
#import <CoreFoundation/CoreFoundation.h>
#import <objc/message.h>

NSString * const TOREIslandDomain = @"com.local.trollopenisland.notificationisland";
NSString * const TOREIslandPreferencesChanged = @"com.local.trollopenisland.notificationisland-updated";

// 0x263cc: only accepts nonempty NSString, not arbitrary description/stringValue.
NSString *TOREIslandNonemptyString(id value) {
    return [value isKindOfClass:NSString.class] && [value length] ? value : nil;
}

// 0x30358..0x30544. Only the three interaction keys have implicit defaults here.
id TOREIslandCopyPreference(NSString *key) {
    if (!key.length) return nil;
    CFPropertyListRef raw = CFPreferencesCopyAppValue((__bridge CFStringRef)key,
                                    (__bridge CFStringRef)TOREIslandDomain);
    if (raw) {
        id result = [(__bridge id)raw copy];
        CFRelease(raw);
        return result;
    }
    id value = [[[NSUserDefaults standardUserDefaults]
                    persistentDomainForName:TOREIslandDomain][key] copy];
    if (value) return value;
    if ([key isEqualToString:@"MiniIslandTapAction"]) return @"nativeDefault";
    if ([key isEqualToString:@"MiniIslandLongPressAction"]) return @"nativeQuickReply"; // NoSplit release default only.
    if ([key isEqualToString:@"MiniIslandSwipeDownAction"]) return @"nativeQuickReply";
    return nil;
}

// Independent package: absent or invalid enable values default OFF.
// Persistent-domain fallback directly sends boolValue, matching the binary.
BOOL TOREIslandNotificationEnabled(void) {
    CFPropertyListRef raw = CFPreferencesCopyAppValue(CFSTR("notificationIslandEnabled"),
                                       (__bridge CFStringRef)TOREIslandDomain);
    if (raw) {
        BOOL result = NO;
        CFTypeID type = CFGetTypeID(raw);
        if (type == CFBooleanGetTypeID()) result = CFBooleanGetValue((CFBooleanRef)raw);
        else if (type == CFNumberGetTypeID()) result = [(__bridge id)raw boolValue];
        CFRelease(raw);
        return result;
    }
    id value = [[NSUserDefaults standardUserDefaults]
                 persistentDomainForName:TOREIslandDomain][@"notificationIslandEnabled"];
    return value ? [value boolValue] : NO;
}

// 0x2add8..0x2af80. Deliberately preserve nil messaging: nil comparison returns 0,
// hence completely absent/empty style -> compact (1), despite plist default normal.
NSInteger TOREIslandStyle(void) {
    CFPropertyListRef raw = CFPreferencesCopyAppValue(CFSTR("MiniIslandStyle"),
                                        (__bridge CFStringRef)TOREIslandDomain);
    NSString *style = nil;
    if (raw) {
        if (CFGetTypeID(raw) == CFStringGetTypeID()) style = [(__bridge NSString *)raw copy];
        CFRelease(raw);
    }
    if (!style.length) {
        id value = [[NSUserDefaults standardUserDefaults]
                      persistentDomainForName:TOREIslandDomain][@"MiniIslandStyle"];
        style = TOREIslandNonemptyString(value);
    }
    if ([style caseInsensitiveCompare:@"compact"] == NSOrderedSame) return 1;
    if ([style caseInsensitiveCompare:@"mini"] == NSOrderedSame) return 2;
    return 0;
}

// 0x2474c..0x247dc. Reject out-of-range and NaN, rather than clamping.
NSTimeInterval TOREIslandDisplayDuration(void) {
    CFPreferencesAppSynchronize((__bridge CFStringRef)TOREIslandDomain);
    id value = TOREIslandCopyPreference(@"MiniIslandDisplayDuration");
    double duration = [value respondsToSelector:@selector(doubleValue)] ? [value doubleValue] : 4.5;
    return duration >= 1.0 && duration <= 30.0 ? duration : 4.5;
}

// 0x30544..0x306c4. Numeric 0..3 pass through; string aliases are case-insensitive.
NSInteger TOREIslandActionForValue(id value, NSInteger fallback) {
    if ([value isKindOfClass:NSNumber.class]) {
        NSInteger number = [value integerValue];
        if ((NSUInteger)number <= 3) return number == 2 ? 3 : number; // Legacy split selection becomes native reply.
    }
    NSString *text = TOREIslandNonemptyString(value);
    // Preserve nil behavior: nil caseInsensitiveCompare:none returns 0 -> none.
    if ([text caseInsensitiveCompare:@"none"] == NSOrderedSame) return 0;
    for (NSString *alias in @[@"nativeDefault", @"fullScreen", @"default"])
        if ([text caseInsensitiveCompare:alias] == NSOrderedSame) return 1;
    // Read-only compatibility for stored pre-NoSplit selections.
    for (NSString *alias in @[@"notificationSplit", @"split"])
        if ([text caseInsensitiveCompare:alias] == NSOrderedSame) return 3;
    for (NSString *alias in @[@"nativeQuickReply", @"quickReply"])
        if ([text caseInsensitiveCompare:alias] == NSOrderedSame) return 3;
    return fallback == 2 ? 3 : fallback;
}
NSInteger TOREIslandActionForKey(NSString *key, NSInteger fallback) {
    return TOREIslandActionForValue(TOREIslandCopyPreference(key), fallback);
}

// 0x322d0 and 0x323f4. Original accepts only values 1..3 into this cache, while
// landscape predicate below accepts 3..4. Do not silently replace with UIKit macros.
static NSInteger sOrientation;
static BOOL sHasOrientation;
void TOREIslandRememberOrientation(NSInteger value) {
    if (((NSUInteger)value - 1U) <= 2) { sOrientation = value; sHasOrientation = YES; }
}
NSInteger TOREIslandOrientation(id service) {
    SEL selector = NSSelectorFromString(@"activeInterfaceOrientation");
    if ([service respondsToSelector:selector]) {
        NSInteger value = ((NSInteger (*)(id, SEL))objc_msgSend)(service, selector);
        if (((NSUInteger)value - 1U) <= 2) {
            TOREIslandRememberOrientation(value);
            return value;
        }
    }
    return sHasOrientation ? sOrientation : 0;
}
// 0x2a988. Service must be the original NIOrientationService sharedInstance (dependency).
BOOL TOREIslandDisabledInLandscape(BOOL resident, id service) {
    NSInteger orientation = TOREIslandOrientation(service);
    if (((NSUInteger)orientation - 3U) > 1) return NO;
    id value = TOREIslandCopyPreference(resident ? @"notificationPersistentIslandDisableLandscape"
                                               : @"notificationIslandDisableLandscape");
    return [value respondsToSelector:@selector(boolValue)] ? [value boolValue] : NO;
}
