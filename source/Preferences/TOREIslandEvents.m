// Reconstructed from Prefs arm64e 0x6d0c..0x86db; not original source.
#import "TOREIslandPreferences.h"
#import <CoreFoundation/CoreFoundation.h>

NSString *const TOREPreferencesDomain = @"com.local.trollopenisland.notificationisland";
NSString *const TOREBlockedEventsKey = @"TOJBNotificationIslandBlockedEvents";

// 0x77b0 dispatch_once accessor; 0x7da0 block. Order is intentional.
NSArray<NSDictionary *> *TOREIslandEventDefinitions(void) {
    static NSArray *definitions;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        definitions = @[
            @{@"title": @"充电动画", @"eventID": @7,
              @"identifier": @"SBChargingSystemApertureElementProvider",
              @"identifiers": @[@"SBChargingSystemApertureElementProvider"],
              @"iconName": @"battery.100percent.bolt"},
            @{@"title": @"个人热点", @"eventID": @4,
              @"identifier": @"SBSystemApertureStatusBarPillElement - Tethering",
              @"identifiers": @[@"SBSystemApertureStatusBarPillElement - Tethering"],
              @"iconName": @"personalhotspot"},
            @{@"title": @"蓝牙连接", @"eventID": @6,
              @"identifier": @"com.apple.BluetoothUIService",
              @"identifiers": @[@"com.apple.BluetoothUIService"],
              @"iconName": @"bolt.horizontal.circle.fill"},
            @{@"title": @"专注模式", @"eventID": @9,
              @"identifier": @"systemApertureElementIdentifierFocus",
              @"identifiers": @[@"systemApertureElementIdentifierFocus"],
              @"iconName": @"moon.fill"},
            @{@"title": @"屏幕解锁", @"eventID": @3,
              @"identifier": @"systemApertureElementIdentifierLock",
              @"identifiers": @[@"systemApertureElementIdentifierLock"],
              @"iconName": @"faceid"},
            @{@"title": @"后台定位", @"eventID": @2,
              @"identifier": @"SBSystemApertureStatusBarPillElement - backgroundLocation",
              @"identifiers": @[@"SBSystemApertureStatusBarPillElement - backgroundLocation"],
              @"iconName": @"location.fill"},
            @{@"title": @"系统录屏", @"eventID": @5,
              @"identifier": @"SBSystemApertureStatusBarPillElement - Recording",
              @"identifiers": @[@"SBSystemApertureStatusBarPillElement - Recording"],
              @"iconName": @"record.circle"},
            @{@"title": @"响铃提示", @"eventID": @10,
              @"identifier": @"Ringer Alert", @"identifiers": @[@"Ringer Alert"],
              @"iconName": @"bell.fill"},
            @{@"title": @"计时器", @"eventID": @11,
              @"identifier": @"systemApertureElementIdentifierTimer",
              @"identifiers": @[@"systemApertureElementIdentifierTimer"],
              @"iconName": @"timer"},
            @{@"title": @"正在播放", @"eventID": @12,
              @"identifier": @"systemApertureElementIdentifierNowPlaying",
              @"identifiers": @[@"systemApertureElementIdentifierNowPlaying"],
              @"iconName": @"music.note"},
            @{@"title": @"快捷录屏", @"eventID": @1,
              @"identifier": @"systemApertureElementIdentifierScreenRecording",
              @"identifiers": @[@"systemApertureElementIdentifierScreenRecording",
                  @"SBSystemApertureStatusBarPillElement - ScreenReplayRecording",
                  @"ScreenRecording", @"ScreenReplayRecording"],
              @"iconName": @"rectangle.inset.filled.and.person.filled"},
            @{@"title": @"快捷指令", @"eventID": @13,
              @"identifier": @"com.apple.shortcuts", @"identifiers": @[@"com.apple.shortcuts"],
              @"iconName": @"bolt.fill"}
        ];
    });
    return definitions;
}

// 0x7c00: legacy numeric 8 aliases event 1; unknown numbers are discarded.
static NSNumber *TORECanonicalEventNumber(NSInteger value) {
    if (value == 8) return @1;
    for (NSDictionary *definition in TOREIslandEventDefinitions()) {
        if ([definition[@"eventID"] integerValue] == value) return @(value);
    }
    return nil;
}

// Extracted pure normalization part of 0x7100; its name/API is new.
NSArray<NSNumber *> *TORENormalizeBlockedEvents(id rawValue) {
    if (!rawValue) return @[];
    NSArray *items = [rawValue isKindOfClass:NSArray.class] ? rawValue :
        ([rawValue isKindOfClass:NSDictionary.class] ? [rawValue allKeys] : @[rawValue]);
    NSCharacterSet *separators = [NSCharacterSet characterSetWithCharactersInString:@",;\r\n"];
    NSMutableArray<NSNumber *> *result = [NSMutableArray array];
    for (id item in items) {
        NSArray *tokens = [item isKindOfClass:NSString.class] ?
            [item componentsSeparatedByCharactersInSet:separators] : @[item];
        for (id token in tokens) {
            NSNumber *event = nil;
            if ([token isKindOfClass:NSNumber.class]) {
                event = TORECanonicalEventNumber([token integerValue]);
            } else if ([token isKindOfClass:NSString.class]) {
                NSString *trimmed = [token stringByTrimmingCharactersInSet:
                    NSCharacterSet.whitespaceAndNewlineCharacterSet];
                if (!trimmed.length) continue;
                if ([trimmed rangeOfCharacterFromSet:
                     NSCharacterSet.decimalDigitCharacterSet.invertedSet].location == NSNotFound) {
                    event = TORECanonicalEventNumber(trimmed.integerValue);
                } else {
                    for (NSDictionary *definition in TOREIslandEventDefinitions()) {
                        for (NSString *alias in definition[@"identifiers"] ?: @[]) {
                            if ([trimmed caseInsensitiveCompare:alias] == NSOrderedSame) {
                                event = definition[@"eventID"];
                                break;
                            }
                        }
                        if (event) break;
                    }
                }
            }
            if (event && ![result containsObject:event]) [result addObject:event];
        }
    }
    return result;
}

// 0x7100: CFPreferences has priority; fallback occurs ONLY for a NULL CF result.
NSArray<NSNumber *> *TOREReadBlockedEvents(void) {
    CFPropertyListRef copied = CFPreferencesCopyAppValue(
        (__bridge CFStringRef)TOREBlockedEventsKey, (__bridge CFStringRef)TOREPreferencesDomain);
    id value;
    if (copied) {
        value = [(__bridge id)copied copy];
        CFRelease(copied);
    } else {
        value = [[[NSUserDefaults standardUserDefaults]
                  persistentDomainForName:TOREPreferencesDomain][TOREBlockedEventsKey] copy];
    }
    return TORENormalizeBlockedEvents(value);
}
